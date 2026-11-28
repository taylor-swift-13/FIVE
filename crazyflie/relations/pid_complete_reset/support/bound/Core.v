From Stdlib Require Import List String ZArith FunctionalExtensionality.
From compcert Require Import Coqlib Integers Floats AST Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From FivePIDCompleteResetBound Require Import Spec.
Require FivePIDFilteredSupport.Cycles.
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
