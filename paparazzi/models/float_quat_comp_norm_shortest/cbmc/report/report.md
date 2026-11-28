# CBMC: passed

All 318 emitted original properties are SUCCESS under traditional CBMC symbolic execution/BMC of the unchanged prepared closure. Four initialized quaternion slots carry arbitrary binary32 values; independently nondeterministic source and output indices cover separated objects, exact alias with either/both inputs and identical inputs. Prefix/suffix canaries are preserved. No finite-only restriction, contract replacement, NaN/overflow-as-error check, or Rocq recheck is used.

[Harness](../harness.c) · [Frozen scope](../request.json) · [Original property ledger](../properties.json) · [Results/command](../results.json) · [Recorded costs](costs.json). The original raw JSON and all checks/bounds remain in telemetry. The harness for-loop is fully unwound with bound 5 and unwinding assertions.
