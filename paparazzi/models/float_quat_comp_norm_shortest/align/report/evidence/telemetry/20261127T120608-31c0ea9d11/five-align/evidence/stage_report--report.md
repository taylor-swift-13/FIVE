# CompCert model: generated and provenance audited

The original prepared six-function closure was exported by CompCert 3.17 clightgen -csyntax into FiveQuatComp.Source; Execution wraps original Cexec and retains unrestricted machine arguments/memory and all successors. Fresh source audit passed. Generated parameterized Precondition, Obligations and Proofs remain scaffolding; program properties and full execution correspondence are pending the proof stage.

[Model](../model/Source.v) · [Execution](../model/Execution.v) · [Manifest](../model/compcert-manifest.json) · [Interface inventory](interface-inventory.json) · [Property associations](../spec-map.json) · [Recorded costs](costs.json).

All 318 original CBMC IDs and source locations are retained. Per-ID Rocq goals remain explicit mapping gaps because the user excluded recheck question generation. This is not a reproof. Reachable user externals, callbacks, volatile I/O and assembly: none after the explicit concrete software sqrt binding. Original libm/IEEE accuracy correspondence is not claimed.

Generation/audit implementation issues found 0, resolved 0, open 0. Semantic proof obligations are separate and pending; no arithmetic/type/AST normalization or input clipping was used.
