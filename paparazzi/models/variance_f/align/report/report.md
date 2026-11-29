# Source-exact model: audited

Reused original exported Csyntax/Cexec model after fresh source-provenance audit and transitive input-hash validation. Both original functions, original uint32 multiplication, Sfor loop, postincrement and every evaluation-order choice remain unchanged. No runtime numerical external binding. Original execution domain is unrestricted; the future proof domain does not clip it.

CBMC remains inconclusive at unwind 16. Native NaN observations are separate empirical evidence. The selected formal questions concern n=65536 positive-zero samples; historical preparation discussion of a larger family is not a proved or frozen goal. No recheck selected.

[Source](../model/Source.v), [Execution](../model/Execution.v), [manifest](../model/compcert-manifest.json), [scope](../request.json), [property associations](../spec-map.json), [costs](costs.json). Proofs pending.
