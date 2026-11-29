From Stdlib Require Import List.
From compcert Require Import Floats Values Memory Events Csem Smallstep.
From FiveVariance Require Import Execution.
From FiveVarianceProof Require Import Domain.
Definition ZeroVarianceRefutation:Prop:=
 forall args m,ValidInputs args m->
 (exists trace mf,star Csem.step Execution.ge(Execution.entry args m)trace(Returnstate(Vsingle ActualResult)Kstop mf)) /\
 (forall trace v mf,star Csem.step Execution.ge(Execution.entry args m)trace(Returnstate v Kstop mf)->
 v=Vsingle ActualResult /\ Float32.is_nan ActualResult=true /\ ActualResult<>Float32.zero).
