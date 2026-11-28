From FiveShared.compcert_libc Require Import Library.
From FivePaparazziUpdateMedianFilterF.proof Require Import Obligations.
From FivePaparazziUpdateMedianFilterFNoError Require Import Spec.

(* Accessibility over EVERY original Csem successor and trace, no fuel. *)
Definition Goal : Prop := forall _ : Library.environment,
  FivePaparazziUpdateMedianFilterF.proof.Obligations.termination_goal FivePaparazziUpdateMedianFilterFNoError.Spec.typed_arguments.
