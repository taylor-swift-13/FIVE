# float_quat_of_rmat verification

NoError and AllSuccessorsTerminate are proved. Safety uses initialized writable output quaternion and readable input matrix with arbitrary floating values and arbitrary aligned overlap; no orthogonality or finite-only premise. The same-pointer domain is formally inhabited. Termination covers all raw machine arguments and memories.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [costs](costs.json).

Fresh 65-module cold compilation, exact goal bindings and independent kernel checks passed. Eight unrestricted-domain execution-correspondence obligations are proved. Traditional CBMC separately passed all 716 original properties with pre-command input snapshots. No CBMC premise or Rocq per-ID recheck is used.

Actual runtime gpt-6.1-sol/high is recorded. Reference default medium differs; current metadata/receipt checking uses the observed configuration.
