From Stdlib Require Import List.
From compcert Require Import Integers Values Memory Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From PprzTrigRelationSupport Require Import Total.
From FiveCrazyfliePID Require Import Execution.
From FivePIDSupport Require Import Contract Chain.
From FivePIDSafety Require Import Spec.
From FiveCrazyfliePID.proof Require Import Obligations.
Require FivePIDTermination.Proof.
Import ListNotations.
Theorem no_error_proved:FivePIDSafety.Spec.NoError.
Proof.
 intros args m [b[p[s[y[ARGS[MEM DOM]]]]]];subst args.
 eapply Total.total_no_error;eapply pid_call_total;eauto.
Qed.
Theorem normal_call_summary_proved:FivePIDSafety.Spec.NormalCallSummary.
Proof.
 intros b p s y m MEM DOM.
 destruct(total_return_exists _ _ _ (pid_call_total b p s y m MEM DOM))as[v[mf[t[PATH[VALUE[OBJECT[FRAME VALID]]]]]]].
 subst v;exists mf;split;[exists t;exact PATH|split;assumption].
Qed.
Theorem all_returns_proved:FivePIDSafety.Spec.AllReturns.
Proof.
 intros b p s y m MEM DOM v mf [t PATH].
 pose proof(Total.total_result _ _ _ _ _ _ (pid_call_total b p s y m MEM DOM) PATH)as[VALUE[OBJECT[FRAME VALID]]].
 exact(conj VALUE(conj OBJECT FRAME)).
Qed.
Print Assumptions no_error_proved.
Print Assumptions normal_call_summary_proved.
Print Assumptions all_returns_proved.

Local Transparent Execution.ge.
Theorem generated_no_error_proved:
 FiveCrazyfliePID.proof.Obligations.no_error_goal Contract.Precondition.
Proof. exact no_error_proved. Qed.
Theorem generated_termination_proved:
 FiveCrazyfliePID.proof.Obligations.termination_goal Contract.Precondition.
Proof. intros args m PRE;exact(FivePIDTermination.Proof.termination_proved args m). Qed.
Print Assumptions generated_no_error_proved.
Print Assumptions generated_termination_proved.
