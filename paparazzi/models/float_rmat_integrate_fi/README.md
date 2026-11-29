# float_rmat_integrate_fi

Completed prepare -> traditional CBMC -> align -> frozen questions -> Rocq proofs. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Original functions/types frozen; LP64 layout, C99 syntax and CompCert compilation passed | [source](prepare/source/float_rmat_integrate_fi.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 484/484 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Unrestricted original Csyntax/Cexec exported and provenance audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved under frozen matrix/rates/dt precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved for every raw argument list and memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Copy binding | Actual 36-byte struct assignment proved against extcall_memcpy_sem 36 4 | [proof](rocq/support/Copy.v), [independent kernel](rocq/report/evidence/copy-binding-kernel-evidence.json) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original entry constructs a first-order incremental rotation matrix from dt and angular rates, calls float_rmat_comp into local R_tdt and copies the result to rm. Original source bodies, initializer constants, arithmetic association and call order remain unchanged.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 4d6b069e50b619431371601134c64acc0b32f629dbbf830125a26bfaac210388. Original float_rmat_integrate_fi, float_rmat_comp, FloatRates and FloatRMat definitions, snapshots, hashes and license are retained.

The initial frontend probe left standard memcpy as an external call. Before verification, that call was explicitly bound to the case-authored [five_memcpy36 C helper](prepare/source/five_memcpy36.c), identically consumed by CBMC and CompCert. This helper uses struct assignment and deliberately ignores size; it is only a selected fixed-36-byte implementation, not a general libc memcpy. The original call has sizeof(FloatRMat)==36. Copy.copy_operation_exact proves its actual By_copy operation copies all 36 memval bytes and satisfies standard CompCert memcpy semantics on the aligned disjoint scratch/caller objects. Copy.copy_total connects the actual helper body, stack allocations and cleanup. No original firmware libc implementation equivalence is claimed.

Safety requires an initialized writable nonwrapping 36-byte matrix, initialized readable nonwrapping 12-byte rates and arbitrary binary32 dt. Loads imply alignment. Matrix/rates pointers may alias exactly or partially at aligned offsets. No finite-only or orthogonality premise: NaN/Inf and signed zeros are included. A shared zero-initialized allocation formally witnesses a nonempty domain.

The proof handles both actual local matrices: each of nine initializer writes makes the incremental matrix readable, then the original composition function's nine assignments initialize every cell of initially uninitialized R_tdt. Caller local pointer slots, objects and permissions survive callee allocations/free. The final scratch source is disjoint from caller rm because it is a fresh local allocation; rm and omega need no separation.

Termination is Acc over every original Csem successor for every raw machine argument list and memory, including invalid/stuck calls. It is independent of the safety premise and uses neither fuel nor a selected evaluation order.

Traditional CBMC initializes 18 unrestricted binary32 cells in shared storage for two matrices/six rates, selects matrix/rates independently and uses arbitrary dt. Exact/partial overlap and disjoint layouts are included. It snapshots 72 bytes and checks every outside-output byte and two canaries. All 484 emitted checks pass, including unwinding assertions at unwind 1. Inputs were captured before invocation. Finite harness layouts do not replace the unrestricted Rocq model or its separate safety-domain proof.

Acceptance freshly cold-compiled all 49 local dependency modules, instantiated exact typed GoalBinding for both frozen questions and ran independent rocq check -silent. The copy module also has a separate explicit independent kernel command. [Source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [original source/binding audit](rocq/report/evidence/source-scope-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). Current hashes match actual compiled snapshots. No new axiom, admitted theorem or CBMC premise was added. Failed development iterations remain immutable.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Exact execution correspondence preserves original blocks, offsets, permissions, initialized/uninitialized bytes, failing write prefixes and Mem.loadbytes/memval on unrestricted raw states. The actual call closure contains only the entry, original matrix composition and concrete fixed-size C copy helper, with no runtime external callback, volatile access, assembly or I/O. Trust includes the recorded frontend and inherited CompCert/Flocq/Stdlib assumptions. Numerical integration accuracy, orthogonality, original firmware libc, full-firmware and native hardware equivalence are outside the selected goals.

Gold structure and current receipts pass under actual gpt-6.1-sol/high. Reference default medium differs and is recorded without relabeling. No secondary worker ran. Both proofs share one measured verify run counted once; no fabricated per-goal allocation.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 157.706 | 0.190 | 860123 | 38916096 | complete |
| five-cbmc | 73.879 | 3.390 | 229649 | 115601408 | complete |
| five-align | 37.956 | 41.560 | 468278 | 1502621696 | complete |
| five-problem | 12.502 | 0.020 | 0 | 15900672 | complete |
| five-verify | 1026.829 | 224.980 | 13234898 | 1082589184 | complete |
[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss short peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknown values remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_rmat_integrate_fi/rocq/no_error/attempts/001/check.py --all

The cold checker rebuilds the copy-binding proof as a dependency; the additional recorded explicit Copy kernel command is retained in its receipt. Use an individual attempt checker for one goal, or --record-run with a fresh measured run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Inclusive end-to-end measurement: 1401.057 wall seconds, 271.620 tool CPU seconds, 16108739 total tokens, 1502621696 sampled peak tool RSS bytes. [Workflow costs](rocq/report/workflow-costs.json), [immutable run archive map](rocq/report/evidence/run-archives.json). End-to-end cost audit: complete.
