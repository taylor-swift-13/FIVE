From compcert Require Import Ctypes Csem.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterF.proof Require Import Obligations.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified MedianTotal DomainWitness.
From FivePaparazziUpdateMedianFilterFNoErrorV2 Require Import Spec.

Theorem generated_no_error_goal : Spec.Goal.
Proof.
 unfold Spec.Goal,FivePaparazziUpdateMedianFilterF.proof.Obligations.no_error_goal.
 intros ENV args m PRE.
 apply total_no_error.
 exact(@MedianTotal.median_entry_total ENV args m PRE).
Qed.
Print Assumptions generated_no_error_goal.
