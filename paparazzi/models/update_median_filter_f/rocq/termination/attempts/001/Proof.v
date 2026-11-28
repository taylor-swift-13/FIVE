From FivePaparazziUpdateMedianFilterFTermination Require Import Spec.
From FivePaparazziUpdateMedianFilterFSupport Require Import Bounds.

Theorem median_termination : Spec.Goal.
Proof.
 intros ENV args m PRE.
 constructor; intros next STEP.
 (* Actual remaining goal is Acc for an arbitrary original Csem successor.
    The arithmetic rank lemmas need a preserved state classification/rank
    across expression evaluation, calls, continuations and nested loops. *)
 Show.
Abort.
Check median_termination.
