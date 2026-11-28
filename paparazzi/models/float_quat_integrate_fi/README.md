# float_quat_integrate_fi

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
| five-prepare | 62.781 | 0.070 | 337709 | 23232512 | complete |
| five-cbmc | 188.595 | 5.430 | 1450103 | 498728960 | complete |
| five-align | 137.550 | 33.420 | 370419 | 1452765184 | complete |
| five-problem | 0.646 | 0.010 | 0 | 11874304 | complete |
| five-verify | 875.061 | 151.800 | 9116874 | 1389637632 | complete |

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/verify costs](rocq/report/costs.json). Requested 10ms process-tree RSS samples may miss short peaks/count shared pages twice; GNU individual-process RSS is recorded separately. Model service/desktop memory is unobserved and excluded. Unknown values remain null.

Reproduce both exact goals and full execution correspondence:

    python3 paparazzi/models/float_quat_integrate_fi/rocq/no_error/attempts/001/check.py --all

Use an attempt's check.py for one goal, or --record-run with a fresh active metered run when retaining new receipts. Preserve closed runs and numbered attempts.

Recorded e2e: wall 1554.431 s; launched-tool CPU 192.570 s; input 14044983 + output 66956 = 14111939 tokens, with 14011264 cached input as a subset; sampled tool-tree RSS maximum 1452765184 bytes. All stage and e2e cost audits passed. [Workflow costs](rocq/report/workflow-costs.json), [execution gate accepted](rocq/report/evidence/telemetry/20261127T161453-a65b84f58a/five-e2e/logs/002-002-final-execution-gate-no-recheck.stdout.log), [raw-run archive map](rocq/report/evidence/run-archives.json).
