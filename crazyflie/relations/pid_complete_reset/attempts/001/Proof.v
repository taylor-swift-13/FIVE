From Stdlib Require Import List String ZArith FunctionalExtensionality.
From compcert Require Import Coqlib Integers Floats AST Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDCompleteReset Require Import Spec.
Require FivePIDFilteredSupport.Cycles.
Require FivePIDCompleteResetSupport.Initializer.
Import ListNotations.
Theorem specification_erasure:SpecificationErasure.
Proof.
 intros s t actual sample cutoff T C H;apply functional_extensionality;intro j.
 unfold initialized;do 23(destruct j as[|j];[try reflexivity;apply H;cbn;intuition congruence|]);apply H;cbn;intuition congruence.
Qed.
Theorem same_snapshot_continuation:SameSnapshotContinuation.
Proof.
 intros s r y ba pa bb pb ma mb ADM MA MB n;split.
 - destruct(CY.driver_exists s r y ba pa ma ADM MA n)as[fa[RA SA]].
   destruct(CY.driver_exists s r y bb pb mb ADM MB n)as[fb[RB SB]].
   exists fa,fb,(CY.actual_values s r y n);auto.
 - intros fa fb va vb RA RB.
   destruct(CY.driver_summary ba pa r y n ma fa va RA s ADM MA)as[SA[VA[FA VLA]]].
   destruct(CY.driver_summary bb pb r y n mb fb vb RB s ADM MB)as[SB[VB[FB VLB]]].
   rewrite VA,VB;exact(conj eq_refl(conj eq_refl(conj SA(conj SB(conj FA FB))))).
Qed.
Theorem external_call_totality:ExternalCallTotality.
Proof.
 intros T C sample cutoff name x ge k m Q MI AL END.
 apply Total.total_next.
 - exists E0,(Returnstate(Vsingle(if String.eqb name "tanf"%string then T x else C x))k m).
   right;apply Csem.step_external_function;apply(MI name x AL);repeat split;reflexivity.
 - intros tr next[EX|ST];[inversion EX|].
   inversion ST;subst.
   match goal with EC:external_call _ _ _ _ _ _ _|-_=>
     apply(MI name x AL)in EC;destruct EC as[TR[V M]];subst;exact END end.
Qed.
Print Assumptions specification_erasure.
Print Assumptions same_snapshot_continuation.
Print Assumptions external_call_totality.

Theorem source_delay_suffix:FivePIDCompleteResetSupport.Initializer.DelaySuffixGoal.
Proof. exact FivePIDCompleteResetSupport.Initializer.actual_delay_suffix. Qed.
Print Assumptions source_delay_suffix.
