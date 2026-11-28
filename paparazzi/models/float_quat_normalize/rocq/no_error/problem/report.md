# NoError

Frozen question v1. For every CompCert memory and pointer to an initialized writable 16-byte FloatQuat with representable field addresses, every state reachable by original Csem steps can continue or is a normal return. Components are arbitrary binary32 values; no finite/nonzero/unit-length restriction. The precondition describes caller memory independently of the conclusion.

Model: FiveQuatNormalize, original CompCert 3.17 Csem/Cexec, x86-64 Linux little-endian binary32 RNE. The explicitly bound software sqrt is part of the actual C program; original libm equivalence and sqrt accuracy are not claimed.

Source/model hashes and bindings: ../../../align/handoff.json (case root paths). Authoring costs are in ../../report/costs.json. Proof attempts do not belong to authoring.
