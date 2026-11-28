From PprzTrigRelationSupport Require Import Total.
From PidTiltAttitude.proof Require Import Obligations.
From StabWarmSupport Require Import EntryTotal.
From StabNoErrorProblem Require Import Precondition.
From StabTerminationProblem Require Import Spec.

Theorem generated_termination_goal : Spec.Goal.
Proof.
 intros args m PRE.
 apply (Total.total_termination _ (fun _ _=>True)).
 apply warm_entry_total;exact PRE.
Qed.
Print Assumptions generated_termination_goal.
