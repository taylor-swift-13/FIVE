# float_quat_tilt_twist

Completed prepare -> traditional CBMC -> align -> frozen questions -> Rocq proofs. No recheck question, attempt or result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Original C, types, macros and call closure frozen; C99, LP64 layout and CompCert checks passed | [source](prepare/source/float_quat_tilt_twist.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 640/640 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Unrestricted original Csyntax/Cexec exported and source audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved under frozen writable-quaternion premise | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved for every raw argument list and memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original function inverts quat, rotates the z axis, constructs the cross-product axis and tilt fields, normalizes tilt, and computes twist with inverse composition, shortest-sign wrapping and normalization. All arithmetic, signs, evaluation order choices and actual call order remain in the exported AST. The main shape certificate covers its 14 top-level expressions.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 a73fc9dd9af95fc30f28a1ed43dedb93a532de625187ae0ea5fc8c3fbd9a4abb. Original FloatQuat/FloatVect3, SQUARE, QUAT_EXPLEMENTARY, QUAT_INVERT and VECT3_CROSS_PRODUCT definitions, source snapshots/hashes and license are retained.

The closure contains nine internal functions: tilt_twist, invert, vmult, inv_comp_norm_shortest, inv_comp, wrap_shortest, normalize, norm and concrete five_sqrtf. Both backends consume the same existing software sqrt C fixture. No runtime external callback, function pointer, volatile access, assembly or I/O occurs.

Safety requires all three caller objects (tilt, twist, quat) to be initialized Writable nonwrapping 16-byte quaternions with four binary32 loads each. This is an explicit sufficient restriction: read-only input and uninitialized caller outputs are outside this frozen domain. Exact aliases and arbitrary aligned partial overlaps are allowed. NaN/Inf/signed zeros are included without finite-only, unit-norm or nonsingular-geometry assumptions. A shared initialized allocation proves the domain inhabited.

Fresh local qinv and z_rot begin uninitialized. Actual call summaries prove all four qinv and three z_rot fields are written before reads. The exact 12-byte vector output is connected to typed float loads. Every later call reads current memory, including caller overlaps; no input snapshot or mathematical decomposition premise is introduced. Termination independently proves Acc over every original successor for every raw argument list and memory, including stuck calls, without fuel or a chosen evaluation order.

Traditional CBMC initializes 12 unrestricted binary32 cells across three quaternions and independently selects tilt, twist and quat positions, covering exact aliases and disjoint layouts. It snapshots 48 bytes, checks every byte outside the union of the two outputs, and checks two canaries. All 640 emitted checks pass, including unwinding assertions at unwind 1. Its finite layouts do not replace the separate Rocq proof over the frozen domain.

Acceptance freshly cold-compiled all 74 local dependency modules, instantiated deterministic exact typed GoalBinding for both questions, and passed independent rocq check -silent. [Source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [original-source audit](rocq/report/evidence/source-scope-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). No new axiom, admitted theorem or CBMC premise was added. Failures, retries and successful checks are retained.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Execution correspondence preserves original blocks, offsets, permissions, initialized/uninitialized bytes, actual write prefixes and Mem.loadbytes/memval. Trust includes the recorded frontend and inherited CompCert/Flocq/Stdlib assumptions. Geometric tilt/twist decomposition correctness, numerical/singular-case accuracy, original firmware libm/correct rounding, whole-firmware and native-hardware equivalence are outside the selected goals.

Gold structure and exact receipts pass under actual gpt-6.1-sol/high. Reference medium differs and is recorded without relabeling. No secondary worker ran. The two proofs share one measured verify run, counted once; no fabricated per-goal allocation.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 90.534 | 0.120 | 826207 | 42303488 | complete |
| five-cbmc | 102.373 | 34.810 | 847815 | 307294208 | complete |
| five-align | 38.126 | 41.920 | 430265 | 1505296384 | complete |
| five-problem | 1.238 | 0.020 | 0 | 16064512 | complete |
| five-verify | 1406.814 | 323.170 | 10103003 | 1227091968 | complete |

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms tool-tree RSS sampling may miss short peaks or count shared pages twice. GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknowns remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_quat_tilt_twist/rocq/no_error/attempts/001/check.py --all

Individual attempt checkers select one goal. Use --record-run with a fresh measured run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Inclusive end-to-end measurement: 1742.912 wall seconds, 402.970 tool CPU seconds, 13874069 total tokens and 1505296384 sampled tool-tree RSS bytes. [Workflow costs](rocq/report/workflow-costs.json), [run archive map](rocq/report/evidence/run-archives.json), [inclusive cost audit](rocq/report/evidence/cost-audit-five-e2e.stdout.log). Count this inclusive record once, without adding stage totals. Final archive/index/Git refresh is outside its finished measurement boundary.
