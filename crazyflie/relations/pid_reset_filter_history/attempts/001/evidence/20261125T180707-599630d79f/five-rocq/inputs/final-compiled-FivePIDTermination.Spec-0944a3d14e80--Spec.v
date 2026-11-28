From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FiveCrazyfliePID Require Import Execution.
Definition Termination : Prop := forall args m,
 Acc (successor Execution.ge) (Execution.entry args m).
