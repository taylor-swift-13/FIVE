# Filtered PID traditional BMC

The immutable original pidUpdate C implementation was checked with enableDFilter=true and isYawAngle=false. All 347 actual property IDs are unique and SUCCESS; the raw solver result contains cProverStatus=success and no warning or error. The LP implementation is now reachable, including its finite test and two state stores.

The initialized112-byte wrapper uses nondeterministic bounded scalar inputs/gains, a nonzero symbolic second-order coefficient box, and two initial delays bounded by131072. The exact binary32 thresholds, dt1/128, integral/output limits64/256, assertion observations and ten-field byte frame are frozen in filtered-cbmc-scope.json and inputs/filtered-harness.c. The new request/hash is inputs/filtered-reuse-request.json; prepare and align are reused, not rerun. No original model file or prior proof input is changed.

The direct CBMC argv uses traditional unwinding128 with all requested bounds/pointer/NaN/overflow checks. GNU time encloses the verifier; the independent owned-leaf watchdog is1800s and telemetry outer timeout2100s. Raw command, timing and RSS are in the cited five-cbmc run. Model requested/actual gpt-6.1-sol Ultra; the shared runtime receipt is in the LP prepare evidence. Token events overlap actor work on the LP recheck and filtered proof: aggregate by actor/event-ID union, never add cache/reasoning subsets twice.

All new property IDs still require their independent Rocq source-prefix, memory and harness recheck under this true-flag scope. The CBMC result is not that proof.
