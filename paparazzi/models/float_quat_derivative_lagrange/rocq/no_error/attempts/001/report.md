# no_error: attempt 001

Proved. Initialized writable nonwrapping 16-byte output and input quaternion objects and initialized readable nonwrapping 12-byte rates. Input quaternion writability is an explicit sufficient proof restriction, although C only reads it. No separation or finite-only restriction; all-pointer-identical and aligned partial alias, NaN/Inf and signed zeros are included. The domain is formally inhabited.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal binding](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof follows all original Csem successors, actual allocation/binding/free, the nested norm/software-sqrt calls and exact float/double casts. Each output store is followed by reads from the current memory, preserving original alias behavior; the input quaternion is not cached. The composed body is definitionally identical to the exported source AST.

All 61 local modules were freshly compiled with exact typed GoalBinding and an independent rocq check -silent. No new axiom, admitted theorem or CBMC premise is used. Inherited CompCert/Flocq/Stdlib assumptions are recorded verbatim in the shared source-and-assumptions audit. Source, specs and compiled dependency snapshots match current hashes; failed development iterations remain in evidence.

CompCert 3.17 x86-64 Linux LP64 little-endian. The selected sqrt is the concrete frozen software implementation. This proves safety/termination and full execution correspondence, without a native libm-equivalence or analytic norm-stabilization theorem. No recheck question, attempt or spec-recheck result exists.

Actual actor gpt-6.1-sol/high; reference default is medium. No secondary worker or runtime relabeling. Both attempts share one complete verify run, counted once; failures and actual tools are included. Requested 10ms RSS samples exclude model-server/desktop memory and may miss peaks. Post-finish archive/index normalization is excluded from the closed verification boundary.
