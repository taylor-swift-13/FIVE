From GetTransportDelayNoError Require Import Spec.
From FivePaparazziGetTransportDelaySupport Require Import Total.

Theorem generated_no_error_goal : Spec.Goal.
Proof. exact Total.no_error. Qed.

Print Assumptions generated_no_error_goal.
