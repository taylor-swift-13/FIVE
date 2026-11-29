# float_rmat_comp_inv verification

NoError and AllSuccessorsTerminate are proved. Safety uses initialized nonwrapping 36-byte matrices: output writable, both inputs readable, with arbitrary binary32 cells and arbitrary aligned overlaps. The domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh 40-module cold compilation, exact typed goal bindings and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. Traditional CBMC separately passed all 562 original safety/byte-frame checks under its recorded three-matrix layouts. No CBMC outcome is used as a Rocq premise; no independent per-ID recheck selected.

Actual actor gpt-6.1-sol/high is retained. Reference medium differs; current receipt validation uses the observed configuration.
