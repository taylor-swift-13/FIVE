# CBMC: passed

All 562 original properties pass under traditional BMC of unchanged prepared C; inputs snapshotted before invocation. Three matrices initialized with 27 arbitrary binary32 cells, all three argument positions selected independently. Exact aliases and disjoint layouts included. Both canaries and all 108 outside-output byte assertions pass. No finite-only, orthogonality or mathematical product premise. Original sequential writes are retained. Unwind 1 includes unwinding assertions. Finite harness layouts do not establish every aligned partial overlap; the separate Rocq safety precondition will cover arbitrary overlaps.

[Harness](../harness.c), [scope](../request.json), [ledger](../properties.json), [results](../results.json), [costs](costs.json). No Rocq recheck requested.
