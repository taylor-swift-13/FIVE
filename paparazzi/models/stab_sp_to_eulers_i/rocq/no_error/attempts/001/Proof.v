From PidTiltAttitude.proof Require Import Obligations.
From FiveShared.verification Require Import Obligations.
From PprzTrigRelationSupport Require Import Total.
From StabWarmSupport Require Import EntryTotal.
From StabNoErrorProblem Require Import Spec Precondition.

Theorem generated_no_error_goal : Spec.Goal.
Proof.
 unfold Spec.Goal,PidTiltAttitude.proof.Obligations.no_error_goal.
 intros args m PRE;eapply Total.total_no_error.
 exact(EntryTotal.warm_entry_total args m PRE).
Qed.
Print Assumptions generated_no_error_goal.
