# termination: attempt 001

Proved. Acc over all original Csem successors for every raw machine argument list and CompCert memory, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof follows all original Csem successors. It allocates/binds actual pointer/scalar parameters and both local matrices, proves each of nine initializer writes, calls the original float_rmat_comp, and proves its nine assignments initialize every cell of initially uninitialized R_tdt. A block-frame postcondition preserves caller locals and permissions across the callee's stack allocation/free. All RHS reads use current memory and all expression evaluation orders remain.

The final original memcpy call has the explicitly frozen five_memcpy36 C binding. Copy.copy_operation_exact proves its actual struct assignment copies all 36 memval bytes and satisfies standard CompCert extcall_memcpy_sem 36 4 under aligned disjoint-object permissions. Copy.copy_total connects this operation to the actual helper body and preserves caller accesses across helper allocation/cleanup. The fixed size is the actual sizeof(FloatRMat); the helper ignores its size argument and is not a general libc implementation. Native libc implementation equivalence is not assumed. [Copy kernel receipt](../../../report/evidence/copy-binding-kernel-evidence.json).

All 49 local modules were freshly cold-compiled, deterministic GoalBinding instantiates both exact frozen goal types, and independent rocq check -silent passed. The copy-binding module also has an explicit independent kernel command. Current source/specification/dependency hashes match exact compiled snapshots. Print Assumptions records inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem or CBMC premise was added. Failed iterations remain immutable.

CompCert 3.17 x86-64 Linux LP64 little-endian. Full execution correspondence preserves original blocks, offsets, permissions, failing write prefixes and Mem.loadbytes/memval on unrestricted raw states. No numerical integration accuracy, orthogonality, original firmware libc, complete-firmware or native-hardware equivalence theorem is claimed. No recheck question, attempt or result exists.

Actual actor gpt-6.1-sol/high is recorded without relabeling to reference medium. No secondary worker ran. Both attempts share one complete verification run counted once; no fabricated per-goal split. Requested 10ms tool RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the verification boundary.
