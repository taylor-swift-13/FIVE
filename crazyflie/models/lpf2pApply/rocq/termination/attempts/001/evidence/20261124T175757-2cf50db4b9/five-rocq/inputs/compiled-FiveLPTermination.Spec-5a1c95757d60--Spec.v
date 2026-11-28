From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FiveCrazyflieLPF2P Require Import Execution.
Definition Termination:Prop:=forall args m,Acc(successor FiveCrazyflieLPF2P.Execution.ge)(FiveCrazyflieLPF2P.Execution.entry args m).
