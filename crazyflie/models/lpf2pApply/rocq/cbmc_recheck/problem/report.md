# LP CBMC recheck problem

Status: proved98/98 actual unique property IDs. [Spec.v](Spec.v) gives a separate immutable property_goal for each actual ID; [attempt001](../attempts/001/report.md) links exact bindings and the independent kernel. Scope is the [model configuration](../../../README.md#model-configuration), with LPDomain current delaysS and explicit initialB for the stronger terminal bounds. Every actual LP FP operation prefix is finite-guarded; the source fallback is unselected. This is stronger than merely finite returned values. Remaining goals: none.
