From FivePaparazziGetTransportDelay.proof Require Import Obligations.
From FivePaparazziGetTransportDelaySupport Require Import Inputs.

(** Version 2: the original initialized API state domain, including d=20,w=0. *)
Definition Goal : Prop :=
  FivePaparazziGetTransportDelay.proof.Obligations.termination_goal Inputs.initialized_precondition.

(** Supplementary sufficient safe domain; no source repair or model restriction. *)
Definition SafeGoal : Prop :=
  FivePaparazziGetTransportDelay.proof.Obligations.termination_goal Inputs.safe_precondition.

Definition OriginalGoal : Prop := Goal.
