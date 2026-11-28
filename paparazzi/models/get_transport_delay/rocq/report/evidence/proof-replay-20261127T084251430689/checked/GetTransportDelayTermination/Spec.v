From FivePaparazziGetTransportDelay.proof Require Import Obligations.
From FivePaparazziGetTransportDelaySupport Require Import Inputs.

(** Explicit safe subdomain. This statement does not cover the exceptional initialized input. *)
Definition Goal : Prop :=
  FivePaparazziGetTransportDelay.proof.Obligations.termination_goal Inputs.safe_precondition.

(** Wider initialized domain, retained as context; no proof is claimed for this proposition. *)
Definition OriginalGoal : Prop :=
  FivePaparazziGetTransportDelay.proof.Obligations.termination_goal Inputs.initialized_precondition.
