# NoError

Every reachable original Csem state progresses or normally returns, for an initialized writable nonwrapping 36-byte matrix, initialized readable nonwrapping 12-byte angular rates and arbitrary binary32 dt. Loads imply alignment. No separation of rm/omega; exact and aligned partial overlaps allowed. Arbitrary NaN/Inf/signed-zero values; no finite-only/orthogonality premise.

CompCert 3.17 x86-64 Linux LP64 little-endian. Original initializer, float arithmetic, float_rmat_comp and final call order retained. The memcpy call is explicitly bound to the concrete fixed-36-byte C helper; its exact copy on the aligned disjoint scratch/caller objects must be proved. No native-libc implementation/full-firmware/hardware or numerical integration accuracy theorem selected. Byte semantics are original blocks/offsets/permissions, Mem.loadbytes/memval and actual write prefixes. Model domain unrestricted. Frozen before attempts; publication changes only status and active_attempt.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).
