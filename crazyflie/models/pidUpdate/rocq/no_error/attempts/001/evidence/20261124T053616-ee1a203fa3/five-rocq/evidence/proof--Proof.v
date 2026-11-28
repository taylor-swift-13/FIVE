From Stdlib Require Import List.
From compcert Require Import Integers Values Memory Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From PprzTrigRelationSupport Require Import Total.
From FiveCrazyfliePID Require Import Execution.
From FivePIDSupport Require Import Contract Chain.
From FivePIDSafety Require Import Spec.
Import ListNotations.
Theorem no_error_proved:Spec.NoError.
Proof.
 intros args m [b[p[s[y[ARGS[MEM DOM]]]]]];subst args.
 eapply Total.total_no_error;eapply pid_call_total;eauto.
Qed.
Theorem normal_call_summary_proved:Spec.NormalCallSummary.
Proof.
 intros b p s y m MEM DOM.
 destruct(total_return_exists _ _ _ (pid_call_total b p s y m MEM DOM))as[v[mf[t[PATH[VALUE[OBJECT[FRAME VALID]]]]]]].
 subst v;exists mf;split;[exists t;exact PATH|split;assumption].
Qed.
Theorem all_returns_proved:Spec.AllReturns.
Proof.
 intros b p s y m MEM DOM v mf [t PATH].
 pose proof(Total.total_result _ _ _ _ _ _ (pid_call_total b p s y m MEM DOM) PATH)as[VALUE[OBJECT[FRAME VALID]]].
 exact(conj VALUE(conj OBJECT FRAME)).
Qed.
Print Assumptions no_error_proved.
Print Assumptions normal_call_summary_proved.
Print Assumptions all_returns_proved.
