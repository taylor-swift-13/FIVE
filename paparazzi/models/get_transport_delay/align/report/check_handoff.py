from pathlib import Path
import json,hashlib
c=Path("paparazzi/models/get_transport_delay")
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage in ["prepare","cbmc"]:
 h=json.loads((c/stage/"handoff.json").read_text())
 assert h["cbmc_recheck"]=={"mode":"none"}
 for o in h["outputs"]:assert sha(c/o["path"])==o["sha256"],o["path"]
m=json.loads((c/"align/spec-map.json").read_text())
assert len(m["properties"])==25
assert all(not p["selected_for_recheck"] for p in m["properties"])
assert json.loads((c/"align/report/provenance-audit.json").read_text())["status"]=="passed"
assert not (c/"rocq/cbmc_recheck").exists()
print("all transitive handoff hashes/current scope and25 ID ledger checked")
