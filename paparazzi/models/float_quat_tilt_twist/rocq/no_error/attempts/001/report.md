# no_error: attempt 001

Proved. Three initialized writable nonwrapping 16-byte quaternions (tilt, twist, quat), each with four binary32 loads. This is an explicit sufficient restriction: read-only input or initially uninitialized caller outputs are outside this frozen safety domain. Exact aliases and arbitrary aligned partial overlaps are allowed. NaN/Inf/signed zeros are included; no finite-only, unit-norm, sign or nonsingular-geometry assumption. A shared initialized allocation formally witnesses a nonempty domain.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The source-exact main statement shape is proved equal to the exported Csyntax AST. Its 14 operations retain the original three z initializations, inversion, vector rotation, three cross-product assignments, four tilt assignments, normalization and inverse-composition-normalization call. The actual parameter roles are tilt output, twist output and quat input.

Fresh qinv and z_rot begin uninitialized. Continuation-aware summaries prove that inversion writes all four qinv fields and vmult writes all three z_rot fields before their reads. The vector summary retains its exact encoded 12-byte output and derives typed Mfloat32 loads from it. Generic typed-store lemmas preserve readable initialized cells and caller parameters across aligned overlaps. All calls consume current memory; no input copy or mathematical decomposition assumption was added.

The downstream chain includes original inverse-composition formulas, wrap_shortest comparison/negations, normalization threshold/divisions, norm and concrete five_sqrtf C. Actual callee allocations/free, caller permissions and all Csem successor choices are covered.

All 74 local modules were freshly cold-compiled. Deterministic GoalBinding instantiates each exact frozen proposition; independent rocq check -silent checks both proofs, certificates and unrestricted execution correspondence. Current source/spec/dependency hashes match the compiled snapshots. Print Assumptions preserves inherited CompCert/Flocq/Stdlib assumptions verbatim; no new axiom, admitted proof or CBMC premise.

Target: CompCert 3.17 x86-64 Linux LP64 little-endian. Execution correspondence preserves actual blocks, offsets, permissions, write prefixes and Mem.loadbytes/memval. The frozen software sqrt binding is identically consumed by both backends. Geometric decomposition correctness, numerical/singular-case accuracy, original firmware libm/correct rounding, whole-firmware and native-hardware equivalence are outside these selected goals. No recheck question, attempt or result exists.

Actual actor gpt-6.1-sol/high is evidenced by current runtime metadata. No secondary proof worker or configuration relabeling. Reference default medium differs where recorded. Both attempts reference one complete measured verify run, counted once, without fabricated per-goal allocation. All development failures/retries, cold compilation and kernel resources remain recorded. Requested 10ms tool RSS sampling may miss short peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the verification boundary.
