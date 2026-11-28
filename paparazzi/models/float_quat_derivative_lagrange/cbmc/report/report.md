# CBMC: passed

All 400 original properties succeed using traditional BMC of the unchanged prepared source, unrestricted float cells and the selected overlapping union layouts. Both canaries and all 48 outside-output byte comparisons pass. Unwind 1 includes unwinding assertions. No finite-only numerical assumption, functional norm theorem, or Rocq recheck is claimed.

[Harness](../harness.c), [scope](../request.json), [original ledger](../properties.json), [results](../results.json), [costs](costs.json).
