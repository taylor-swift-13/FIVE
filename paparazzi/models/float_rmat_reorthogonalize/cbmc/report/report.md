# CBMC: passed

All 331 original properties pass under traditional BMC of unchanged prepared C, with complete input snapshots before invocation. Arbitrary binary32 cells, both selected matrix positions and every original threshold/sqrt branch remain. Both canaries and outside-matrix byte assertions pass. No orthogonality, finite-only or numerical improvement premise. Unwind 1 includes unwinding assertions.

[Harness](../harness.c), [scope](../request.json), [original ledger](../properties.json), [results](../results.json), [costs](costs.json). No Rocq recheck requested.
