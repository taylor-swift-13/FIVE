# float_quat_normalize

Requested workflow completed with two frozen questions: no_error and termination. Recheck was explicitly excluded from generation and proof.

| Stage | Result | Artifacts |
| --- | --- | --- |
| prepare | reused, passed | [source](prepare/source/float_quat_normalize.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | 77/77 original properties SUCCESS | [harness](cbmc/harness.c), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| align | passed provenance audit; full-domain Csyntax/Cexec model | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| problem | exactly two questions frozen | [NoError](rocq/no_error/problem/Spec.v), [AllSuccessorsTerminate](rocq/termination/problem/Spec.v) |
| verify | both goals proved; eight execution obligations proved | [NoError attempt](rocq/no_error/attempts/001/report.md), [termination attempt](rocq/termination/attempts/001/report.md), [execution contract](rocq/execution-contract.json), [report](rocq/report/report.md) |

NoError assumes a nonwrapping, initialized writable 16-byte FloatQuat object. All four components are arbitrary binary32, including NaN/Inf. Every original Csem reachable state progresses or is a normal return. A formal memory witness shows that this domain is nonempty. Termination covers every argument list and every memory, including invalid/stuck calls, through Acc over all original successors. These are distinct claims.

The unchanged original entry is Paparazzi abfee3dd56eeab12c528635504a429db3daf409a, sw/airborne/math/pprz_algebra_float.h:383. Prepared entry SHA-256: 7273366c7b1abe50f1a5e9ad8e8f0e2c12e6ec108d3af3af29e1fb8fb5a10511. The original arithmetic tree is retained; only entry linkage is exposed. sqrtf remains explicitly bound to the included five_sqrtf C implementation. No original-libm equivalence or numerical unit-norm accuracy theorem is claimed.

Acceptance used a fresh full 54-module compilation, exact typed GoalBinding for each frozen goal, independent rocq check, current source/dependency hash validation, and the execution gate with recheck-mode none. [Artifact acceptance](rocq/report/evidence/artifact-acceptance.json) records the exact scope. No recheck question, attempt, or spec-recheck.json exists; the 77 CBMC checks are not counted as Rocq rechecks.

Artifacts use the gold model reference structure. Actual runtime is gpt-6.1-sol / high, recorded from the session. The reference's default medium runtime profile therefore differs; all other format/current-proof receipt checks pass under the observed configuration. Raw inherited assumptions, development failures and the resolved recorder-index finding are retained. Model-server/desktop memory remains unobserved.

Recorded stage costs follow. Units: seconds, tokens, bytes. Prepare is the previously recorded reused phase. Both Rocq proofs share one verify run; count it once. Token cache/reasoning subsets are in the cost JSON and are not added to totals. The e2e summary below is measured directly and deduplicates event IDs; do not sum overlapping stage wall times or tokens.

| Stage | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes |
| --- | ---: | ---: | ---: | ---: |
| five-prepare | 658.0149347782135 | None | 5545364 | None |
| five-cbmc | 127.58362174034119 | 0.27 | 768880 | 35454976 |
| five-align | 171.87053275108337 | 52.129999999999995 | 1620906 | 1449119744 |
| five-problem | 113.07686424255371 | 0.1 | 838974 | 19238912 |
| five-verify | 2876.6670513153076 | 426.50999999999976 | 28000641 | 1084289024 |

[Prepare costs](prepare/report/costs.json) · [CBMC costs](cbmc/report/costs.json) · [Align costs](align/report/costs.json) · [Authoring/verify costs](rocq/report/costs.json)

Null historical prepare CPU/RSS values mean unavailable, not zero; its original receipt and limitation are retained. Tool-tree RSS uses requested 10ms samples, may miss peaks, and may count shared pages twice. GNU maximum single-process RSS is recorded separately. Recorder/watcher overhead and model service memory are outside the launched-tool resource scope.

Reproduce one goal using its attempt check.py, or both plus execution correspondence with:
python3 paparazzi/models/float_quat_normalize/rocq/no_error/attempts/001/check.py --all

Use --record-run with a fresh active metered run to retain new acceptance receipts. Historical attempts and closed run snapshots must not be overwritten.

Measured e2e boundary (current stages, excluding reused prepare): wall 3456.783 s; launched-tool CPU 481.200 s; input 32026498 + output 130016 = 32156514 tokens, including 31744256 cached input tokens as a subset; sampled tool-tree RSS peak 1449119744 bytes. E2e and all newly run stage cost audits are complete. [E2e cost record](rocq/report/workflow-costs.json), [execution gate accepted](rocq/report/evidence/telemetry/20261127T105537-42e360ca93/five-e2e/logs/005-007-final-execution-correspondence-gate-no-recheck.stdout.log), [raw-run archive map](rocq/report/evidence/run-archives.json).
