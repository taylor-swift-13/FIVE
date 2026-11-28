From Stdlib Require Import List Lia.
From compcert Require Import Integers Floats Values Memory Events Ctypes Csyntax Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Bits BitsCalls Constrain.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDRecheckAttempt001 Require Import HelperRegions CallLift.
From FivePIDFiltered Require Import Spec.
From FivePIDFilteredSupport Require Import Tracked.
Import ListNotations.
Module H:=FivePIDRecheckAttempt001.HelperRegions.
Module LIFT:=FivePIDRecheckAttempt001.CallLift.
Lemma helper_control:forall ge Q s,Total.total ge Q s->H.clean s->Spec.SourceControl s.
Proof.
 intros ge Q s TOTAL CL;destruct s as[f st k e m|f a k e m|fd args k m|v k m|];cbn[H.clean Spec.SourceControl]in *.
 - right;right;exact(proj1 CL).
 - split;[right;right;exact(proj1 CL)|intros[EQ|EQ];subst f;destruct CL as[IN REST];destruct IN as[EQ|[EQ|[EQ|[EQ|[]]]]];discriminate].
 - destruct fd;[right;right;exact(proj1 CL)|contradiction].
 - exact I.
 - destruct(Total.total_progress _ _ _ TOTAL)as[[v[m EQ]]|[t[n STEP]]];[discriminate|destruct STEP as[ES|SS];inversion ES||inversion SS].
Qed.
Theorem decorate_helper:forall Q s,Total.total FiveCrazyfliePID.Execution.ge Q s->H.source s->H.rank s<5000->H.clean s->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q s.
Proof.
 intros Q s TOTAL;induction TOTAL as[v m POST|s EXISTS NEXT IH];intros SOURCE SMALL CLEAN.
 - apply FivePIDFilteredSupport.Tracked.final;exact POST.
 - apply FivePIDFilteredSupport.Tracked.next.
   + eapply helper_control;[apply Total.total_next;[exact EXISTS|exact NEXT]|exact CLEAN].
   + exact EXISTS.
   + intros t n STEP;apply(IH t n STEP).
     * exact(H.source_step s t n SOURCE STEP).
     * pose proof(H.step_rank s t n SOURCE SMALL STEP);lia.
     * exact(H.clean_step s t n SOURCE SMALL CLEAN STEP).
Qed.
Lemma append_control:forall base s,Spec.SourceControl(LIFT.append_state base s)<->Spec.SourceControl s.
Proof. intros base s;destruct s;reflexivity. Qed.
Theorem append_tracked:forall Q s,FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q s->H.source s->forall base R,
 is_call_cont base->(forall v m,Q v m->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge R(Returnstate v base m))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge R(LIFT.append_state base s).
Proof.
 intros Q s TOTAL;induction TOTAL as[v m POST|s CONTROL EXISTS NEXT IH];intros SOURCE base R BASE END.
 - cbn[LIFT.append_state LIFT.append_cont];apply END;exact POST.
 - assert(NONFINAL:forall v m,s<>Returnstate v Kstop m).
   { intros v m EQ;subst s;destruct EXISTS as[t[n STEP]];eapply Total.final_nostep;exact STEP. }
   apply FivePIDFilteredSupport.Tracked.next.
   + apply(proj2(append_control base s));exact CONTROL.
   + destruct EXISTS as[t[n STEP]];exists t,(LIFT.append_state base n);apply LIFT.append_step_forward;assumption.
   + intros t n STEP;destruct(LIFT.append_step_inverse _ _ _ _ BASE SOURCE NONFINAL STEP)as[raw[EQ RAW]];subst n.
     apply(IH t raw RAW);[exact(H.source_step s t raw SOURCE RAW)|exact BASE|exact END].
Qed.
Definition Returned(original:mem)(expected:val)(v:val)(mf:mem):Prop:=v=expected/\OldFrame original mf.
Theorem constrain_tracked:forall original v lo hi base Q,
 finite32 v->finite32 lo->finite32 hi->is_call_cont base->
 (forall mf,OldFrame original mf->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate(Vsingle(constrained v lo hi))base mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Callstate(Internal FiveCrazyfliePID.Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]base original).
Proof.
 intros original v lo hi base Q FV FL FH BASE END.
 assert(GOOD:In FiveCrazyfliePID.Source.f_constrain Spec.helpers)by(right;right;right;left;reflexivity).
 destruct(H.helper_entry _ GOOD[Vsingle v;Vsingle lo;Vsingle hi]original)as[SOURCE[SMALL CLEAN]].
 assert(RAW:Total.total FiveCrazyfliePID.Execution.ge(Returned original(Vsingle(constrained v lo hi)))
 (Callstate(Internal FiveCrazyfliePID.Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]Kstop original)).
 { apply constrain_total_cont;[exact FV|exact FL|exact FH|exact I|];intros mf OLD;apply Total.total_final;exact(conj eq_refl OLD). }
 change(FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(LIFT.append_state base(Callstate(Internal FiveCrazyfliePID.Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]Kstop original))).
 eapply append_tracked;[eapply decorate_helper;[exact RAW|exact SOURCE|exact SMALL|exact CLEAN]|exact SOURCE|exact BASE|].
 intros result mf[VALUE OLD];subst result;apply END;exact OLD.
Qed.
Theorem bits_tracked:forall x m base Q,is_call_cont base->
 (forall mf,OldFrame m mf->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate(Vint(Float32.to_bits x))base mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Callstate(Internal FiveCrazyfliePID.Source.f___FLOAT_BITS)[Vsingle x]base m).
Proof.
 intros x m base Q BASE END.
 assert(GOOD:In FiveCrazyfliePID.Source.f___FLOAT_BITS Spec.helpers)by(left;reflexivity).
 destruct(H.helper_entry _ GOOD[Vsingle x]m)as[SOURCE[SMALL CLEAN]].
 assert(RAW:Total.total FiveCrazyfliePID.Execution.ge(Returned m(Vint(Float32.to_bits x)))
 (Callstate(Internal FiveCrazyfliePID.Source.f___FLOAT_BITS)[Vsingle x]Kstop m)).
 { apply bits_total_cont;[exact I|];intros mf OLD;apply Total.total_final;exact(conj eq_refl OLD). }
 change(FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(LIFT.append_state base(Callstate(Internal FiveCrazyfliePID.Source.f___FLOAT_BITS)[Vsingle x]Kstop m))).
 eapply append_tracked;[eapply decorate_helper;[exact RAW|exact SOURCE|exact SMALL|exact CLEAN]|exact SOURCE|exact BASE|].
 intros result mf[VALUE OLD];subst result;apply END;exact OLD.
Qed.
Print Assumptions constrain_tracked.
Print Assumptions bits_tracked.
