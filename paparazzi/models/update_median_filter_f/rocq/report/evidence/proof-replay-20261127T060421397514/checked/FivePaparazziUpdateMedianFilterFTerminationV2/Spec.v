From FiveShared.compcert_libc Require Import Library.
From FivePaparazziUpdateMedianFilterF.proof Require Import Obligations.
From FivePaparazziUpdateMedianFilterFNoErrorV2 Require Import Spec.

(** Acc over EVERY original Csem successor and trace; both loops and call. *)
Definition Goal : Prop := forall _ : Library.environment,
  FivePaparazziUpdateMedianFilterF.proof.Obligations.termination_goal
    FivePaparazziUpdateMedianFilterFNoErrorV2.Spec.typed_arguments.
