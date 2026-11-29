# AllSuccessorsTerminate

For every raw machine argument list and memory, Acc holds over all original Csem successors, including invalid/stuck calls. No safety precondition, fuel or selected evaluation order.

CompCert 3.17 x86-64 Linux LP64 little-endian, original binary32/binary64 operations and concrete selected software sqrt. The execution model is unrestricted; the safety domain does not clip it. Byte observations refer to original blocks/offsets/permissions, initialization, write prefixes and Mem.loadbytes/memval. No numerical orthogonality-improvement/error-bound, native-libm equivalence or CBMC recheck theorem selected. Frozen independently before attempts; only status/active_attempt are publication metadata.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).
