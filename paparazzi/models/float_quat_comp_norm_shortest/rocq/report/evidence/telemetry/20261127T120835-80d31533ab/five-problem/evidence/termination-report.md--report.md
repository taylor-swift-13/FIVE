# AllSuccessorsTerminate

For every machine argument list and every CompCert memory, Acc holds over the complete original Csem successor relation. Invalid or stuck calls are included in this termination statement; normal return requires separate safety conditions. No fuel bound or selected evaluation order.

The model is FiveQuatComp.Execution.entry with unchanged prepared C from [prepare handoff](../../../prepare/handoff.json), fixed source/binding hashes and [alignment handoff](../../../align/handoff.json). CompCert 3.17 x86-64 Linux LP64, little-endian, IEEE binary32 round-to-nearest ties-to-even. Source metadata and all branches remain in the unrestricted execution model.

[Specification](Spec.v) · [Status](status.json) · [Shared authoring costs](../../report/costs.json). Memory observations use original CompCert memval/Mem.loadbytes, permissions and actual sequential writes, not a numeric replacement. No libm/sqrt accuracy, unit-norm correctness, functional quaternion-composition relation or CBMC recheck is requested. Dependencies: actual six-function prepared closure; only concrete software sqrt binding; no user external callback.

This question/report are frozen independently of its proof. Initial status is pending; later proof publication changes only status/active_attempt.
