# LP exact-real roundoff problem

Status: proved. All three immutable canonical goals in [Spec.v](Spec.v)—ExecutionExists, EveryExecution, Nonvacuity—are exactly bound and independently kernel-checked. [Attempt001](../attempts/001/report.md) contains the certificate and costs; the unique [model configuration](../../../models/lpf2pApply/README.md#model-configuration) gives the stored coefficient box, target, source provenance and runtime.

For every admissible bounded binary32 stream and every n, actual LP calls exist; every actual Driver has the exact pure snapshot/output bits, preserved byte frame/old valid blocks, finite delays≤262144, state error bounded by the phase envelope and17/8, and output error bounded by the phase envelope and35/32. The independent real recurrence uses the exact real values of the same stored coefficients and input bits. Local source errors1/16 and1/32 are proved from binary32 RNE, not assumptions. Three-step contraction7/8 and the initialB invariant establish future finite states before local errors are used across cycles.

Nonvacuity quantifies every starting memory, allocates28 bytes and executes all seven initializing stores. It supplies nonzero second-order DC1 coefficients and an arbitrary bounded input family. No future return, finite-state or error conclusion occurs in Admissible. Remaining goals: none.
