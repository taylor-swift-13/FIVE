# float_quat_derivative_lagrange verification

NoError and AllSuccessorsTerminate are proved over original Csem. Safety uses initialized writable input/output quaternion objects and readable rates, with no separation or finite-value restriction. Termination covers all raw arguments/memory. The safety domain has an explicit same-pointer witness.

[NoError](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [execution contract](../execution-contract.json), [source/assumptions audit](evidence/source-and-assumptions-audit.json), [frozen-input CBMC confirmation](evidence/cbmc-input-confirmation.json), [costs](costs.json).

Fresh 61-module cold compilation, exact goal bindings and independent kernel checking passed. Eight unrestricted-domain execution-correspondence obligations are proved. Traditional CBMC separately passed all 400 emitted properties, and its input-snapshotted confirmation also passed 400/400. Neither result is a Rocq premise.

No recheck questions/results were generated. Actual runtime gpt-6.1-sol/high is preserved; the reference medium default differs.
