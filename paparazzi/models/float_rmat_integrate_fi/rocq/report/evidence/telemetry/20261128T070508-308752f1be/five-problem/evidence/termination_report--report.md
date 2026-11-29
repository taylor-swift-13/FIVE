# AllSuccessorsTerminate

For every raw machine argument list and CompCert memory, Acc holds over all original Csem successors, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.

CompCert 3.17 x86-64 Linux LP64 little-endian. Original initializer, float arithmetic, float_rmat_comp and final call order retained. The memcpy call is explicitly bound to the concrete fixed-36-byte C helper; its exact copy on the aligned disjoint scratch/caller objects must be proved. No native-libc implementation/full-firmware/hardware or numerical integration accuracy theorem selected. Byte semantics are original blocks/offsets/permissions, Mem.loadbytes/memval and actual write prefixes. Model domain unrestricted. Frozen before attempts; publication changes only status and active_attempt.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).
