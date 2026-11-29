# float_rmat_reorthogonalize

Completed prepare -> traditional CBMC -> align -> frozen questions -> Rocq proof. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Exact original entry, renorm_factor, types and macros frozen; syntax/layout/CompCert checks passed | [source](prepare/source/float_rmat_reorthogonalize.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 331/331 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Full-domain original Csyntax/Cexec; provenance audit passed | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved under frozen memory precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved for every raw argument list/memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original function corrects the first two matrix rows using their dot product, forms the third row by a cross product, and applies renorm_factor to each squared row norm. Its 28 actions comprise six initial row-field writes, the error write, nine temporary-row-field writes, three helper calls and nine matrix-cell writes. The helper preserves its near-unit approximation, reciprocal software-square-root branch and zero fallback, including the original short-circuit comparisons, constants, arithmetic association and casts. Actual call closure is entry -> renorm_factor -> concrete frozen five_sqrtf.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 a559d47b10cf26b3a2a84de44b8b27ffe305ae315d494acac96234acfd5c01b5. Original source snapshots, exact types/macros, license and extraction hashes are retained. No original function body or arithmetic was changed; the existing concrete software sqrt binding was selected explicitly.

Safety requires one initialized writable nonwrapping 36-byte matrix with nine binary32 cells. Single-cell loads imply alignment. No finite-only or orthogonality premise is imposed: NaN/Inf and signed zeros are included. A fresh allocation initialized with nine float zeros formally witnesses a nonempty input domain. The proof tracks every local scalar/vector field and every in-place matrix store through actual CompCert memory.

Termination is Acc over all original Csem successors for every raw machine argument list and CompCert memory, including invalid/stuck inputs. It is independent of safety and uses no fuel or selected evaluation order.

Traditional CBMC uses 18 arbitrary binary32 cells in shared storage for two matrices, nondeterministically selects the in-place matrix, snapshots all 72 bytes and asserts each outside-output byte is unchanged, together with two canaries. All 331 emitted checks pass, including bounds/pointers/overflow/division/shift checks and unwinding assertions at unwind 1. Inputs were snapshotted before invocation. No numerical orthogonality or error bound is claimed.

Acceptance used 66 freshly cold-compiled local modules, exact typed GoalBinding for both frozen questions, Print Assumptions, independent rocq check -silent, current source/dependency snapshots and the execution gate with recheck-mode none. [Proof report](rocq/report/report.md), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The certified statement tree is definitionally identical to the exported AST. No CBMC result is a Rocq premise.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Correspondence preserves original blocks, offsets, permissions, initialized/uninitialized bytes, failing prefixes and Mem.loadbytes/memval over the unrestricted model domain. Frontend and inherited CompCert/Flocq/Stdlib assumptions remain explicit. Native libm equivalence, correctly rounded sqrt, numerical improvement of orthogonality, complete-firmware behavior and native hardware equivalence are outside these goals.

Artifacts follow the gold model shape. Actual actor gpt-6.1-sol/high differs from reference default medium and is recorded without relabeling; current receipt checks pass under the observed configuration. No secondary proof worker ran. Both attempts share one complete verify run, counted once. Failed development iterations remain in immutable telemetry.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 116.611 | 0.120 | 373157 | 36327424 | complete |
| five-cbmc | 36.334 | 7.100 | 0 | 171122688 | complete |
| five-align | 103.769 | 33.780 | 1537628 | 1452892160 | complete |
| five-problem | 0.947 | 0.020 | 389217 | 16109568 | complete |
| five-verify | 1150.661 | 278.020 | 13948834 | 1140875264 | complete |
[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss short peaks or count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknown values remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_rmat_reorthogonalize/rocq/no_error/attempts/001/check.py --all

Use an attempt check.py for one goal, or --record-run with a fresh metered run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Inclusive end-to-end measurement: 1615.413 wall seconds, 320.870 tool CPU seconds, 16914308 total tokens, 1452892160 sampled peak tool RSS bytes. [Workflow costs](rocq/report/workflow-costs.json), [immutable run archive map](rocq/report/evidence/run-archives.json). End-to-end cost audit: complete.
