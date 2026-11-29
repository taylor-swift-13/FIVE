# termination: attempt 001

Proved. Acc over all original Csem successors for every raw machine argument list and memory, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.

[Frozen question](../../problem/Spec.v), [proof](Proof.v), [checker](check.py), [exact goal validation](evidence/goal-validation.json), [kernel receipt](evidence/kernel-evidence.json), [provenance](provenance.json), [costs](costs.json), [actual runtime](evidence/runtime-metadata.json).

The proof follows the original Csem successors through actual local pointer allocation/binding/free and all nine sequential assignments. A Plan certificate is checked against the exact exported statement tree. Every RHS reads the current matrix memory. An arbitrary aligned single store preserves initialized binary32 loads in all three matrices, including overlapping cells, and preserves the fresh local pointer slots. The output permissions remain writable throughout. The source uses transposed read indices for m_b2c. No mathematical inverse or transpose-product theorem under alias is assumed.

All 40 local modules were freshly cold-compiled. Deterministic GoalBinding instantiates the exact frozen goal types, and independent rocq check -silent checks both certificates, proofs and execution correspondence. Current source/specification/dependency hashes match the exact compiled snapshots. Print Assumptions retains inherited CompCert/Flocq/Stdlib assumptions verbatim. No new axiom, admitted theorem or CBMC premise was added. All measured construction and compilation commands remain in immutable telemetry.

CompCert 3.17 x86-64 Linux LP64 little-endian. Unrestricted execution correspondence preserves original blocks, offsets, permissions, actual write prefixes and Mem.loadbytes/memval. The source has no runtime calls, function pointers, volatile accesses, assembly or I/O. Full-firmware, GCC/native hardware equivalence, real-arithmetic accuracy and orthogonality preservation are outside these goals. No recheck question, attempt or result exists.

Actual actor gpt-6.1-sol/high is recorded without relabeling to reference medium. No secondary proof worker ran. Both attempts share one complete verification run counted once; no fabricated per-goal allocation. Requested 10ms tool RSS sampling may miss peaks and excludes model-service/desktop memory. Post-finish archival/index normalization is outside the closed verification boundary.
