# no_error: attempt 001

Proved. Initialized writable nonwrapping 36-byte matrix with nine single loads. Arbitrary binary32 cells, including NaN/Inf and signed zero; no orthogonality, finite-only or renorm-range premise. A concrete allocated/initialized matrix proves the domain inhabited.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof follows all original Csem successors, actual pointer/local struct allocation/binding/free, and a certificate for the exact original statement tree with 28 assignments/calls. Component keys prove initialization before each scalar/vector read; separated local fields and matrix writes retain the required initialized values and permissions. Each of three actual renorm calls is connected to the source-exact helper proof.

The helper covers both short-circuit threshold conditions, its near approximation, the nested 1/sqrtf(n) return and zero fallback. Exact original binary32/binary64 operations and casts remain. Concrete software sqrt is executed and proved in the same CompCert memory model; it is not an assumed mathematical sqrt or a CBMC premise. The helper preserves every old readable memory value and access across fresh stack allocation/releases.

All 66 local modules were freshly compiled, exact frozen goal types instantiated by deterministic GoalBinding, and independently checked with rocq check -silent. Current source/spec/import hashes match exact compiled snapshots. Print Assumptions records inherited CompCert/Flocq/Stdlib assumptions verbatim; no new axiom or admitted theorem was added. Historical failures and measured costs remain in immutable evidence.

CompCert 3.17 x86-64 Linux LP64 little-endian. The separate unrestricted execution correspondence preserves actual block/offset/permissions, write prefixes and Mem.loadbytes/memval. Native libm equivalence, correct rounding, numerical orthogonality improvement/error bounds, complete-firmware behavior and hardware equivalence are outside these goals. No recheck question, attempt or result exists.

Actual actor gpt-6.1-sol/high, recorded without relabeling to reference medium. No secondary proof worker ran. Both attempts share one complete verification run, counted once. Requested 10ms RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archive/index normalization is outside the closed verification boundary.
