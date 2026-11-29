# float_quat_inv_comp_norm_shortest

Completed prepare -> traditional CBMC -> align -> frozen questions -> Rocq proofs. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Exact original call closure/types/macros frozen; C99 syntax, LP64 layout and CompCert checks passed | [source](prepare/source/float_quat_inv_comp_norm_shortest.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 472/472 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Original unrestricted Csyntax/Cexec exported and source audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved under frozen writable-quaternion precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved for every raw argument list/memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original entry performs float_quat_inv_comp, wrap_shortest and normalize in that order. The four inverse-composition signs and arithmetic associations are preserved. Output is b2c, first input a2b and second input a2c. Every sequential assignment reads current memory; no temporary input copy or alias adaptation was introduced.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 d0580c0c65b0a06564c535b45ed2d48f3c12e9b70faf9843903b960eb83dd133. Original function definitions, FloatQuat, SQUARE/QUAT_EXPLEMENTARY, snapshots, hashes and license retained. The original binary64 zero comparison, component negations, norm > FLT_MIN branch and float divisions remain.

Actual closure contains six internal functions: entry, inverse composition, wrap_shortest, normalize, norm and concrete five_sqrtf. The square-root binding is the existing frozen software C fixture, identically consumed by both backends; it is not an assumed mathematical sqrt or recovered original firmware libm. Its target-specific union/bit behavior and source provenance are explicit. No runtime external callback, function pointer, volatile operation, assembly or I/O occurs.

Safety requires three initialized Writable nonwrapping 16-byte quaternions, each with four binary32 loads. This is an explicit sufficient input restriction matching the reference chain: read-only input objects are outside this frozen safety domain. Loads imply alignment. Exact aliases and arbitrary aligned partial overlaps are allowed; NaN/Inf and signed zeros are included without finite-only, unit-norm or sign assumptions. A shared initialized allocation formally witnesses a nonempty domain.

Termination is Acc over every original Csem successor for every raw machine argument list and CompCert memory, including invalid/stuck calls. It is independent of the safety premise and uses neither fuel nor a selected evaluation order.

Traditional CBMC initializes 12 unrestricted binary32 cells across three quaternions and selects all three pointer positions independently, including exact aliases and disjoint layouts. It snapshots 48 bytes and checks each outside-output byte and two canaries. All 472 emitted checks pass, including unwinding assertions at unwind 1. Full source/header/harness inputs were captured before invocation. Finite harness layouts do not replace the unrestricted execution model or separate Rocq safety-domain proof.

Acceptance freshly cold-compiled all 59 local dependency modules, instantiated deterministic exact typed GoalBinding for both frozen questions and ran independent rocq check -silent. [Source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [original-source audit](rocq/report/evidence/source-scope-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The four inverse formulas are checked against the actual exported AST. All expression evaluation orders, actual callee allocations/free and caller permissions/frames are retained. No new axiom, admitted theorem or CBMC premise was added.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Execution correspondence preserves original blocks, offsets, permissions, initialized/uninitialized bytes, actual write prefixes and Mem.loadbytes/memval over unrestricted raw states. Trust includes the recorded frontend and inherited CompCert/Flocq/Stdlib assumptions. Unit-norm precision, mathematical inverse/rotation relations, shortest-rotation numerical accuracy, original firmware libm/correct rounding, complete-firmware and native-hardware equivalence are outside the selected goals.

Gold structure and current receipts pass under actual gpt-6.1-sol/high. Reference default medium differs and is recorded without relabeling. No secondary worker ran. Both proofs share one complete measured verify run counted once; no fabricated per-goal allocation. All construction, compilation and snapshots remain immutable.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 67.405 | 0.070 | 714074 | 33857536 | complete |
| five-cbmc | 68.214 | 8.240 | 366084 | 149934080 | complete |
| five-align | 37.094 | 41.530 | 737776 | 1315225600 | complete |
| five-problem | 1.268 | 0.010 | 0 | 14708736 | complete |
| five-verify | 350.989 | 260.080 | 4661558 | 1108819968 | complete |
[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss short peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknown values remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_quat_inv_comp_norm_shortest/rocq/no_error/attempts/001/check.py --all

Use an individual attempt checker for one goal, or --record-run with a fresh measured run for new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Inclusive end-to-end measurement: 603.355 wall seconds, 311.320 tool CPU seconds, 7645954 total tokens, 1315225600 sampled peak tool RSS bytes. [Workflow costs](rocq/report/workflow-costs.json), [immutable run archive map](rocq/report/evidence/run-archives.json). End-to-end cost audit: complete.
