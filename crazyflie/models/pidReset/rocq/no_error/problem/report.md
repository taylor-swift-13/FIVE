# pidReset: 4 safety/normal-return goals

Status: proved4. An aligned, non-wrapping, currently Writable96-byte object suffices. Old bytes are unrestricted; actual is any binary32 value including NaN bit patterns. The original Csem entry follows every legal evaluation order, returns Vundef, performs exactly four source stores4/8/12/16, preserves actual bits in prevMeasured, all other bytes/typed loads, caller permissions and old valid blocks. Nonvacuity allocates a real96-byte object from any starting memory.

Canonical [Spec](Spec.v), [actual status](status.json), completed [attempt](../attempts/001/report.md), and [model configuration](../../../README.md#model-configuration).
