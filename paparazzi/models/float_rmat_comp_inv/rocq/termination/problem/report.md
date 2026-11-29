# AllSuccessorsTerminate

For every raw machine argument list and CompCert memory, Acc holds over every original Csem successor, including invalid/stuck calls. No safety precondition, fuel or chosen evaluation order.

CompCert 3.17 x86-64 Linux LP64 little-endian, original float operations and sequential stores. The execution domain remains unrestricted. Byte observations use original blocks/offsets/permissions, initialization, write prefixes and Mem.loadbytes/memval. No mathematical matrix-product correctness under alias, orthogonality relation or CBMC recheck selected. Frozen independently before attempts. Only status and active_attempt may change on publication.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).
