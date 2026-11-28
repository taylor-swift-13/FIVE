From Stdlib Require Export String.
From compcert Require Import Values Memory Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Chain.
Require FivePIDTermination.Proof.
From FivePIDFilteredSupport Require Import Contract Chain Cycles Witness.
From FivePIDFiltered Require Import Spec.
Theorem no_error_proved:Spec.NoError.
Proof. intros args m[b[p[s[y[ARGS[MEM DOM]]]]]];subst args;eapply Total.total_no_error;eapply Chain.pid_call_total;eauto. Qed.
Theorem normal_call_summary_proved:Spec.NormalCallSummary.
Proof.
 intros b p s y m MEM DOM;destruct(FivePIDSupport.Chain.total_return_exists _ _ _(Chain.pid_call_total b p s y m MEM DOM))as[v[mf[t[PATH[VALUE[OBJECT[FRAME VALID]]]]]]].
 subst v;exists mf;split;[exists t;exact PATH|exact(conj OBJECT(conj FRAME VALID))].
Qed.
Theorem all_returns_proved:Spec.AllReturns.
Proof. intros b p s y m MEM DOM v mf[t PATH];exact(Total.total_result _ _ _ _ _ _(Chain.pid_call_total b p s y m MEM DOM)PATH). Qed.
Theorem termination_proved:Spec.Termination.
Proof. exact FivePIDTermination.Proof.termination_proved. Qed.
Print Assumptions no_error_proved.
Print Assumptions normal_call_summary_proved.
Print Assumptions all_returns_proved.
Print Assumptions termination_proved.
Theorem execution_exists_proved:Spec.ExecutionExists.
Proof. exact FivePIDFilteredSupport.Cycles.execution_exists. Qed.
Theorem every_execution_proved:Spec.EveryExecution.
Proof. exact FivePIDFilteredSupport.Cycles.every_execution. Qed.
Theorem nonvacuity_proved:Spec.Nonvacuity.
Proof. exact FivePIDFilteredSupport.Witness.nonvacuity. Qed.
Print Assumptions execution_exists_proved.
Print Assumptions every_execution_proved.
Print Assumptions nonvacuity_proved.
