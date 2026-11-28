
from pathlib import Path
import json,hashlib,shutil,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_derivative_lagrange'
st=json.loads(Path('/tmp/five-lagrange-state.json').read_text());parent=Path(st['runs']['five-e2e'])
cmd=next(x for x in json.loads((parent/'run.json').read_text())['commands']if x['id'].endswith('final-execution-gate'))
txt=(parent/cmd['stdout']).read_text();assert '"status": "accepted"'in txt
(c/'rocq/report/evidence/execution-gate.json').write_text(json.dumps({'status':'accepted','run':str(parent.relative_to(root)),'command_id':cmd['id'],'scope':'Eight full-domain execution obligations; no CBMC recheck requested. The separate original CBMC ledger and input-snapshotted confirmation passed 400/400.','stdout':str((parent/cmd['stdout']).relative_to(root))},indent=2)+'\n')
aud=Path(re.search(r'ARTIFACTS:\s*(.+)',txt).group(1).strip())
dest=c/'rocq/report/evidence/final-gate-source-audit'/aud.parent.name/aud.name
dest.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(aud,dest)
(dest.parent/'scope.json').write_text(json.dumps({'scope':'Automatic read-only source audit launched by the final gate; its resources are included in the outer e2e gate command and not charged twice.'},indent=2)+'\n')
manifest=json.loads((c/'align/model/compcert-manifest.json').read_text())
generation=root/manifest['generation_run'];gd=c/'align/report/evidence/automatic-export'/generation.parent.name/generation.name
gd.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(generation,gd)
rows=[]
for stage in ['prepare','cbmc','align','rocq']:
 for r in json.loads((c/stage/'report/costs.json').read_text())['records']:
  f=lambda x:'null'if x is None else(f'{x:.3f}'if isinstance(x,float)else str(x))
  rows.append('| '+' | '.join([r['stage'],f(r['time']['wall_seconds']),f(r['time']['tool_cpu_seconds']),f(r['token']['total']),f(r['memory']['tool_peak_rss_bytes']),r['cost_audit']['status']])+' |')
(c/'README.md').write_text("""# float_quat_derivative_lagrange

Completed prepare -> traditional CBMC -> align -> two independent frozen questions -> Rocq proof. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Exact original entry/norm/types frozen; target syntax/layout/CompCert compile passed | [source](prepare/source/float_quat_derivative_lagrange.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 400/400 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Full-domain original Csyntax/Cexec, fresh provenance audit passed | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | proved under the frozen memory precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | proved for all raw argument lists/memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight full-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original entry computes the Lagrange coefficient from float_quat_norm(q), then writes the four derivative fields sequentially. The actual call closure is entry -> norm -> the concrete frozen software five_sqrtf. No original body or arithmetic association was changed. Original binary64 constants, binary32 inner operations and assignment casts remain in the model.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 47faa9a29fac2f202c0d34734c4ce970efa839e16aa4ba80ec497f00ffe7733e.

Safety requires initialized writable nonwrapping 16-byte output and input quaternion objects, and initialized readable nonwrapping 12-byte rates. Input quaternion writability is an explicit sufficient proof restriction, although the C entry only reads it. No separation or finite-only premise: exact/partial alias, NaN/Inf and signed zeros are covered. A same-pointer witness establishes that the domain is inhabited. Each store is followed by reads from current memory, so output alias effects on later source reads are preserved.

Termination is Acc over every original Csem successor for all machine argument lists and memories, including invalid/stuck calls. It is independent of the safety precondition and does not choose one evaluation order or a fuel bound.

Traditional CBMC uses twelve arbitrary binary32 cells and 48-byte shared union storage: output/input quaternion offsets 0/16/32 and rates offsets 0/12/24/36. All 400 properties pass, including all outside-output byte checks and both canaries. A [supplementary implementation check](rocq/report/evidence/cbmc-input-confirmation.json) with explicit pre-command source/harness snapshots also passed 400/400. This source-provenance confirmation is traditional BMC, without any Rocq recheck question or theorem.

Proof acceptance used 61 freshly cold-compiled local modules, exact typed GoalBinding for both frozen questions, Print Assumptions, independent rocq check -silent, current source/snapshot validation and the execution gate with recheck-mode none. [Proof report](rocq/report/report.md), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The proof covers actual local allocation/binding/free, nested norm calls, all original expression successors, mixed precision and initialized memory after overlapping writes. No CBMC result is a Rocq axiom.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Correspondence preserves actual block/offset/permissions, failing prefixes and Mem.loadbytes/memval observations over the unrestricted model domain. The frontend and inherited CompCert/Flocq/Stdlib assumptions remain explicit. Native libm equivalence, correct-rounding accuracy, analytic norm stabilization, complete-firmware behavior and hardware equivalence are outside these goals.

Artifacts follow the gold model shape. Actual actor gpt-6.1-sol/high differs from the reference default medium and is recorded without relabeling; the actual-runtime artifact check passes. No secondary proof agent ran. Both attempts share one verify run, counted once. Historical failures and tool retries remain in immutable snapshots and telemetry.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
"""+'\n'.join(rows)+"""

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved. Unknown metrics remain null. Inclusive end-to-end totals must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_quat_derivative_lagrange/rocq/no_error/attempts/001/check.py --all

Use an attempt check.py for one goal, or --record-run with a fresh metered run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no commit or push was requested.
""")
h=json.loads((c/'rocq/handoff.json').read_text())
for role,p in [('artifact_acceptance',c/'rocq/report/evidence/artifact-acceptance.json'),('execution_gate',c/'rocq/report/evidence/execution-gate.json'),('case_index',c/'README.md')]:
 h['outputs'].append({'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
for row in h['outputs']:row['sha256']=hashlib.sha256((c/row['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Final report, stage costs and automatic audit archives packaged.')
