"""Join the paper corpus's original CBMC outputs to its archived Rocq rechecks.

Run from a FIVE checkout: python3 paper/experiments/paparazzi/audit_rechecks.py
The output is the cbmc_recheck_audit object in results.json.
"""
import argparse
from collections import Counter
from functools import lru_cache
from hashlib import sha256
import json
from pathlib import Path


def load(path):
    return json.loads(path.read_text())


def sha(path):
    return sha256(path.read_bytes()).hexdigest()


def index_by_id(rows):
    indexed = {}
    for row in rows:
        name = row.get("property_id") or row.get("property") or row["id"]
        if name in indexed:
            raise ValueError(f"Duplicate property identifier: {name}")
        indexed[name] = row
    return indexed


def record_command(records, run, cmd):
    """Several cases may reference the same run or a packaged copy of it."""
    key = (cmd["started_at"], cmd["finished_at"], tuple(cmd["argv"]), cmd["cwd"], cmd["id"])
    wall = cmd["wall_seconds"]
    peak = cmd["peak_process_tree_rss_sampled_bytes"]
    if wall <= 0 or not peak or cmd["rss_sample_count"] < 1:
        raise ValueError(f"Unmeasured cost for {run}/{cmd['id']}")
    if key in records:
        row = records[key]
        assert (row["wall_seconds"],row["tool_peak_rss_bytes"]) == (wall, peak)
        return
    records[key] = {"run":run,"command":cmd["id"],"wall_seconds":wall,
                    "tool_peak_rss_bytes":peak}


def command_totals(records):
    rows = list(records.values())
    return {"commands":len(rows),"sum_wall_seconds":sum(r["wall_seconds"] for r in rows),
            "max_tool_peak_rss_bytes":max(r["tool_peak_rss_bytes"] for r in rows),
            "records":rows}


def measured_session(root,path):
    data = load(root/path)
    row, = data["records"]
    token = row["token"]
    assert token["total"] == token["input"] + token["output"]
    metrics = load(root/row["run"]/"metrics.json")
    assert metrics["time"]["wall_seconds"] == row["time"]["wall_seconds"]
    assert metrics["tokens"]["total_tokens"] == token["total"]
    assert metrics["tokens"]["cached_input_tokens"] == token["cached_input"]
    assert metrics["memory"]["peak_process_tree_rss_sampled_bytes"] == row["memory"]["tool_peak_rss_bytes"]
    return {"source":path,"source_sha256":sha(root/path),"run":row["run"],
            "wall_seconds":row["time"]["wall_seconds"],"tokens":token["total"],
            "cached_input_tokens":token["cached_input"],
            "tool_peak_rss_bytes":row["memory"]["tool_peak_rss_bytes"]}


def audit(root):
    inventory = load(root/"paper/experiments/paparazzi/results.json")
    results = []
    unique = {}
    problems = []
    cbmc_commands = {}
    kernel_commands = {}

    @lru_cache(maxsize=None)
    def receipt(ref):
        evidence = load(root/ref)
        run = load(root/evidence["run"]/"run.json")
        matches = [c for c in run["commands"] if c["id"] == evidence["command_id"]]
        if len(matches) != 1:
            raise ValueError(f"Ambiguous kernel command in {ref}")
        cmd = matches[0]
        argv = cmd["argv"]
        if Path(argv[0]).name == "coqchk":
            args = argv[1:]
        elif Path(argv[0]).name == "rocq" and argv[1:2] == ["check"]:
            args = argv[2:]
        else:
            raise ValueError(f"Unexpected kernel command in {ref}")
        targets = set()
        while args:
            flag, args = args[0], args[1:]
            if flag in ("-Q","-R"):
                args = args[2:]
            elif flag == "-I":
                args = args[1:]
            elif flag != "-silent":
                targets.add(flag)
        theorems = set(evidence["theorems"])
        assert {t.rsplit(".",1)[0] for t in theorems} <= targets, ref
        if cmd["status"] != "passed" or cmd["exit_code"] != 0:
            raise ValueError(f"Unsuccessful kernel command in {ref}")
        record_command(kernel_commands,evidence["run"],cmd)
        return evidence, theorems, sha(root/ref)

    for case in inventory["cases"]:
        p = root/case["case"]
        original = p/"cbmc/properties.json"
        prop_digest = sha(original)
        harness_digest = sha(p/"cbmc/harness.c")
        ledger_path = p/"rocq/spec-recheck.json"
        ledger = load(ledger_path)
        model_inputs = {
            str((p/"align/model/Source.v").relative_to(root)):case["csyntax_sha256"],
            str((p/"align/model/Execution.v").relative_to(root)):case["execution_sha256"],
        }
        for path,digest in model_inputs.items():
            assert sha(root/path)==digest, path
        saved = load(original)
        saved = index_by_id(saved["properties"] if isinstance(saved,dict) else saved)
        archived = root/ledger["cbmc_json"]
        run = load(root/ledger["cbmc_run"]/"run.json")
        cmd, = [c for c in run["commands"] if c["id"] == ledger["cbmc_command_id"]]
        assert Path(cmd["argv"][0]).name == "cbmc"
        record_command(cbmc_commands,ledger["cbmc_run"],cmd)
        assert archived.resolve() == (root/ledger["cbmc_run"]/cmd["stdout"]).resolve()
        raw = index_by_id(r for block in load(archived) for r in block.get("result", []))
        mapped = index_by_id(ledger["properties"])
        assert set(raw) == set(saved) == set(mapped),case["case"]
        states = {}
        evidence_refs = {}
        for ident, original_row in raw.items():
            row = mapped[ident]
            verdict = original_row["status"]
            assert saved[ident]["status"].upper() == verdict
            assert row.get("cbmc_status",verdict) == verdict
            named = False
            if row.get("scope") and row.get("theorem"):
                for ref in row.get("evidence",[]):
                    ev,theorems,digest = receipt(ref)
                    assert all(ev["dependency_sha256"].get(k)==v for k,v in model_inputs.items()),ref
                    evidence_refs[ref]=digest
                    named |= row["theorem"] in theorems
            outcome = (verdict, row["status"], named)
            states[ident] = outcome
            if not named:
                problems.append([case["case"],ident,"unlisted theorem"])
            if verdict == "FAILURE":
                assert original_row.get("trace"),ident
        key = (harness_digest,prop_digest)
        if key in unique:
            assert unique[key] == states
        else:
            unique[key] = states
        counts = Counter(s for s,_,_ in states.values())
        results.append({"case":case["case"],"cbmc_success":counts["SUCCESS"],
                        "cbmc_failure":counts["FAILURE"],"harness_sha256":harness_digest,
                        "properties_sha256":prop_digest,"cbmc_stdout_sha256":sha(archived),
                        "recheck_ledger_sha256":sha(ledger_path),"kernel_receipts":evidence_refs})
    outcomes = Counter(r for rows in unique.values() for r in rows.values())
    return {"unit":"harness SHA-256, exported property-list SHA-256, original property ID",
            "model_ledgers":len(results),"distinct_ledgers":len(unique),
            "outcomes":[{"cbmc":a,"rocq":b,"theorem_in_kernel_receipt":c,"count":n}
                        for (a,b,c),n in sorted(outcomes.items())],
            "unlinked":problems,"cases":results,
            "costs":{
                "cbmc_commands":command_totals(cbmc_commands),
                "kernel_commands":command_totals(kernel_commands),
                "agent_sessions":[measured_session(root,"paparazzi/models/"+p) for p in (
                    "guidance_pid_h_run_pos/cbmc/report/costs.json",
                    "guidance_pid_h_run_pos/rocq/cbmc_recheck/attempts/003/costs.json",
                    "stab_sp_to_eulers_i/rocq/cbmc_recheck/attempts/001/costs.json")]}}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[3])
    print(json.dumps(audit(parser.parse_args().root.resolve()),indent=2))
