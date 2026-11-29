
from pathlib import Path
import json,hashlib,re,shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat';state=json.loads(Path('/tmp/five-ofrmat-state.json').read_text());run=Path(state['runs']['five-e2e']);meta=json.loads((run/'run.json').read_text())
cmd=next(x for x in meta['commands']if x['id'].endswith('final-execution-gate'));txt=(run/cmd['stdout']).read_text();assert '"status": "accepted"'in txt
(c/'rocq/report/evidence/execution-gate.json').write_text(json.dumps({'status':'accepted','run':str(run.relative_to(root)),'command_id':cmd['id'],'stdout':str((run/cmd['stdout']).relative_to(root)),'scope':'Eight unrestricted execution-correspondence obligations; no Rocq CBMC recheck requested. The separate traditional CBMC ledger passed 716/716.'},indent=2)+'\n')
a=Path(re.search(r'ARTIFACTS:\s*(.+)',txt).group(1).strip());d=c/'rocq/report/evidence/final-gate-source-audit'/a.parent.name/a.name
d.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(a,d)
(d.parent/'scope.json').write_text(json.dumps({'scope':'Automatic read-only gate source audit. Its actual resources are included in the outer e2e gate command and not charged again.'},indent=2)+'\n')
m=json.loads((c/'align/model/compcert-manifest.json').read_text());a=root/m['generation_run'];d=c/'align/report/evidence/automatic-export'/a.parent.name/a.name
d.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(a,d)
rows=[]
for stage in ['prepare','cbmc','align','rocq']:
 for r in json.loads((c/stage/'report/costs.json').read_text())['records']:
  f=lambda x:'null'if x is None else(f'{x:.3f}'if isinstance(x,float)else str(x))
  rows.append('| '+' | '.join([r['stage'],f(r['time']['wall_seconds']),f(r['time']['tool_cpu_seconds']),f(r['token']['total']),f(r['memory']['tool_peak_rss_bytes']),r['cost_audit']['status']])+' |')
(c/'README.md').write_text("""# float_quat_of_rmat

Completed prepare -> traditional CBMC -> align -> independent frozen questions -> Rocq proof. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Exact original entry/types/macros frozen; syntax/layout/CompCert checks passed | [source](prepare/source/float_quat_of_rmat.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 716/716 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Full-domain original Csyntax/Cexec; fresh provenance audit passed | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | proved under frozen memory precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | proved for every raw argument list/memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original matrix-to-quaternion entry selects one of four branches using the matrix trace and diagonal comparisons, computes a square root, and writes qi/qx/qy/qz sequentially. Its short-circuit conjunction, matrix index arithmetic, binary64 constants, binary32 operations and assignment casts are preserved. Actual call closure is entry -> the concrete frozen software five_sqrtf. No original function body or arithmetic association was changed.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 bf15495548ec0f79baf9c5aa44972ba22683bdca44f529f92feee99110ba9b45. Exact upstream snapshots, types/macros, license and extraction hashes are retained. Preparation used two recorded invocations: inherited binding metadata was corrected before CBMC/align, without changing the prepared C or its successful compilation.

Safety requires initialized writable nonwrapping 16-byte output quaternion and initialized readable nonwrapping 36-byte input matrix. Single-cell loads imply alignment. Output initialization is an explicit sufficient proof restriction. No separation, finite-only, orthogonality or positive-trace premise: arbitrary matrices, NaN/Inf, signed zeros, exact aliases and aligned partial overlaps are covered. A concrete initialized 36-byte allocation with both pointers identical formally witnesses a nonempty domain. Matrix reads after each output write use current memory, preserving overlap effects.

Termination is Acc over all original Csem successors for every machine argument list and CompCert memory, including invalid/stuck inputs. It is independent of safety and uses no fuel or selected evaluation order.

Traditional CBMC uses 36 arbitrary binary32 cells in 144-byte shared union storage: output quaternion offsets 16*i for i=0..8 and matrix offsets 36*j for j=0..3. Exact/partial overlap and disjoint layouts are selected nondeterministically. All 716 emitted checks pass, including both canaries and 144 outside-output byte assertions. Full source/harness inputs were snapshotted before invocation; unwind 1 includes unwinding assertions. The finite harness layouts are not a universal alias theorem; the Rocq safety proof separately covers arbitrary aligned overlaps under its frozen memory precondition.

Proof acceptance used 65 freshly cold-compiled local modules, exact typed GoalBinding for both frozen questions, Print Assumptions, independent rocq check -silent, current source/snapshot validation and the execution gate with recheck-mode none. [Proof report](rocq/report/report.md), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The composed body is definitionally identical to the exported AST. No CBMC result is a Rocq premise.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Correspondence preserves original block/offset/permissions, initialized/uninitialized bytes, failing prefixes and Mem.loadbytes/memval over the unrestricted model domain. The frontend and inherited CompCert/Flocq/Stdlib assumptions remain explicit. Native libm equivalence, correct rounding, unit-norm/round-trip numerical accuracy, complete-firmware behavior and native hardware equivalence are outside the selected goals.

Artifacts follow the gold model shape. Actual actor gpt-6.1-sol/high differs from reference default medium and is recorded without relabeling; current receipt checks pass under the observed configuration. No secondary proof worker ran. Both attempts share one complete verify run, counted once. Failed iterations and the early pre-publication metadata check remain in immutable telemetry; the published frozen questions and final active proofs pass validation.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
"""+'\n'.join(rows)+"""

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss short peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknown values remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_quat_of_rmat/rocq/no_error/attempts/001/check.py --all

Use an attempt check.py for one goal, or --record-run with a fresh metered run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.
""")
h=json.loads((c/'rocq/handoff.json').read_text())
for role,p in [('artifact_acceptance',c/'rocq/report/evidence/artifact-acceptance.json'),('execution_gate',c/'rocq/report/evidence/execution-gate.json'),('case_index',c/'README.md')]:
 h['outputs'].append({'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
for row in h['outputs']:row['sha256']=hashlib.sha256((c/row['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Final case, four-branch/alias scope, costs and audit archives packaged.')
