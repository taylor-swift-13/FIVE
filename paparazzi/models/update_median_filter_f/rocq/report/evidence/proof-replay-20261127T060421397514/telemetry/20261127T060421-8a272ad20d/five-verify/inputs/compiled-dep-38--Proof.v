From compcert Require Import Ctypes Csem.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterF.proof Require Import Obligations.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified MedianTotal DomainWitness.
From FivePaparazziUpdateMedianFilterFTerminationV2 Require Import Spec.

Theorem generated_termination_goal : Spec.Goal.
Proof.
 unfold Spec.Goal,FivePaparazziUpdateMedianFilterF.proof.Obligations.termination_goal.
 intros ENV args m PRE.
 apply total_accessible.
 exact(@MedianTotal.median_entry_total ENV args m PRE).
Qed.
Print Assumptions generated_termination_goal.
