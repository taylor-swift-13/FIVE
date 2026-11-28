# pidReset: 72 actual CBMC property goals

Status: proved72. All actual IDs are retained and individually exact-bound:24 source pointer-safety IDs,45 memcpy/harness memory checks and3 bit/frame assertions. The scope has arbitrary112 packet bytes, any uint32 actual word, five real allocations, original reset and three standard CompCert memcpy observations. Every copy precondition is proved at its actual position, every resulting output and byte loop/frame is proved. This scoped adapter does not claim extracted whole-main Csem execution.

Canonical [Spec](Spec.v), [actual status](status.json), completed [attempt](../attempts/001/report.md), and [model configuration](../../../README.md#model-configuration).
