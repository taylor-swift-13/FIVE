# AllSuccessorsTerminate

For every raw machine argument list and CompCert memory, Acc over all original Csem successors, including invalid/stuck calls. No safety premise, fuel or chosen evaluation order.

CompCert 3.17 x86-64 Linux LP64 little-endian. Original structs, local initialization, source call/write order and concrete software sqrt retained. Byte observations are original blocks/offsets/permissions, Mem.loadbytes/memval and actual write prefixes. Model domain unrestricted. No numerical geometric decomposition, native libm or hardware-equivalence theorem selected. Frozen before attempts; publication changes only status and active_attempt.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).
