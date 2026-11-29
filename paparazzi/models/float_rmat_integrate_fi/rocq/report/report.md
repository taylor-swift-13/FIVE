# float_rmat_integrate_fi verification

NoError and AllSuccessorsTerminate are proved. Safety uses initialized matrix/rates and arbitrary dt, including aligned overlaps and arbitrary binary32 values. The input domain is formally inhabited. Termination covers every raw argument list and memory.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [copy binding kernel](evidence/copy-binding-kernel-evidence.json), [costs](costs.json).

Fresh 49-module cold compilation, exact typed goal binding and independent kernel checks passed. Eight unrestricted execution-correspondence obligations are proved. The explicit fixed-size copy helper is proved against actual 36-byte memory-copy semantics. Traditional CBMC separately passed 484 original safety/byte-frame checks under its recorded shared-storage layouts. No CBMC result is a Rocq premise or independent per-ID recheck.

Actual actor gpt-6.1-sol/high is retained; reference medium differs. Current receipt validation uses the observed configuration.
