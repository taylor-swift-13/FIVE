From compcert Require Import Values Memory.
From FiveShared.verification Require Import Obligations.
From FiveCrazyfliePID Require Import Execution.
From FivePIDSupport Require Import Contract.
Definition NoError:Prop:=forall args m,Contract.Precondition args m->
 no_error Execution.ge(Execution.entry args m).
Definition NormalCallSummary:Prop:=Contract.CallSummary.
Definition AllReturns:Prop:=Contract.EveryCallSummary.
