# Relation relocation checks

The frozen question and attempt were moved from the variance_f model to this relation. Spec.v and Proof.v retain their original hashes. Fresh compilation of all 43 local modules, all three exact goal bindings, independent kernel checking and the execution gate passed. The model retains the shared execution lemmas and its safety/termination questions.

The initial gate call correctly rejected a still-open proof-run receipt; after the proof run closed, the gate passed. Both calls are retained. [Costs](costs.json) record actual tool CPU/RSS and wall time; model-token usage is null because no reliable current actor session boundary was available. Accounting is incomplete and separate from successful proof checks. Original proof authoring costs are unchanged and must not be added to a historical inclusive total again.

[Question](../problem/Spec.v), [proof](../attempts/001/Proof.v), [current exact-goal receipt](../attempts/001/evidence/goal-validation.json), [relocation map](../relocation.json).
