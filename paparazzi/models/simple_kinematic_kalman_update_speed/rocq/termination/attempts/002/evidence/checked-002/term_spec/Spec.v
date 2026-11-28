From FiveKalmanSpeed.proof Require Import Obligations.
From FiveKalmanNoError Require Import Spec.

(** Acc over the complete original Csem successor relation, including all
    traces and evaluation orders. No fuel, finite unwind, or selected path. *)
Definition Goal : Prop :=
  FiveKalmanSpeed.proof.Obligations.termination_goal FiveKalmanNoError.Spec.typed_arguments.
