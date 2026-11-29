From Stdlib Require Import List.
From compcert Require Import Csem Values Memory.
From FiveShared.verification Require Import Obligations.
From FiveVariance Require Import Execution.
From FiveVarianceProof Require Import Domain.
Definition AllSuccessorsTerminate:Prop:=
 forall args m,ValidInputs args m->Acc(successor Execution.ge)(Execution.entry args m).
