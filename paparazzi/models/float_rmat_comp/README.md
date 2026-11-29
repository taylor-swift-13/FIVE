# float_rmat_comp

Completed prepare -> traditional CBMC -> align -> frozen questions -> Rocq proofs. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Original function/type frozen; C99 syntax, LP64 layout and CompCert compilation passed | [source](prepare/source/float_rmat_comp.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 562/562 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Original unrestricted Csyntax/Cexec exported and provenance audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved under frozen memory precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved for every raw argument list/memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The function composes two 3x3 matrices using nine sequential assignments. With overlapping arguments, later RHS reads can observe earlier output writes; this original behavior is retained. No mathematical matrix-product correctness under alias is assumed. There are no runtime calls, function pointers, volatile operations, assembly or I/O.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 9707ab8aca9260d57b62f6a8f90911dae41fbe8c9af8b3ed9d738c09943c88f4. Exact upstream function and FloatRMat, snapshots, hashes and license retained. No source arithmetic or store order was changed.

Safety requires initialized nonwrapping 36-byte matrices: output writable, both inputs readable, with nine binary32 loads per object. The loads imply alignment. Exact aliases and arbitrary aligned partial overlaps are allowed, with arbitrary NaN/Inf/signed-zero values and no orthogonality premise. Each single store preserves initialized readable float cells and output write permissions. A fresh zero-initialized matrix passed as all three pointers formally proves the domain nonempty.

Termination is Acc over all original Csem successors for every raw machine argument list and memory, including invalid/stuck calls, independent of the safety precondition and without fuel or selected evaluation order.

Traditional CBMC initializes 27 unrestricted binary32 cells across three matrices, selects all three argument positions independently, snapshots 108 bytes and checks every outside-output byte and two canaries. All 562 emitted checks pass, including safety checks and unwinding assertions at unwind 1. Inputs were snapshotted before invocation. Its exact-alias/disjoint layouts are finite; the Rocq proof independently covers arbitrary aligned partial overlaps.

Proof acceptance freshly cold-compiled 40 local modules, instantiated exact typed GoalBinding for both frozen questions and ran independent rocq check -silent. [Source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [original-source audit](rocq/report/evidence/source-scope-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The Plan certificate checks the actual exported AST; all possible expression evaluation orders are retained. No CBMC result is a Rocq premise.

CompCert 3.17 x86-64 Linux LP64 little-endian. Correspondence preserves original blocks, offsets, permissions, initialized/uninitialized bytes, failing write prefixes and Mem.loadbytes/memval across unrestricted raw states. Trust includes the recorded frontend and inherited CompCert/Flocq/Stdlib assumptions. No complete-firmware, GCC/native hardware, real-arithmetic accuracy or orthogonality-preservation theorem is claimed.

Gold artifact structure and current receipts pass under the actual gpt-6.1-sol/high configuration. Reference default medium differs and is recorded without relabeling. No secondary worker ran. Both proofs share one measured verify run counted once; failed development iterations remain in immutable telemetry.

| Stage | Raw wall seconds | Raw tool CPU seconds | Total tokens | Sampled tool RSS bytes | Built-in cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 40.454 | 0.080 | 63187 | 31522816 | complete |
| five-cbmc | 61.719 | 12.960 | 341655 | 220090368 | complete |
| five-align | 77.096 | 76.300 | 946012 | 1501609984 | incomplete |
| five-problem | 56.576 | 0.040 | 319598 | 15917056 | complete |
| five-verify | 417.266 | 147.230 | 5178617 | 1592172544 | complete |
[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json).

The raw align cost audit is incomplete: a metered outer exporter command and its linked child include the same tool resources. Raw receipts and audit failures remain unchanged; their CPU total must not be added directly. Final normalized accounting independently checks the original GNU receipts, selects outer commands once and excludes that linked child's duplicate resource totals. It retains actual wall boundaries and the token event-ID union. Requested 10ms tool-tree RSS sampling can miss peaks/count shared pages twice; individual-process GNU RSS is separate. Model-service/desktop memory is unobserved. Inclusive totals must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_rmat_comp/rocq/no_error/attempts/001/check.py --all

Use an individual attempt checker for one goal, or --record-run with a fresh measured run for new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Normalized resource accounting (outer commands selected once; original audit flags preserved):

| Stage | Wall seconds | Tool CPU seconds | Sampled tool RSS bytes |
| --- | ---: | ---: | ---: |
| five-e2e | 800.366 | 1.180 | 65204224 |
| five-prepare | 40.454 | 0.080 | 31522816 |
| five-cbmc | 61.719 | 12.960 | 220090368 |
| five-align | 77.096 | 41.850 | 1501609984 |
| five-problem | 56.576 | 0.040 | 15917056 |
| five-verify | 417.266 | 147.230 | 1592172544 |

The five-e2e row above is its own wrapper commands for CPU/RSS; its wall time is the direct full invocation boundary. Inclusive measured total: 800.366 wall seconds, 203.340 tool CPU seconds, 7712613 total tokens, 1592172544 sampled peak tool RSS bytes. [Workflow costs](rocq/report/workflow-costs.json), [normalized audit](rocq/report/evidence/normalized-cost-audit.json), [recomputation script](rocq/report/evidence/normalize-costs.py), [immutable run archive map](rocq/report/evidence/run-archives.json). Built-in align/end-to-end cost audits remain incomplete; the independent normalized audit passed.
