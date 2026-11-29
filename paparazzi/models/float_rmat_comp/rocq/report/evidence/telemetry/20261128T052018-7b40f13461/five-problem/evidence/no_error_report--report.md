# NoError

Every original Csem reachable state progresses or is a normal return, for initialized nonwrapping 36-byte output (writable) and two initialized nonwrapping 36-byte inputs (readable). All nine loads are binary32 values, implying alignment. Exact aliases and aligned partial overlaps are allowed without separation. Arbitrary values include NaN/Inf and signed zeros.

CompCert 3.17 x86-64 Linux LP64 little-endian, original float operations and sequential stores. The execution domain remains unrestricted. Byte observations use original blocks/offsets/permissions, initialization, write prefixes and Mem.loadbytes/memval. No mathematical matrix-product correctness under alias, orthogonality relation or CBMC recheck selected. Frozen independently before attempts. Only status and active_attempt may change on publication.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).
