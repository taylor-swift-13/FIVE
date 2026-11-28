From PidTiltAttitude.proof Require Import Obligations.
From StabNoErrorProblem Require Import Precondition.

Definition Goal : Prop :=
 PidTiltAttitude.proof.Obligations.termination_goal Precondition.precondition.
