# PID all-successor termination

`Termination` quantifies every machine argument list and every CompCert memory, without numeric or allocation preconditions. It is Acc of the full original Csem successor relation at the generated pidUpdate entry. All yaw/filter/NaN and concrete musl call branches are included. This says every execution is finite, including invalid inputs that become stuck; safety and normal-return existence are distinct goals. Attempt 001 proves exactly this proposition.

Model configuration: [common frozen target, source/binding hashes and Sol Ultra runtime](../../../README.md#model-configuration). This termination statement quantifies arbitrary arguments and memories; the numerical working domain applies to the separate safety and relation claims.
