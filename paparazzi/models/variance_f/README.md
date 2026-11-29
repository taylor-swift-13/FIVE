# variance_f: formal NaN counterexample

All three selected propositions are proved under the frozen input domain: original Csem execution safety, all-successor termination, and nonvacuous actual-NaN/zero-variance refutation. The original C and generated model remain unchanged.

**Input scope:** exactly 65536 initialized Readable positive-zero binary32 samples, nonwrapping pointer range. Read-only input is permitted; the two covariance arguments intentionally alias. Fresh locals are proved initialized before reads. A constructive finite-store induction proves this domain inhabited. Larger length families and arbitrary-array numerical accuracy are outside these questions.

| Stage | Result | Evidence |
| --- | --- | --- |
| prepare | Original variance_f/covariance_f source, types, target and hashes frozen | [source](prepare/source/variance_f.c), [bindings](prepare/source/bindings.json), [report](prepare/report/report.md) |
| CBMC | Inconclusive at unwind 16; only the unwinding assertion fails | [scope](cbmc/request.json), [all original IDs/traces](cbmc/properties.json), [results](cbmc/results.json), [report](cbmc/report/report.md) |
| Native replay | GCC O0/O2 both observed NaN at n=65536 | [replay](cbmc/native-replay.json) |
| align | Original unrestricted Csyntax/Cexec model, freshly provenance-audited | [Source](align/model/Source.v), [Execution](align/model/Execution.v), [manifest](align/model/compcert-manifest.json), [report](align/report/report.md) |
| NoError | Proved for every reachable original state under the stated domain | [question](rocq/no_error/problem/Spec.v), [attempt](rocq/no_error/attempts/001/report.md) |
| AllSuccessorsTerminate | Proved under the same domain, covering every successor | [question](rocq/termination/problem/Spec.v), [attempt](rocq/termination/attempts/001/report.md) |
| ZeroVarianceRefutation | A normal return exists; every normal return is the actual NaN value | [question](../../relations/variance_zero/problem/Spec.v), [attempt](../../relations/variance_zero/attempts/001/report.md) |
| Execution correspondence | Eight unrestricted raw-domain obligations proved; gate accepted | [contract](rocq/execution-contract.json), [kernel](rocq/report/evidence/execution-kernel-evidence.json), [gate](rocq/report/evidence/execution-gate.json) |

The original function calls covariance_f(array,array,n). The loop accumulates sumX, sumY and sumXY, then returns sumXY/n - sumX*sumY/(n*n). **n*n is a uint32 multiplication before conversion to float.** At 65536 it wraps to zero. All three sums remain positive zero, so the second quotient is 0.f/0.f and the actual return is NaN. The mathematical variance of this zero array is zero.

The proof follows the actual Sfor and postincrement. The invariant retains initialized parameter/local slots, 0<=i<=65536 and all three positive-zero sums. Each read uses i<n; the three actual sequential stores preserve the invariant. The natural measure 65536-i decreases before the next test. All original expression-reduction orders are covered. Return existence is derived from the all-successor total proof, and the final expression equals the frozen ActualResult exactly. No loop replacement, finite evaluation replay or CBMC/native premise is used.

Fresh local allocation, parameter binding, field loads/stores and cleanup preserve original valid blocks, permissions, loads and Mem.loadbytes/memval. Old input bytes remain unchanged. The source-exact body and wrapper shapes are proved against the exported AST. The local closure extension includes Sfor, Kfor2/3/4 and Epostincr without restricting the original model.

Acceptance freshly cold-compiled all 43 local modules, compiled deterministic GoalBinding certificates for all three exact frozen types and passed independent rocq check. [Acceptance](rocq/report/evidence/artifact-acceptance.json), [source/assumptions audit](rocq/report/evidence/source-and-assumptions-audit.json), [source scope](rocq/report/evidence/source-scope-audit.json). Print Assumptions retains inherited CompCert/Flocq/Stdlib assumptions; no new axiom or admitted proof. The typing-only authoring correction and all rejected development checks remain recorded.

Original CBMC has 33 SUCCESS entries and one unwinding failure. Its chosen bound cannot complete this 65536-iteration execution, so post-return numerical checks are not covered; this is not a completed CBMC counterexample or a passing full check. Native replay is empirical. No independent CBMC recheck question, attempt or result was generated.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Upstream Paparazzi pin abfee3dd56eeab12c528635504a429db3daf409a. Prepared C SHA-256 f162ee85f8a1c790905e854c077529012ee3206c0cfae42623a4bc31137a4f28. Original source/header/license snapshots retained. The trust boundary includes the frontend and inherited semantic libraries. Floating exception flags, GCC/native binary equivalence and native/model NaN-payload equivalence are outside scope.

Gold structure and exact receipts pass under observed primary gpt-6.1-sol/ultra plus medium helper jobs. Default reference medium differs for the primary actor and is recorded without relabeling.

**Cost accounting is incomplete.** Historical e2e/align runs have no terminal boundary; a primary development timeout lacks a GNU CPU receipt; one helper lost command metadata and another retained an incorrect tool-workflow classification. Raw logs/audits are preserved. Independent helper jobs overlapped primary tools, and combined RSS was not sampled. Unknown values remain null. [Accounting limits](rocq/report/evidence/measurement-limitations.json), [historical boundaries](rocq/report/evidence/historical-boundaries.json). These limits are separate from the passed formal checks.

| Recorded invocation | Wall seconds | Tool CPU seconds | Total tokens | Sampled tool RSS bytes | Raw cost audit |
| --- | ---: | ---: | ---: | ---: | --- |
| five-prepare | 116.264 | 0.080 | 895086 | 33980416 | complete |
| five-cbmc | 121.299 | 1.330 | 968980 | 215171072 | complete |
| five-align | 109.750 | 0.250 | 921784 | 71680000 | complete |
| five-problem | 0.242 | 0.040 | 0 | 32833536 | complete |
| five-problem | 0.289 | 0.020 | 0 | 11706368 | complete |
| five-verify | 1924.174 | null | 24213325 | 15378698240 | incomplete |
| five-verify/closure_initial | 250.512 | null | 1105737 | null | incomplete |
| five-verify/closure_checked | 115.856 | 57.600 | 753859 | 978022400 | incomplete |
| five-verify/witness_checked | 78.802 | 28.020 | 600394 | 1237618688 | complete |

[Prepare costs](prepare/report/costs.json), [CBMC costs](cbmc/report/costs.json), [align costs](align/report/costs.json), [question/proof/helper costs](rocq/report/costs.json). Child invocation boundaries are preserved. Shared records across goals must be deduplicated by run/token event ID. Nested authoring-repair costs are included by their parent verify invocation; no per-goal split is invented. Case-exclusive helper-session usage and the current e2e boundary are reported separately from unknown historical totals. Sampled RSS can miss short peaks or count shared pages twice; model-service/desktop memory is not observed.

Reproduce all three exact goals and execution correspondence:

    python3 paparazzi/models/variance_f/rocq/no_error/attempts/001/check.py --all

Use an individual checker to select one goal. New checks should use a fresh measured run; closed evidence is immutable. This case is staged in Git; no new commit or push is part of this task.

Current continuation inclusive wall: 2533.586 seconds. Unique primary/helper model usage: 31603930 tokens (31481949 input, 121981 output; cache and reasoning are subsets). Full tool CPU and combined parallel RSS are null; 413.540 seconds is only the recorded CPU lower bound. Full historical case totals remain null. [Inclusive workflow costs](rocq/report/workflow-costs.json), [raw inclusive audit](rocq/report/evidence/cost-audit-five-e2e.stdout.log), [archive map](rocq/report/evidence/run-archives.json).

Functional relation: [zero-input variance](../../relations/variance_zero/README.md). The expected zero result is refuted at 65536 samples. The canonical frozen question and attempt now live in `paparazzi/relations/variance_zero/`; shared execution/safety support stays in the model. Historical logs retain their original paths, resolved by the relation relocation map.
