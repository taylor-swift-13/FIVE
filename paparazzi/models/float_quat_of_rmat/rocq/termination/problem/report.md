# AllSuccessorsTerminate

For every machine argument list and every CompCert memory, Acc holds over all original Csem successors of the raw entry. Includes invalid/stuck inputs; safety is a separate goal. No fuel or selected evaluation order.

CompCert 3.17 x86-64 Linux LP64 little-endian, original binary32/binary64 operations and concrete selected software sqrt. The execution model accepts unrestricted machine arguments/memory; the safety precondition does not clip it. Actual block/offset/permissions, initialization, write prefixes and Mem.loadbytes/memval are preserved by the intended execution-correspondence claim.

No numeric round-trip, unit-norm, libm-equivalence or CBMC recheck theorem is selected. Frozen independently before attempts. Status/active_attempt are publication metadata only.

[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [shared authoring costs](../../report/costs.json).
