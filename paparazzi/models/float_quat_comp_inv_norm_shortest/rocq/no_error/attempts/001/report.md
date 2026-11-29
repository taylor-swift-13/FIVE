# no_error: attempt 001

Proved. Three initialized writable nonwrapping 16-byte quaternions, with four binary32 loads each. This is an explicit sufficient writable-input restriction matching the reference chain; read-only input objects are outside this frozen safety domain. No separation, finite-only, unit-norm or sign premise; exact/aligned partial overlaps and NaN/Inf/signed zeros covered. A fresh initialized shared allocation proves the domain inhabited.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The source-exact four comp_inv formulas are certified against the exported AST. The actual argument roles are output a2b, first input a2c and second input b2c. Each sequential assignment reads current memory; initialized cells and caller-local pointer slots survive aligned overlapping writes. No temporary input copy or high-level quaternion-product assumption is introduced.

The actual call chain then performs wrap_shortest and normalize, including the original binary64 zero comparison, component negations, norm > FLT_MIN branch, divisions, norm computation and concrete five_sqrtf C. Continuation-aware all-successor lemmas preserve caller permissions/frames across actual callee allocations and frees. Software sqrt is a checked C implementation in the same model, with no native-libm/correct-rounding premise.

All 59 local modules were freshly cold-compiled. Deterministic GoalBinding instantiates the exact frozen goal types; independent rocq check -silent checks both proofs/certificates and full execution correspondence. Current source/spec/dependency hashes match exact compiled snapshots. Print Assumptions records inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem or CBMC premise was added. All measured construction and compilation evidence is immutable.

CompCert 3.17 x86-64 Linux LP64 little-endian. Unrestricted execution correspondence preserves original blocks, offsets, permissions, actual write prefixes and Mem.loadbytes/memval. Unit-norm precision, mathematical inverse/rotation relations, shortest-rotation numerical guarantees, original firmware libm, complete-firmware and native-hardware equivalence are outside the selected goals. No recheck question, attempt or result exists.

Actual actor gpt-6.1-sol/ultra is recorded without relabeling to reference medium. No secondary worker ran. Both attempts share one complete measured verify run counted once; no fabricated per-goal split. Requested 10ms tool RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the verification boundary.

The exact source expressions negate a2c->qi before multiplication; no floating-point algebraic rewrite moved negation across a multiply. Calls and later writes read current overlapping memory.
