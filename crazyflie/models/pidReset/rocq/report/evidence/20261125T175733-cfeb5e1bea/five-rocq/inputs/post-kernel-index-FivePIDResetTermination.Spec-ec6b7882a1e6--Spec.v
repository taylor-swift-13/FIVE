From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
Require FiveCrazyfliePIDReset.Execution.
Definition Termination:Prop:=forall args m,Acc(successor FiveCrazyfliePIDReset.Execution.ge)(FiveCrazyfliePIDReset.Execution.entry args m).
