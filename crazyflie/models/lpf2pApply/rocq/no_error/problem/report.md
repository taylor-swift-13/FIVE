# Original lpf2pApply safety and normal returns

The canonical question quantifies all reachable original Csem states under LPPrecondition, existence of an actual normal return, and every return's exact binary32 value, two state-field values and full byte frame. Preconditions are initialized writable 28-byte memory with finite coefficients in the stated stable symbolic box, both current delays bounded262144 and sample bounded4096. All runtime branches remain in the immutable model; finite arithmetic and inactive fallback must be proved, never assumed as future facts. The three canonical goals are now proved with exact goal certificates and an independent kernel receipt. Three-step multi-cycle stability is a separate relation.

Target/identity: namespace FiveCrazyflieLPF2P, CompCert3.17 x86-64/Linux/little/binary32 RNE, same concrete musl classification. The selected runtime is gpt-6.1-sol Ultra. Source and manifest identities are in align/handoff.json. Numerical coefficients are exact real interpretations of stored binary32, excluding coefficient-design error.

Current [attempt report](../attempts/001/report.md) links actual evidence and costs. Actual status.json was read back as proved and passed to validate_current.

Exact shared [model configuration](../../../README.md#model-configuration) links the coefficient/input domain, stored-coefficient reference, musl binding and runtime receipt.
