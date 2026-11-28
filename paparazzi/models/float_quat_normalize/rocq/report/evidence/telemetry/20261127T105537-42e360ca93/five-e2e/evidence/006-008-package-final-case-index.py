
from pathlib import Path
import json,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_normalize'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
# Retain the gate's automatically generated provenance audit; the parent gate wrapper owns its measured cost.
audit=root/'runs/20261127T115133-866070dacf/five-align'
if audit.exists():
 dst=c/'rocq/report/evidence/final-gate-source-audit'/audit.parent.name/'five-align'
 shutil.copytree(audit,dst)
 (dst.parent/'scope.json').write_text(json.dumps({'scope':'Automatic read-only provenance audit launched by final gate. This script-only child is measured inside the e2e gate command; do not charge it again as a second authoring stage.'},indent=2)+'\n')
# Preserve the original authoring handoff as history before final verify handoff.
old=c/'rocq/report/evidence/telemetry/20261127T110039-5ed6035878/five-problem'
assert old.exists()
# Current receipt/log references resolve inside retained evidence rather than ignored runs.
p=c/'rocq/report/evidence/source-and-assumptions-audit.json';d=json.loads(p.read_text())
prefix='runs/20261127T110232-abcf03878c/five-verify/'
arch='paparazzi/models/float_quat_normalize/rocq/report/evidence/telemetry/20261127T110232-abcf03878c/five-verify/'
for row in d['assumption_logs'].values():row['stdout']=row['stdout'].replace(prefix,arch)
p.write_text(json.dumps(d,indent=2)+'\n')
records=[]
for stage in ['prepare','cbmc','align','rocq']:
 rows=json.loads((c/stage/'report/costs.json').read_text())['records']
 for row in rows:records.append((row.get('stage',stage),row))
lines=[]
for name,row in records:
 tm=row.get('time',{});tok=row.get('token',{});mem=row.get('memory',{})
 lines.append('| '+name+' | '+str(tm.get('wall_seconds'))+' | '+str(tm.get('tool_cpu_seconds'))+' | '+str(tok.get('total'))+' | '+str(mem.get('tool_peak_rss_bytes'))+' |')
(c/'README.md').write_text("""# float_quat_normalize

Requested workflow completed with two frozen questions: no_error and termination. Recheck was explicitly excluded from generation and proof.

| Stage | Result | Artifacts |
| --- | --- | --- |
| prepare | reused, passed | [source](prepare/source/float_quat_normalize.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 77/77 original properties SUCCESS | [harness](cbmc/harness.c), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | passed provenance audit; full-domain Csyntax/Cexec model | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| problem | exactly two questions frozen | [NoError](rocq/no_error/problem/Spec.v), [AllSuccessorsTerminate](rocq/termination/problem/Spec.v) |
| verify | both goals proved; eight execution obligations proved | [NoError attempt](rocq/no_error/attempts/001/report.md), [termination attempt](rocq/termination/attempts/001/report.md), [execution contract](rocq/execution-contract.json), [report](rocq/report/report.md) |

NoError assumes a nonwrapping, initialized writable 16-byte FloatQuat object. All four components are arbitrary binary32, including NaN/Inf. Every original Csem reachable state progresses or is a normal return. A formal memory witness shows that this domain is nonempty. Termination covers every argument list and every memory, including invalid/stuck calls, through Acc over all original successors. These are distinct claims.

The unchanged original entry is Paparazzi abfee3dd56eeab12c528635504a429db3daf409a, sw/airborne/math/pprz_algebra_float.h:383. Prepared entry SHA-256: 7273366c7b1abe50f1a5e9ad8e8f0e2c12e6ec108d3af3af29e1fb8fb5a10511. The original arithmetic tree is retained; only entry linkage is exposed. sqrtf remains explicitly bound to the included five_sqrtf C implementation. No original-libm equivalence or numerical unit-norm accuracy theorem is claimed.

Acceptance used a fresh full 54-module compilation, exact typed GoalBinding for each frozen goal, independent rocq check, current source/dependency hash validation, and the execution gate with recheck-mode none. [Artifact acceptance](rocq/report/evidence/artifact-acceptance.json) records the exact scope. No recheck question, attempt, or spec-recheck.json exists; the 77 CBMC checks are not counted as Rocq rechecks.

Artifacts use the gold model reference structure. Actual runtime is gpt-6.1-sol / high, recorded from the session. The reference's default medium runtime profile therefore differs; all other format/current-proof receipt checks pass under the observed configuration. Raw inherited assumptions, development failures and the resolved recorder-index finding are retained. Model-server/desktop memory remains unobserved.

Recorded stage costs follow. Units: seconds, tokens, bytes. Prepare is the previously recorded reused phase. Both Rocq proofs share one verify run; count it once. Token cache/reasoning subsets are in the cost JSON and are not added to totals. The e2e summary below is measured directly and deduplicates event IDs; do not sum overlapping stage wall times or tokens.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes |
| --- | ---: | ---: | ---: | ---: |
"""+'\n'.join(lines)+"""

[Prepare costs](prepare/report/costs.json) · [CBMC costs](cbmc/report/costs.json) · [Align costs](align/report/costs.json) · [Authoring/verify costs](rocq/report/costs.json)

Null historical prepare CPU/RSS values mean unavailable, not zero; its original receipt and limitation are retained. Tool-tree RSS uses requested 10ms samples, may miss peaks, and may count shared pages twice. GNU maximum single-process RSS is recorded separately. Recorder/watcher overhead and model service memory are outside the launched-tool resource scope.

Reproduce one goal using its attempt check.py, or both plus execution correspondence with:
python3 paparazzi/models/float_quat_normalize/rocq/no_error/attempts/001/check.py --all

Use --record-run with a fresh active metered run to retain new acceptance receipts. Historical attempts and closed run snapshots must not be overwritten.
""")
# Bind final current reports and acceptance artifacts.
h=json.loads((c/'rocq/handoff.json').read_text())
for role,p in [('artifact_acceptance',c/'rocq/report/evidence/artifact-acceptance.json'),('assumptions_audit',c/'rocq/report/evidence/source-and-assumptions-audit.json'),('case_index',c/'README.md')]:
 h['outputs'].append({'role':role,'path':str(p.relative_to(c)),'sha256':sha(p)})
for row in h['outputs']:row['sha256']=sha(c/row['path'])
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Case index, stage costs, archived provenance audit, and handoff updated.')
