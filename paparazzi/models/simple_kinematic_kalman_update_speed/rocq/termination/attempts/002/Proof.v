From Stdlib Require Import List.
From compcert Require Import AST Values Memory Events Globalenvs Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveKalmanTermination Require Import Spec.

(** These local facts use the full original Csem successor relation.
    A missing external callback prevents safety, but does not itself defeat
    accessibility: even a stuck call can be accessible. *)
Theorem normal_return_is_accessible ge v m :
  terminates ge (Returnstate v Kstop m).
Proof.
  unfold terminates. constructor.
  intros next [t [E|S]]; [inversion E|inversion S].
Qed.

Theorem atomic_external_kstop_is_accessible ge ef tys ret cc args m :
  terminates ge (Callstate (External ef tys ret cc) args Kstop m).
Proof.
  unfold terminates. constructor.
  intros next [t [E|S]]; [inversion E|].
  inversion S; subst. apply normal_return_is_accessible.
Qed.

(** The requested entry has nested fixed-bound loops and nonempty call
    continuations. The preceding local lemma does not prove its Goal.
    No external totality assumption is added and no finite execution is
    substituted for this all-successor property. *)
Goal FiveKalmanTermination.Spec.Goal.
Proof.
  unfold FiveKalmanTermination.Spec.Goal.
  unfold FiveKalmanSpeed.proof.Obligations.termination_goal.
  intros args m PRE.
Abort.

Print Assumptions normal_return_is_accessible.
Print Assumptions atomic_external_kstop_is_accessible.
