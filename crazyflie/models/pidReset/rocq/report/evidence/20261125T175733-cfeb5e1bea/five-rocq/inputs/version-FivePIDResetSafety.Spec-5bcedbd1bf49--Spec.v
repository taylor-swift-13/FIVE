From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FivePIDResetSupport Require Import Contract.
Definition NoError:Prop:=forall args m,Precondition args m->no_error RE.ge(RE.entry args m).
Definition NormalCallSummary:Prop:=CallSummary.
Definition AllReturns:Prop:=EveryCallSummary.
Definition Nonvacuity:Prop:=Nonvacuous.
