# Zero-input variance relation — refuted

The expected functional relation is: on a nonempty array of positive-zero binary32 samples, a normally returning `variance_f` call returns zero. The checked counterexample fixes the length to **65536**: a normal return exists, and every normal return is the exact CompCert `ActualResult`, which is NaN and differs from `Float32.zero`. The mathematical zero-variance relation is refuted; the theorem `ZeroVarianceRefutation` establishing this refutation is proved.

The canonical question and proof now live here:

- [Frozen proposition](problem/Spec.v), [problem report](problem/report.md), [status](problem/status.json).
- [Proof](attempts/001/Proof.v), [checker](attempts/001/check.py), [attempt report](attempts/001/report.md).
- [Exact goal validation](attempts/001/evidence/goal-validation.json), [kernel receipt](attempts/001/evidence/kernel-evidence.json).
- [Relocation map and historical-evidence policy](relocation.json), [pre-relocation metadata](evidence/relocation-original/manifest.json).

**Scope.** Exactly 65536 initialized Readable positive-zero binary32 samples and a nonwrapping pointer range. Read-only input is allowed; the internal covariance arguments intentionally alias. The observation is the binary32 return value in the frozen CompCert 3.17 x86-64 Linux semantics. Larger length families, arbitrary-array numerical accuracy and native NaN-payload equivalence are outside scope.

The original expression contains `sumXY/n - sumX*sumY/(n*n)`. All sums remain positive zero. The uint32 multiplication `65536*65536` wraps modulo 2^32 to zero before conversion to float, causing `0.f/0.f` and hence NaN. The [original C](../../models/variance_f/prepare/source/variance_f.c) is unchanged.

The [model case](../../models/variance_f/README.md) retains shared execution lemmas, the [constructive input witness](../../models/variance_f/rocq/support/Witness.v), and its safety and all-successor termination questions. The relation directly imports these shared checked lemmas. Original CBMC remains inconclusive at unwind 16; no recheck is generated.

Reproduce this relation from the repository root:

    python3 paparazzi/relations/variance_zero/attempts/001/check.py

Original authoring/proof costs remain in [attempt costs](attempts/001/costs.json); shared records are counted once. [Relocation cold-check report](report/report.md) and [costs](report/costs.json) record the fresh checks separately. Historical logs and source snapshots preserve their original paths; `relocation.json` resolves the moved question and attempt prefix.
