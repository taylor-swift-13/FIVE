# no_error: attempt 001

Proved. Initialized writable nonwrapping 16-byte output quaternion and initialized readable nonwrapping 36-byte input matrix; no separation, finite-only, orthogonality or positive-trace premise. Output initialization is an explicit sufficient proof restriction. Aligned partial overlaps and all-pointer-identical inputs are allowed, and the latter have a concrete formal witness.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof covers all original Csem successors: actual two-pointer/local allocation/binding/free, matrix array addressing, short-circuit conjunction, all four branches, concrete software sqrt, exact mixed-precision operations and four sequential output writes. Matrix fields are read from current memory after each write; overlap effects are preserved. The composed body is definitionally identical to the automatically exported AST.

All 65 local modules were freshly compiled, both frozen goal types were instantiated by deterministic GoalBinding, and an independent rocq check -silent passed. Current original source/spec/import hashes and exact compiled snapshots match. Failed development iterations and costs remain in immutable evidence. No added axiom, admitted theorem or CBMC premise is used; theorem-specific inherited CompCert/Flocq/Stdlib assumptions are retained verbatim in the shared audit.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Actual Mem.loadbytes/memval, permissions and write prefixes are preserved by the separate unrestricted execution correspondence. The selected sqrt binding is concrete repository C. Numerical unit norm, matrix/quaternion round-trip, native libm/correct-rounding and hardware equivalence are outside these goals. No recheck question, attempt or result was generated.

Actual actor gpt-6.1-sol/high, preserved without relabeling to the reference medium default. No secondary proof worker ran. Both attempts reference the same complete verify run; count it once. Requested 10ms RSS sampling may miss peaks and excludes model-server/desktop memory. Post-finish archive/index normalization is outside the closed verification boundary.
