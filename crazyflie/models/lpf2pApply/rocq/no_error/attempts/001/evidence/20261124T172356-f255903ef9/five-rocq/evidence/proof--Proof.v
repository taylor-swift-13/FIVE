From Stdlib Require Import List.
From compcert Require Import Integers Values Memory Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Chain.
From FiveLPSupport Require Import Contract Chain.
From FiveCrazyflieLPF2P Require Import Execution.
From FiveLPSafety Require Import Spec.
From FiveCrazyflieLPF2P.proof Require Import Obligations.
Import ListNotations.
Theorem no_error_proved:FiveLPSafety.Spec.NoError.
Proof. intros args m[b[p[s[x[ARGS[MEM DOM]]]]]];subst args;eapply Total.total_no_error;eapply lp_call_total;eauto. Qed.
Theorem normal_call_summary_proved:FiveLPSafety.Spec.NormalCallSummary.
Proof.
 intros b p s x m MEM DOM.
 destruct(FivePIDSupport.Chain.total_return_exists _ _ _ (lp_call_total b p s x m MEM DOM))as[v[mf[t[PATH[VALUE[OBJECT[FRAME VALID]]]]]]].
 subst v;exists mf;split;[exists t;exact PATH|split;assumption].
Qed.
Theorem all_returns_proved:FiveLPSafety.Spec.AllReturns.
Proof.
 intros b p s x m MEM DOM v mf[t PATH].
 pose proof(Total.total_result _ _ _ _ _ _ (lp_call_total b p s x m MEM DOM) PATH)as[VALUE[OBJECT[FRAME VALID]]];exact(conj VALUE(conj OBJECT FRAME)).
Qed.
Local Transparent FiveCrazyflieLPF2P.Execution.ge.
Theorem generated_no_error_proved:FiveCrazyflieLPF2P.proof.Obligations.no_error_goal LPPrecondition.
Proof. exact no_error_proved. Qed.
Print Assumptions no_error_proved.
Print Assumptions normal_call_summary_proved.
Print Assumptions all_returns_proved.
Print Assumptions generated_no_error_proved.

Print FiveLPSupport.Contract.LPReturns.
Print FiveLPSafety.Spec.NoError.
Print FiveCrazyflieLPF2P.Execution.entry.
Eval cbv [FiveCrazyflieLPF2P.Source.f_lpf2pApply Csyntax.fn_params] in (Csyntax.fn_params FiveCrazyflieLPF2P.Source.f_lpf2pApply).
