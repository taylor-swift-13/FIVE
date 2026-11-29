# variance_f verification

All three selected frozen propositions are proved: NoError, all-successor termination under the shared domain, and nonvacuous actual-NaN/zero-variance refutation.

The domain is a nonwrapping Readable initialized positive-zero binary32 array of exactly 65536 elements. Read-only input and identical covariance pointers are allowed. Fresh locals begin uninitialized. Loop induction covers all 65536 iterations and every original successor. The actual return is NaN because original uint32 n*n wraps to zero before float division. This is a numerical counterexample to zero variance.

[Safety](../no_error/attempts/001/report.md), [termination](../termination/attempts/001/report.md), [refutation](../../../../relations/variance_zero/attempts/001/report.md), [contract](../execution-contract.json), [assumptions](evidence/source-and-assumptions-audit.json), [cost records](costs.json).

Fresh 43-module cold compilation, three exact goal bindings and independent kernel checking passed. The input domain is formally inhabited. The source and wrapper shapes are exact; old input bytes/permissions are preserved. Eight unrestricted execution-correspondence obligations are proved using a local Sfor/Epostincr closure extension. Original C and generated model are unchanged.

CBMC remains inconclusive at unwind 16, with only the unwinding assertion failing; it is not counted as a passing complete check or a numerical refutation. Native GCC O0/O2 NaN observations remain separate. No recheck requested.

Actors and observed costs are reported honestly: primary gpt-6.1-sol/ultra, helpers medium. Historical boundaries and several metering receipts are incomplete; joint parallel tool RSS was not observed. Unknown values remain null. These accounting limits are separate from the passed formal checks.
