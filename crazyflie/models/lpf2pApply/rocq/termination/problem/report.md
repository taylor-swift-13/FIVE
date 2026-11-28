# Unconditional LP all-successor termination

The canonical goal is Acc of the original Csem successor relation for every machine argument list and arbitrary memory, including bad accesses and all nonfinite fallback behavior. No fuel, finite path table, call-existence assumption or numerical-domain precondition is used. The selected entry is the automatic FiveCrazyflieLPF2P lpf2pApply model; pointer plus sample are its two typed parameters. Generated termination obligations will be bound for every supplied precondition. The canonical goal and generated binding are now proved with the exact certificate and independent kernel receipt.

Current [attempt report](../attempts/001/report.md) links actual evidence and costs. Actual status.json was read back as proved and passed to validate_current.

Exact shared [model configuration](../../../README.md#model-configuration) links the coefficient/input domain, stored-coefficient reference, musl binding and runtime receipt.
