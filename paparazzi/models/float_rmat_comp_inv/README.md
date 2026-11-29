# float_rmat_comp_inv

Completed prepare -> traditional CBMC -> align -> frozen questions -> Rocq proofs. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Original function/type frozen; C99 syntax, LP64 layout and CompCert compilation passed | [source](prepare/source/float_rmat_comp_inv.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 562/562 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Original unrestricted Csyntax/Cexec exported and provenance audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved under frozen memory precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved for every raw argument list and memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original function composes two 3x3 matrices using transposed read indices for m_b2c and nine sequential assignments. Source parameter roles are output m_a2b, first input m_a2c and second input m_b2c. With overlapping arguments, later reads can observe earlier writes; that actual behavior is retained. There are no runtime calls, function pointers, volatile operations, assembly or I/O.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 5a720840bc90cf2255bb01648893144667088ed20218ebd0fa7d6c53902c0324. Original function and FloatRMat definitions, snapshots, hashes and license retained. No source indices, arithmetic association or store order were changed.

Safety requires initialized nonwrapping 36-byte matrices: output writable and both inputs readable, with nine binary32 loads per object. The loads imply alignment. Exact aliases and arbitrary aligned partial overlaps are allowed, with arbitrary NaN/Inf/signed-zero values and no orthogonality premise. Each aligned single store preserves initialized readable float cells and output permissions. A fresh zero-initialized matrix shared by all three pointers formally witnesses a nonempty input domain.

Termination is Acc over every original Csem successor for every raw machine argument list and CompCert memory, including invalid/stuck calls. It is independent of safety and uses neither fuel nor a selected evaluation order.

Traditional CBMC initializes 27 unrestricted binary32 cells across three matrices, selects all three argument positions independently, snapshots 108 bytes and checks every outside-output byte and two canaries. All 562 emitted checks pass, including safety checks and unwinding assertions at unwind 1. Inputs were captured before invocation. Its exact-alias/disjoint layouts are finite; the Rocq safety proof independently covers arbitrary aligned partial overlaps.

Acceptance freshly cold-compiled 40 local dependency modules, instantiated exact typed GoalBinding for both frozen questions and ran independent rocq check -silent. [Source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [original-source audit](rocq/report/evidence/source-scope-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The Plan certificate checks the exact exported AST, including transposed indices and source parameter roles. Every RHS reads current memory; all expression evaluation orders are retained. No new axiom, admitted theorem or CBMC premise was added. All construction, compilation and source snapshots remain in immutable telemetry.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Correspondence preserves original blocks, offsets, permissions, initialized/uninitialized bytes, actual write prefixes and Mem.loadbytes/memval on unrestricted raw states. Trust includes the recorded frontend and inherited CompCert/Flocq/Stdlib assumptions. Mathematical inverse, transpose-product accuracy, orthogonality preservation, complete-firmware and GCC/native hardware equivalence are outside the selected goals.

Gold structure and current receipts pass under the actual gpt-6.1-sol/high configuration. Reference default medium differs and is recorded without relabeling. No secondary worker ran. Both proofs share one complete measured verify run counted once; no fabricated per-goal allocation.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 32.428 | 0.080 | 640433 | 31887360 | complete |
| five-cbmc | 37.252 | 15.760 | 0 | 224686080 | complete |
| five-align | 37.240 | 40.640 | 330753 | 1504100352 | complete |
| five-problem | 1.156 | 0.010 | 0 | 15953920 | complete |
| five-verify | 167.289 | 141.040 | 2020714 | 1391030272 | complete |
[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss short peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved; unknown values remain null. Inclusive end-to-end costs must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_rmat_comp_inv/rocq/no_error/attempts/001/check.py --all

Use an individual attempt checker for one goal, or --record-run with a fresh measured run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no new commit or push is part of this task.

Inclusive end-to-end measurement: 378.168 wall seconds, 198.580 tool CPU seconds, 3991678 total tokens, 1504100352 sampled peak tool RSS bytes. [Workflow costs](rocq/report/workflow-costs.json), [immutable run archive map](rocq/report/evidence/run-archives.json). End-to-end cost audit: complete.
