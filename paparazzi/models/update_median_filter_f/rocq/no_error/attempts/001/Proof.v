From FivePaparazziUpdateMedianFilterFNoError Require Import Spec.
From FivePaparazziUpdateMedianFilterFSupport Require Import Bounds.

Theorem median_no_error : Spec.Goal.
Proof.
 intros ENV args m PRE trace state REACH ERROR.
 unfold Spec.typed_arguments in PRE.
 destruct PRE as (b & ofs & sample & index & size & ARGS & NOWRAP & OWN & INDEX & SIZE & NSZ & IX & FLOATS).
 (* Actual unresolved goal: lift this ownership/value invariant through every
    original Csem successor, including expression evaluation order and both
    nested loops. Bounds/rank facts alone are not that lifting theorem. *)
Abort.

(* Failure below deliberately records that no requested theorem was produced. *)
Check median_no_error.
