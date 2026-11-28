From GetTransportDelayTermination Require Import Spec.
From FivePaparazziGetTransportDelaySupport Require Import Total.

Theorem generated_termination_goal : Spec.Goal.
Proof. exact Total.termination. Qed.

Print Assumptions generated_termination_goal.
