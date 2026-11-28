From Stdlib Require Import List.
From compcert Require Import Floats Values Memory Events Ctypes Csyntax Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDTerminationSupport Require Import TargetTermination.
From FivePIDRecheckAttempt001 Require Import CallLift HelperRegions.
From FiveLPSupport Require Import Contract.
From FivePIDFilteredSupport Require Import LPChain.
Import ListNotations.
Lemma append_total:forall Q s,Total.total FiveCrazyfliePID.Execution.ge Q s->HelperRegions.source s->forall base R,
 is_call_cont base->(forall v m,Q v m->Total.total FiveCrazyfliePID.Execution.ge R(Returnstate v base m))->
 Total.total FiveCrazyfliePID.Execution.ge R(CallLift.append_state base s).
Proof.
 intros Q s TOTAL;induction TOTAL as[v m POST|s EXISTS NEXT IH];intros SOURCE base R BASE END.
 - cbn[CallLift.append_state CallLift.append_cont];apply END;exact POST.
 - assert(NONFINAL:forall v m,s<>Returnstate v Kstop m).
   { intros v m EQ;subst s;destruct EXISTS as[t[n STEP]];eapply Total.final_nostep;exact STEP. }
   apply Total.total_next.
   + destruct EXISTS as[t[n STEP]];exists t,(CallLift.append_state base n);apply CallLift.append_step_forward;assumption.
   + intros t n STEP;destruct(CallLift.append_step_inverse _ _ _ _ BASE SOURCE NONFINAL STEP)as[raw[EQ RAW]];subst n.
     apply(IH t raw RAW);[exact(HelperRegions.source_step s t raw SOURCE RAW)|exact BASE|exact END].
Qed.
Theorem lp_total_cont:forall b p s x m base Q,LPMemory m b p s->LPDomain s x->is_call_cont base->
 (forall v mf,LPChain.LPStrongPost m b p s x v mf->Total.total FiveCrazyfliePID.Execution.ge Q(Returnstate v base mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)[Vptr b p;Vsingle x]base m).
Proof.
 intros b p s x m base Q MEM DOM BASE END.
 change(Total.total FiveCrazyfliePID.Execution.ge Q(CallLift.append_state base(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)[Vptr b p;Vsingle x]Kstop m))).
 eapply append_total with(Q:=LPChain.LPStrongPost m b p s x);[exact(LPChain.lp_call_total b p s x m MEM DOM)| |exact BASE|exact END].
 split;[exists FiveCrazyfliePID.Source._lpf2pApply;vm_compute;auto 80|constructor].
Qed.
