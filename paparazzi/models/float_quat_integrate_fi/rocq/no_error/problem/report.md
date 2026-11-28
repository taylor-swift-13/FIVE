# NoError

Every original Csem reachable state progresses or is a normal return under an initialized writable nonwrapping 16-byte quaternion, initialized readable nonwrapping 12-byte rates, and an arbitrary binary32 dt. All field values including NaN/Inf and signed zero are allowed. Exact/partial alias is permitted; no separation or zero-step identity assumption.

[Specification](Spec.v), [status](status.json), [prepare handoff](../../../prepare/handoff.json), [align handoff](../../../align/handoff.json), [shared authoring costs](../../report/costs.json). Source/target/model hashes are frozen. CompCert 3.17 x86-64 Linux LP64 little-endian, fixed IEEE binary32/binary64 operations. Model domain is unrestricted; proof preconditions do not clip Execution.

Memory uses original block/offset, permissions, initialization and Mem.loadbytes/memval. No continuous-time integration accuracy, unit norm, zero-dt identity or CBMC recheck is requested as a Rocq goal. Concrete CBMC witnesses remain implementation evidence. This question/report are frozen independently; publication changes only status/active_attempt.
