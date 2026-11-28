# float_quat_derivative_lagrange

Completed prepare -> traditional CBMC -> align -> two independent frozen questions -> Rocq proof. No recheck question, attempt or spec-recheck result was generated.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Exact original entry/norm/types frozen; target syntax/layout/CompCert compile passed | [source](prepare/source/float_quat_derivative_lagrange.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 400/400 original properties SUCCESS | [harness](cbmc/harness.c), [ledger](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | Full-domain original Csyntax/Cexec, fresh provenance audit passed | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | proved under the frozen memory precondition | [question](rocq/no_error/problem/Spec.v), [attempt 001](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | proved for all raw argument lists/memory | [question](rocq/termination/problem/Spec.v), [attempt 001](rocq/termination/attempts/001/report.md) |
| Execution correspondence | Eight full-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel receipt](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original entry computes the Lagrange coefficient from float_quat_norm(q), then writes the four derivative fields sequentially. The actual call closure is entry -> norm -> the concrete frozen software five_sqrtf. No original body or arithmetic association was changed. Original binary64 constants, binary32 inner operations and assignment casts remain in the model.

Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 47faa9a29fac2f202c0d34734c4ce970efa839e16aa4ba80ec497f00ffe7733e.

Safety requires initialized writable nonwrapping 16-byte output and input quaternion objects, and initialized readable nonwrapping 12-byte rates. Input quaternion writability is an explicit sufficient proof restriction, although the C entry only reads it. No separation or finite-only premise: exact/partial alias, NaN/Inf and signed zeros are covered. A same-pointer witness establishes that the domain is inhabited. Each store is followed by reads from current memory, so output alias effects on later source reads are preserved.

Termination is Acc over every original Csem successor for all machine argument lists and memories, including invalid/stuck calls. It is independent of the safety precondition and does not choose one evaluation order or a fuel bound.

Traditional CBMC uses twelve arbitrary binary32 cells and 48-byte shared union storage: output/input quaternion offsets 0/16/32 and rates offsets 0/12/24/36. All 400 properties pass, including all outside-output byte checks and both canaries. A [supplementary implementation check](rocq/report/evidence/cbmc-input-confirmation.json) with explicit pre-command source/harness snapshots also passed 400/400. This source-provenance confirmation is traditional BMC, without any Rocq recheck question or theorem.

Proof acceptance used 61 freshly cold-compiled local modules, exact typed GoalBinding for both frozen questions, Print Assumptions, independent rocq check -silent, current source/snapshot validation and the execution gate with recheck-mode none. [Proof report](rocq/report/report.md), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [artifact acceptance](rocq/report/evidence/artifact-acceptance.json). The proof covers actual local allocation/binding/free, nested norm calls, all original expression successors, mixed precision and initialized memory after overlapping writes. No CBMC result is a Rocq axiom.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Correspondence preserves actual block/offset/permissions, failing prefixes and Mem.loadbytes/memval observations over the unrestricted model domain. The frontend and inherited CompCert/Flocq/Stdlib assumptions remain explicit. Native libm equivalence, correct-rounding accuracy, analytic norm stabilization, complete-firmware behavior and hardware equivalence are outside these goals.

Artifacts follow the gold model shape. Actual actor gpt-6.1-sol/high differs from the reference default medium and is recorded without relabeling; the actual-runtime artifact check passes. No secondary proof agent ran. Both attempts share one verify run, counted once. Historical failures and tool retries remain in immutable snapshots and telemetry.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 74.673 | 0.090 | 437399 | 29208576 | complete |
| five-cbmc | 71.678 | 3.040 | 260034 | 134893568 | complete |
| five-align | 142.788 | 34.560 | 360148 | 1451032576 | complete |
| five-problem | 0.750 | 0.010 | 81717 | 11988992 | complete |
| five-verify | 1575.746 | 675.130 | 17415987 | 1142321152 | complete |

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof costs](rocq/report/costs.json). Requested 10ms process-tree RSS sampling may miss peaks/count shared pages twice; GNU individual-process RSS is separate. Model-service/desktop memory is unobserved. Unknown metrics remain null. Inclusive end-to-end totals must not be added to stage totals.

Reproduce both exact goals and execution correspondence:

    python3 paparazzi/models/float_quat_derivative_lagrange/rocq/no_error/attempts/001/check.py --all

Use an attempt check.py for one goal, or --record-run with a fresh metered run to retain new receipts. Closed runs and numbered attempts remain unchanged. This case is staged in Git; no commit or push was requested.

Inclusive end-to-end totals: wall 2177.316 s; tool CPU 714.670 s; input/output/total tokens 19941359/78389/20019748; sampled tool-tree RSS 1451032576 bytes. End-to-end cost audit: complete.

[End-to-end costs](rocq/report/workflow-costs.json), [raw run archive map](rocq/report/evidence/run-archives.json). Inclusive totals are counted once; post-finish metadata/archive/Git refresh is excluded.
