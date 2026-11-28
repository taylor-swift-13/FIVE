
from pathlib import Path
import json,hashlib,shutil,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest'
state=json.loads(Path('/tmp/five-quat-comp-state.json').read_text());run=Path(state['runs']['five-e2e'])
data=json.loads((run/'run.json').read_text());gate=next(x for x in data['commands']if 'final-execution-gate'in x['id'])
out=(run/gate['stdout']).read_text();match=re.search(r'ARTIFACTS:\s*(.+)',out)
if match:
 audit=Path(match.group(1).strip());dst=c/'rocq/report/evidence/final-gate-source-audit'/audit.parent.name/audit.name
 dst.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(audit,dst)
 (dst.parent/'scope.json').write_text(json.dumps({'scope':'Automatic read-only frontend/source provenance audit launched by the final gate. Cost is included in the e2e gate command; not charged again as an authoring stage.'},indent=2)+'\n')
rows=[]
for stage in ['prepare','cbmc','align','rocq']:
 for record in json.loads((c/stage/'report/costs.json').read_text())['records']:
  def fmt(x):return 'null'if x is None else(f'{x:.3f}'if isinstance(x,float)else str(x))
  rows.append('| '+' | '.join([record['stage'],fmt(record['time']['wall_seconds']),fmt(record['time']['tool_cpu_seconds']),fmt(record['token']['total']),fmt(record['memory']['tool_peak_rss_bytes']),record['cost_audit']['status']])+' |')
(c/'README.md').write_text("""# float_quat_comp_norm_shortest

Completed the selected prepare -> CBMC -> align -> question -> proof workflow. No recheck question, attempt or result was generated.

| Stage | Result | Artifacts |
| --- | --- | --- |
| prepare | Original six-function closure frozen; syntax, layout, CompCert compile passed | [source](prepare/source/float_quat_comp_norm_shortest.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 318/318 original properties SUCCESS | [harness](cbmc/harness.c), [property ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Source export and fresh provenance audit passed; unrestricted model | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | proved | [frozen question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | proved | [frozen question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight full-domain obligations proved; final gate accepted | [contract](rocq/execution-contract.json), [current artifact acceptance](rocq/report/evidence/artifact-acceptance.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json) |

The unchanged original call sequence is comp -> wrap_shortest -> normalize -> norm -> concrete software sqrt. Five selected original function definitions and linkage are byte-preserved; the retained software sqrt and target headers are unchanged. Upstream Paparazzi pin: abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256: 55db9672ed60d015f75ba52a8d1b4d82d8baf6a2668df7a4c354a678cd5442c3.

NoError assumes that output and both sources address initialized writable nonwrapping 16-byte quaternion ranges. All binary32 values including NaN/Inf are allowed. No separation condition is required: exact alias, all parameters equal, and aligned partial overlap are covered. The original sequential writes remain observable; no input snapshots were introduced. A formal witness shows the input domain is inhabited with all three arguments equal. Termination covers all machine argument lists and all memories, including invalid/stuck calls, through Acc over every original Csem successor.

The CBMC harness has four initialized quaternion slots and independently selected input/output indices, covering all exact-slot alias configurations; its two frame assertions protect prefix/suffix canaries. Rocq safety additionally covers partially overlapping valid ranges. The auxiliary frame preserves other blocks and valid initialized quaternion regions; it does not assert numeric values in the output block stay unchanged. Cexec/Csem correspondence preserves the full actual memory and Mem.loadbytes/memval observations.

Acceptance: 59 local modules freshly cold compiled, exact typed GoalBinding for both frozen goals, Print Assumptions, independent rocq check, current source/dependency snapshot validation, and execution gate with recheck-mode none. [Proof report](rocq/report/report.md), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json). All development failures and tool retries are retained.

No original-libm/software-sqrt equivalence, numerical unit-norm/composition accuracy, native compiler/hardware equivalence or individual CBMC recheck is claimed. The target is CompCert 3.17 x86-64 Linux LP64 little-endian, with its fixed IEEE operations and NaN policy. The inherited CompCert/Flocq/Stdlib assumptions are explicitly retained.

Artifacts follow the gold model reference format. Actual runtime is gpt-6.1-sol/high; the reference medium runtime profile therefore differs. Current format and exact proof-receipt checks pass under the observed configuration; no worker/configuration was relabeled.

Recorded stage costs follow (seconds, tokens, bytes). The two proofs share one verify run and must count it once. Prepare has an initial run plus a separately measured follow-up. Initial 17ms GCC layout checking had no observed process-tree RSS sample; the original null/missing audit is retained. Follow-up checks have a complete audit and do not retroactively fill the missing measurement. The cumulative e2e audit retains that historical cost gap.

| Stage/run | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
"""+'\n'.join(rows)+"""

[Prepare costs](prepare/report/costs.json) · [CBMC costs](cbmc/report/costs.json) · [Align costs](align/report/costs.json) · [Question/verify costs](rocq/report/costs.json).

Cached input and reasoning output are subsets, never added to token totals. Tool-tree RSS uses requested 10ms sampling and can miss short peaks/count shared pages twice; GNU individual-process RSS is recorded separately. Model service/desktop memory is unobserved. Unknown values remain null. Source raw run metadata and missing measurements are not rewritten.

To reproduce both exact goals plus execution correspondence from source:

    python3 paparazzi/models/float_quat_comp_norm_shortest/rocq/no_error/attempts/001/check.py --all

A single attempt check.py checks its selected goal. Use --record-run with a fresh active metered run when retaining new receipts. Preserve closed historical runs and numbered attempts.
""")
h=json.loads((c/'rocq/handoff.json').read_text())
for role,p in [('artifact_acceptance',c/'rocq/report/evidence/artifact-acceptance.json'),('case_index',c/'README.md')]:
 h['outputs'].append({'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
for row in h['outputs']:row['sha256']=hashlib.sha256((c/row['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Case index and scoped reports packaged; missing historical RSS remains explicit.')
