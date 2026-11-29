# Zero-input variance relation — refuted

The expected functional relation is: on a nonempty array of positive-zero binary32 samples, a normally returning `variance_f` call returns zero, the mathematical variance of that input. The checked counterexample fixes the length to **65536**. Under that frozen domain the expected zero result is refuted: a normal return exists, and every normal return is the exact CompCert `ActualResult`, which is NaN and differs from `Float32.zero`.

This entry reuses the existing frozen `ZeroVarianceRefutation` question and its checked attempt as the canonical relation evidence, following the rule to reference an identical frozen question. No second specification, proof attempt or proof-cost allocation is created by this catalog update. The refutation theorem has status **proved**; the expected zero-variance relation is **refuted** on this input.

| Item | Canonical artifact |
| --- | --- |
| Frozen relation/refutation proposition | [Spec.v](../../models/variance_f/rocq/zero_variance_refutation/problem/Spec.v) |
| Quantifiers and scope | [problem report](../../models/variance_f/rocq/zero_variance_refutation/problem/report.md) |
| Checked proof and method | [Proof.v](../../models/variance_f/rocq/zero_variance_refutation/attempts/001/Proof.v), [attempt report](../../models/variance_f/rocq/zero_variance_refutation/attempts/001/report.md) |
| Constructive nonempty input domain | [Witness.v](../../models/variance_f/rocq/support/Witness.v) |
| Exact goal and independent kernel receipts | [goal validation](../../models/variance_f/rocq/zero_variance_refutation/attempts/001/evidence/goal-validation.json), [kernel evidence](../../models/variance_f/rocq/zero_variance_refutation/attempts/001/evidence/kernel-evidence.json) |
| Frozen original implementation and execution | [source](../../models/variance_f/prepare/source/variance_f.c), [execution](../../models/variance_f/align/model/Execution.v) |
| Costs and accounting limitations | [workflow costs](../../models/variance_f/rocq/report/workflow-costs.json), [limitations](../../models/variance_f/rocq/report/evidence/measurement-limitations.json) |

**Input and observation.** Exactly 65536 initialized Readable positive-zero samples, a nonwrapping pointer range, and the frozen CompCert 3.17 x86-64 Linux configuration. Read-only input is allowed; the two arguments of the internal covariance call intentionally alias. The reference observation is zero; the actual observation is the binary32 return value. NaN is classified by the model's `IsNaN`, with inequality to `Float32.zero`; no native NaN-payload equivalence is asserted. Larger lengths and arbitrary-array numerical accuracy are outside the checked scope.

**Failure mechanism.** The original final expression contains `sumXY/n - sumX*sumY/(n*n)`. All sums stay positive zero. The uint32 multiplication `65536*65536` wraps modulo 2^32 to zero before conversion to float, producing `0.f/0.f` and hence NaN. No original C change or loop replacement is involved.

Safety and all-successor termination under the same frozen input domain are separately proved in the [model case](../../models/variance_f/README.md). Original CBMC remains inconclusive at unwind 16; this is a Rocq/CompCert refutation, not a completed CBMC counterexample. No recheck question or run is added.
