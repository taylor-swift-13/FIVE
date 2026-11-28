# float_quat_normalize verification

NoError and AllSuccessorsTerminate are proved over original CompCert Csem. NoError assumes an initialized writable quaternion object; termination covers all argument lists and memories. All binary32 inputs are retained. The input domain is formally inhabited.

[NoError attempt](../no_error/attempts/001/report.md) · [Termination attempt](../termination/attempts/001/report.md) · [Execution contract](../execution-contract.json) · [Source/assumptions audit](evidence/source-and-assumptions-audit.json) · [Recorded costs](costs.json)

Fresh full compilation, exact goal bindings and independent kernel checking passed. All eight execution-correspondence obligations are proved over the unrestricted model domain. Source hashes and actual compiled dependency snapshots are bound. [Actual runtime](evidence/runtime-metadata.json) currently records high (the full stage history is retained), differing from the reference default medium.

Original libm/sqrtf equivalence and numerical unit-quaternion accuracy were not requested or proved. CBMC independently passed its 77 original checks. Recheck problems, attempts and spec-recheck.json were not generated. Per-property associations in align/spec-map.json are not Rocq reproofs.

Development failures and final checks are retained. A nested-recorder index finding was resolved before run finish using independently preserved original raw command records; the overlapping wrapper is excluded from aggregate tool costs. The verification telemetry retains the finding and original records.
