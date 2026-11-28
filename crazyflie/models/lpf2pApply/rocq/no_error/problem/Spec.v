From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FiveCrazyflieLPF2P Require Import Execution.
From FiveLPSupport Require Import Contract.
Definition NoError:Prop:=forall args m,LPPrecondition args m->Obligations.no_error FiveCrazyflieLPF2P.Execution.ge(FiveCrazyflieLPF2P.Execution.entry args m).
Definition NormalCallSummary:Prop:=LPCallSummary.
Definition AllReturns:Prop:=LPEveryCallSummary.
