# ZeroVarianceRefutation

Frozen original Csem question for one initialized Readable positive-zero binary32 array with exactly 65536 elements, pointer range nonwrapping. The array may be read-only. The two covariance arguments intentionally alias the same array. No callee-local object is assumed initialized. Safety covers every reachable state; termination covers every successor under this same explicit domain. Refutation requires existence of a normal-return trace and every normal return to equal the actual NaN expression; it is not a vacuous conditional result.

The denominator uses original uint32 multiplication before float conversion. n=65536 is fixed; larger families and arbitrary-array numerical accuracy are outside this question. No CBMC outcome or native replay is a premise. No recheck selected.

[Spec](Spec.v), [status](status.json), [authoring costs](../../../models/variance_f/rocq/report/costs.json), [original source](../../../models/variance_f/prepare/handoff.json), [model](../../../models/variance_f/align/handoff.json).

Relocated unchanged to `paparazzi/relations/variance_zero/` at the user's request. [Relocation history](../relocation.json) preserves pre-migration metadata and path mapping. Current receipts are refreshed by a full post-migration cold check; original proof source, statement and authorship are unchanged.
