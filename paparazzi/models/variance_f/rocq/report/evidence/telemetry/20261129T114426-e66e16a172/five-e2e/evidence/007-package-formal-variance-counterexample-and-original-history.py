from pathlib import Path
import json,re,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/variance_f';state=json.loads(Path('/tmp/five-variance-cont-state.json').read_text())
run=Path(state['runs']['five-e2e']);meta=json.loads((run/'run.json').read_text());ev=c/'rocq/report/evidence'
cmd=next(x for x in meta['commands']if x['id'].endswith('final-execution-gate'));txt=(run/cmd['stdout']).read_text();assert '"status": "accepted"'in txt
(ev/'execution-gate.json').write_text(json.dumps({'status':'accepted','run':str(run.relative_to(root)),'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'scope':'Eight unrestricted original Cexec/Csem obligations; no CBMC recheck. Original CBMC remains inconclusive at unwind 16.'},indent=2)+'\n')
a=Path(re.search(r'ARTIFACTS:\s*(.+)',txt).group(1).strip());dst=ev/'final-gate-source-audit'/a.parent.name/a.name;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(a,dst)
m=json.loads((c/'align/model/compcert-manifest.json').read_text());a=root/m['generation_run'];dst=c/'align/report/evidence/automatic-export'/a.parent.name/a.name;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(a,dst)
history={}
for skill in ['five-e2e','five-align']:
 a=Path(state['historical_runs'][skill]);dst=ev/'historical-unclosed'/a.parent.name/a.name;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(a,dst)
 assert (a/'run.json').read_bytes()==(dst/'run.json').read_bytes()
 history[str(a.relative_to(root))]={'archive':str(dst.relative_to(root)),'raw_status':json.loads((a/'run.json').read_text())['status'],'terminal_boundary':'unavailable; no invented finish or model-token interval'}
(ev/'historical-boundaries.json').write_text(json.dumps(history,indent=2)+'\n')
rows=[]
for stage in ['prepare','cbmc','align','rocq']:
 for r in json.loads((c/stage/'report/costs.json').read_text())['records']:
  fmt=lambda x:'null'if x is None else(f'{x:.3f}'if isinstance(x,float)else str(x))
  label=r['stage']+('/'+r['role']if r.get('role')else'')
  rows.append('| '+' | '.join([label,fmt(r['time']['wall_seconds']),fmt(r['time']['tool_cpu_seconds']),fmt(r['token']['total']),fmt(r['memory']['tool_peak_rss_bytes']),r['cost_audit']['status']])+' |')
report="""# variance_f: formal NaN counterexample

All three selected propositions are proved under the frozen input domain: original Csem execution safety, all-successor termination, and nonvacuous actual-NaN/zero-variance refutation. The original C and generated model remain unchanged.

**Input scope:** exactly 65536 initialized Readable positive-zero binary32 samples, nonwrapping pointer range. Read-only input is permitted; the two covariance arguments intentionally alias. Fresh locals are proved initialized before reads. A constructive finite-store induction proves this domain inhabited. Larger length families and arbitrary-array numerical accuracy are outside these questions.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Original variance_f/covariance_f source, types, target and hashes frozen | [source](prepare/source/variance_f.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | Inconclusive at unwind 16; only the unwinding assertion fails | [scope](cbmc/request.json), [all original IDs/traces](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| Native replay | GCC O0/O2 both observed NaN at n=65536 | [replay](cbmc/native-replay.json) |
| align | Original unrestricted Csyntax/Cexec model, freshly provenance-audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved for every reachable original state under the stated domain | [question](rocq/no_error/problem/Spec.v), [attempt](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved under the same domain, covering every successor | [question](rocq/termination/problem/Spec.v), [attempt](rocq/termination/attempts/001/report.md) |
| ZeroVarianceRefutation | A normal return exists; every normal return is the actual NaN value | [question](rocq/zero_variance_refutation/problem/Spec.v), [attempt](rocq/zero_variance_refutation/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted raw-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original function calls covariance_f(array,array,n). The loop accumulates sumX, sumY and sumXY, then returns sumXY/n - sumX*sumY/(n*n). **n*n is a uint32 multiplication before conversion to float.** At 65536 it wraps to zero. All three sums remain positive zero, so the second quotient is 0.f/0.f and the actual return is NaN. The mathematical variance of this zero array is zero.

The proof follows the actual Sfor and postincrement. The invariant retains initialized parameter/local slots, 0<=i<=65536 and all three positive-zero sums. Each read uses i<n; the three actual sequential stores preserve the invariant. The natural measure 65536-i decreases before the next test. All original expression-reduction orders are covered. Return existence is derived from the all-successor total proof, and the final expression equals the frozen ActualResult exactly. No loop replacement, finite evaluation replay or CBMC/native premise is used.

Fresh local allocation, parameter binding, field loads/stores and cleanup preserve original valid blocks, permissions, loads and Mem.loadbytes/memval. Old input bytes remain unchanged. The source-exact body and wrapper shapes are proved against the exported AST. The local closure extension includes Sfor, Kfor2/3/4 and Epostincr without restricting the original model.

Acceptance freshly cold-compiled all 43 local modules, compiled deterministic GoalBinding certificates for all three exact frozen types and passed independent rocq check. [Acceptance](rocq/report/evidence/artifact-acceptance.json), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [source scope](rocq/report/evidence/source-scope-audit.json). Print Assumptions retains inherited CompCert/Flocq/Stdlib assumptions; no new axiom or admitted proof. The typing-only authoring correction and all rejected development checks remain recorded.

Original CBMC has 33 SUCCESS entries and one unwinding failure. Its chosen bound cannot complete this 65536-iteration execution, so post-return numerical checks are not covered; this is not a completed CBMC counterexample or a passing full check. Native replay is empirical. No independent CBMC recheck question, attempt or result was generated.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 f162ee85f8a1c790905e854c077529012ee3206c0cfae42623a4bc31137a4f28. Original source/header/license snapshots retained. The trust boundary includes the frontend and inherited semantic libraries. Floating exception flags, GCC/native binary equivalence and native/model NaN-payload equivalence are outside scope.

Gold structure and exact receipts pass under observed primary gpt-6.1-sol/ultra plus medium helper jobs. Default reference medium differs for the primary actor and is recorded without relabeling.

**Cost accounting is incomplete.** Historical e2e/align runs have no terminal boundary; a primary development timeout lacks a GNU CPU receipt; one helper lost command metadata and another retained an incorrect tool-workflow classification. Raw logs/audits are preserved. Independent helper jobs overlapped primary tools, and combined RSS was not sampled. Unknown values remain null. [Accounting limits](rocq/report/evidence/measurement-limitations.json), [historical boundaries](rocq/report/evidence/historical-boundaries.json). These limits are separate from the passed formal checks.

| Recorded invocation | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Raw cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
"""+"\n".join(rows)+"""

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof/helper costs](rocq/report/costs.json). Child invocation boundaries are preserved. Shared records across goals must be deduplicated by run/token event ID. Nested authoring-repair costs are included by their parent verify invocation; no per-goal split is invented. Case-exclusive helper-session usage and the current e2e boundary are reported separately from unknown historical totals. Sampled RSS can miss short peaks or count shared pages twice; model-service/desktop memory is not observed.

Reproduce all three exact goals and execution correspondence:

    python3 paparazzi/models/variance_f/rocq/no_error/attempts/001/check.py --all

Use an individual checker to select one goal. New checks should use a fresh measured run; closed evidence is immutable. This case is staged in Git; no new commit or push is part of this task.
"""
(c/'README.md').write_text(report)
h=json.loads((c/'rocq/handoff.json').read_text())
for role,p in [('artifact_acceptance',ev/'artifact-acceptance.json'),('execution_gate',ev/'execution-gate.json'),('case_index',c/'README.md'),('historical_boundaries',ev/'historical-boundaries.json')]:
 h['outputs'].append({'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
for row in h['outputs']:row['sha256']=hashlib.sha256((c/row['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Formal counterexample report packaged; original and accounting-limited evidence preserved.')
