# float_rmat_reorthogonalize verification

NoError and AllSuccessorsTerminate are proved. Safety uses an initialized writable nonwrapping 36-byte matrix with arbitrary binary32 cells; no orthogonality or finite-only premise. The domain is formally inhabited. Termination covers all raw argument lists/memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh 66-module cold compilation, exact goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence claims are proved. Traditional CBMC separately passed all 331 original safety/byte-frame checks with pre-command input snapshots. No CBMC premise or independent per-ID Rocq recheck is used.

Actual gpt-6.1-sol/high configuration is retained. Reference medium differs; current metadata/receipt acceptance uses the observed configuration.
