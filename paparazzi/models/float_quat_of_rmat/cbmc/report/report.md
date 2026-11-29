# CBMC: passed

All 716 original properties pass under traditional BMC of unchanged prepared C with explicit pre-command input snapshots. All binary32 values and all four source branches are retained. The harness uses initialized 144-byte shared union storage, nine output quaternion positions and four matrix positions, covering selected exact/partial overlaps and disjoint layouts. Both canaries and all outside-output byte assertions pass.

No finite-only, orthogonal-matrix or numerical unit-norm premise. These finite harness layouts do not establish a universal alias theorem. Unwind 1 includes unwinding assertions. No Rocq recheck was requested.

[Harness](../harness.c), [request](../request.json), [complete original ledger](../properties.json), [results and actual command](../results.json), [costs](costs.json).
