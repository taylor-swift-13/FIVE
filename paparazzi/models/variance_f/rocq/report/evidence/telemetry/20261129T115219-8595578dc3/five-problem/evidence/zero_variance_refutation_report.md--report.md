# ZeroVarianceRefutation

Frozen original Csem question for one initialized Readable positive-zero binary32 array with exactly 65536 elements, pointer range nonwrapping. The array may be read-only. The two covariance arguments intentionally alias the same array. No callee-local object is assumed initialized. Safety covers every reachable state; termination covers every successor under this same explicit domain. Refutation requires existence of a normal-return trace and every normal return to equal the actual NaN expression; it is not a vacuous conditional result.

The denominator uses original uint32 multiplication before float conversion. n=65536 is fixed; larger families and arbitrary-array numerical accuracy are outside this question. No CBMC outcome or native replay is a premise. No recheck selected.

[Spec](Spec.v), [status](status.json), [authoring costs](../../report/costs.json), [original source](../../../prepare/handoff.json), [model](../../../align/handoff.json).
