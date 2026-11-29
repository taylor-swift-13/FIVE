# float_quat_of_rmat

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
| five-prepare | 68.829 | 0.120 | 512147 | 35012608 | complete |
| five-prepare | 0.948 | 0.010 | 0 | 11669504 | complete |
| five-cbmc | 65.505 | 26.870 | 536349 | 245653504 | complete |
| five-align | 105.283 | 33.770 | 1097182 | 1448591360 | complete |
| five-problem | 37.943 | 0.090 | 854290 | 28753920 | complete |
| five-verify | 807.018 | 267.010 | 7590363 | 1111220224 | complete |

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss short peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknown values remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_quat_of_rmat/rocq/no_error/attempts/001/check.py --all

Use an attempt check.py for one goal, or --record-run with a fresh metered run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Inclusive end-to-end totals: wall 1283.232 s; tool CPU 329.570 s; input/output/total tokens 12476655/56016/12532671; sampled tool-tree RSS 1448591360 bytes. End-to-end cost audit: complete.

[End-to-end costs](rocq/report/workflow-costs.json), [raw run archive map](rocq/report/evidence/run-archives.json). Inclusive totals are counted once; post-finish metadata/archive/Git refresh is excluded.
