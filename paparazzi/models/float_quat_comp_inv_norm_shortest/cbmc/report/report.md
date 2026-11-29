# CBMC: passed

All 472 original properties pass under traditional BMC of unchanged C and concrete software sqrt. Inputs captured before invocation. Twelve arbitrary binary32 cells in three quaternions; all pointer positions selected independently, including exact aliases and disjoint objects. Both canaries and 48 outside-output byte checks pass. Original wrap/normalization/sqrt branches retained, no finite-only or unit-norm premise. Unwind 1 includes unwinding assertions. Finite layouts do not replace the Rocq memory-domain proof.

[Harness](../harness.c), [scope](../request.json), [ledger](../properties.json), [results](../results.json), [costs](costs.json). No recheck requested.
