# CBMC: passed

All 238 final emitted properties are SUCCESS under traditional BMC of unchanged prepared C, arbitrary binary32 values/dt, and selected overlapping same-storage quaternion/rates layouts. All bytes outside the selected 16-byte output and both external canaries are unchanged.

Concrete boundary facts pass: finite dt=0 with zero rates can change -0 to +0; dt=0 with infinite angular rate can produce NaN; zero rates with infinite dt can produce NaN. These bit/classification witnesses do not establish universal identities or Rocq rechecks. No finite-only assumption restricts the main check.

The first harness used unsupported __builtin_memcpy; its real no-body failures and source are retained under evidence. The final harness uses standard string.h memcpy recognized by CBMC. Prepared implementation bytes did not change.

[Harness](../harness.c), [scope](../request.json), [original final ledger](../properties.json), [results/command/history](../results.json), [recorded costs](costs.json). Function and driver loops are absent; unwind 1 has unwinding assertions.
