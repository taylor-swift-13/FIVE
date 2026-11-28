
from pathlib import Path
import json,re,shutil,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi';state=json.loads(Path('/tmp/five-integrate-state.json').read_text());run=Path(state['runs']['five-e2e']);meta=json.loads((run/'run.json').read_text())
cmd=next(x for x in meta['commands']if 'final-execution-gate'in x['id']);txt=(run/cmd['stdout']).read_text();match=re.search(r'ARTIFACTS:\s*(.+)',txt)
if match:
 a=Path(match.group(1).strip());d=c/'rocq/report/evidence/final-gate-source-audit'/a.parent.name/a.name;d.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(a,d)
 (d.parent/'scope.json').write_text(json.dumps({'scope':'Automatic read-only source provenance audit launched by final gate. Its actual tool cost is included in the e2e gate command; no second authoring charge.'},indent=2)+'\n')
rows=[]
for stage in ['prepare','cbmc','align','rocq']:
 for r in json.loads((c/stage/'report/costs.json').read_text())['records']:
  def f(x):return 'null'if x is None else(f'{x:.3f}'if isinstance(x,float)else str(x))
  rows.append('| '+' | '.join([r['stage'],f(r['time']['wall_seconds']),f(r['time']['tool_cpu_seconds']),f(r['token']['total']),f(r['memory']['tool_peak_rss_bytes']),r['cost_audit']['status']])+' |')
(c/'README.md').write_text("""# float_quat_integrate_fi

Completed prepare -> CBMC -> align -> two frozen questions -> Rocq proof. Recheck question/attempt/results were not generated.

| Stage | Result | Artifacts |
| --- | --- | --- |
| prepare | Exact original function/types frozen; syntax/layout/CompCert compile passed | [source](prepare/source/float_quat_integrate_fi.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 238/238 final original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Full-domain original Csyntax/Cexec; fresh provenance audit passed | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | proved | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | proved | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [current artifact acceptance](rocq/report/evidence/artifact-acceptance.json) |

The original four quaternion values and three scaled rates are cached before any output write. 0.5 is the original binary64 constant: rate scaling uses double operations and casts to cached binary32 values; the four output expressions use the exact original association. No external library, replacement implementation, loop or recursion is present.

Upstream Paparazzi pin: abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256: 4951391f9d95634ff9d21abe7e9586f296ec9a7377138ff2939b5586828a6138. Function/type definitions and linkage are unchanged.

Safety assumes initialized writable nonwrapping 16-byte quaternion memory, initialized readable nonwrapping 12-byte angular-rate memory, and arbitrary binary32 dt. No finite-only or separation condition: NaN/Inf, signed zeros, exact alias and aligned partial overlap are covered. A concrete same-pointer memory witness proves the domain nonempty. Termination covers every machine argument list and every CompCert memory via Acc over all original successors, including invalid/stuck calls.

The main CBMC check uses arbitrary values/dt and 48-byte shared union storage: quaternion offsets 0/16/32, rates offsets 0/12/24/36. All bytes outside the selected output range and both outside canaries are preserved. Three concrete boundary witnesses also pass:

- With finite dt=0 and zero rates, q=(1,-0,0,0) changes the x-component bits from -0 to +0.
- dt=0 with an infinite angular-rate component can produce NaN.
- Zero angular rates with infinite dt can produce NaN.

These are concrete implementation witnesses, not universal identity or Rocq recheck theorems. The initial unsupported __builtin_memcpy harness binding was repaired to standard string.h memcpy; its actual failed source/properties/traces remain under cbmc/evidence and raw telemetry. Prepared implementation did not change.

Proof acceptance used 40 local modules freshly cold compiled, exact typed GoalBinding for both frozen questions, Print Assumptions, independent rocq check, current source/snapshot validation and the execution gate with recheck-mode none. [Proof report](rocq/report/report.md), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json). The proof follows original Csem all-successor assignment trees, actual local allocation/binding/initialization/free, source-identical AST shape and mixed-precision operations. It does not rely on CBMC as an axiom.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian; actual Mem.loadbytes/memval, permissions and write prefixes remain in the execution correspondence. Inherited CompCert/Flocq/Stdlib assumptions and frontend trust are retained. Continuous-time integration accuracy, unit norm and native hardware equivalence are outside the selected goals.

Artifacts follow the gold model reference shape. Observed actor is gpt-6.1-sol/high, differing from reference default medium; actual configuration is not relabeled. Current format/exact receipt checks pass under the observed configuration. No secondary proof agent ran.

Recorded stage costs follow (seconds, tokens, bytes). Both proofs share one verify run: count it once. All failed iterations and tool retries are included; cache/reasoning token subsets are not added twice.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
"""+'\n'.join(rows)+"""

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/verify costs](rocq/report/costs.json). Requested 10ms process-tree RSS samples may miss short peaks/count shared pages twice; GNU individual-process RSS is recorded separately. Model service/desktop memory is unobserved and excluded. Unknown values remain null.

Reproduce both exact goals and full execution correspondence:

    python3 paparazzi/models/float_quat_integrate_fi/rocq/no_error/attempts/001/check.py --all

Use an attempt's check.py for one goal, or --record-run with a fresh active metered run when retaining new receipts. Preserve closed runs and numbered attempts.
""")
h=json.loads((c/'rocq/handoff.json').read_text())
for role,p in [('artifact_acceptance',c/'rocq/report/evidence/artifact-acceptance.json'),('case_index',c/'README.md')]:h['outputs'].append({'role':role,'path':str(p.relative_to(c)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
for row in h['outputs']:row['sha256']=hashlib.sha256((c/row['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Final case report, scopes, witnesses and stage cost references packaged.')
