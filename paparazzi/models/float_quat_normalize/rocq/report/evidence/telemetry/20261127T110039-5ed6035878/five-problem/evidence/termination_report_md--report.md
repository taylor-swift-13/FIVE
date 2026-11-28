# AllSuccessorsTerminate

Frozen question v1. For every machine argument list and initial CompCert memory, the complete Csem successor relation is accessible from entry. This stronger termination question includes invalid/stuck initial calls; termination by itself is not safety or successful-return existence. No fixed unwinding/fuel bound is used.

Model: FiveQuatNormalize, original CompCert 3.17 Csem/Cexec, x86-64 Linux little-endian binary32 RNE. The explicitly bound software sqrt is part of the actual C program; original libm equivalence and sqrt accuracy are not claimed.

Source/model hashes and bindings: ../../../align/handoff.json (case root paths). Authoring costs are in ../../report/costs.json. Proof attempts do not belong to authoring.
