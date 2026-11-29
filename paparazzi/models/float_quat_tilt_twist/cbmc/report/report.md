# CBMC: passed

All 640 original properties pass for unchanged prepared C, full local initialization/call chain and existing software sqrt. Inputs captured before invocation. Three quaternion positions independently select tilt/twist/quat, including all exact aliases. Arbitrary binary32 cells, no geometric/finite-only premise. Both canaries and 48 outside-union-of-two-output byte checks pass. Unwind 1 includes unwinding assertions. Finite layouts do not replace the separate Rocq memory-domain proof.

[Harness](../harness.c), [scope](../request.json), [ledger](../properties.json), [results](../results.json), [costs](costs.json). No recheck requested.
