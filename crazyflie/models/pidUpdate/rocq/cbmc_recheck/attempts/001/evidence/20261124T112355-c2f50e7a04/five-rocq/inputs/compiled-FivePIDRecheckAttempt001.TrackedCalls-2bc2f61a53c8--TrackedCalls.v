From Stdlib Require Import List.
From compcert Require Import Integers Floats Values Memory Events Ctypes Csem.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Bits BitsCalls Constrain.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDRecheck Require Import Spec.
From FivePIDRecheckAttempt001 Require Import Tracked HelperRegions CallLift.
Import ListNotations.
Definition Returned(original:mem)(expected:val)(v:val)(mf:mem):Prop:=v=expected/\OldFrame original mf.
Theorem constrain_tracked:forall original v lo hi base Q,
 finite32 v->finite32 lo->finite32 hi->is_call_cont base->
 (forall mf,OldFrame original mf->Tracked.total Execution.ge Q(Returnstate(Vsingle(constrained v lo hi))base mf))->
 Tracked.total Execution.ge Q(Callstate(Internal Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]base original).
Proof.
 intros original v lo hi base Q FV FL FH BASE END.
 assert(GOOD:In Source.f_constrain helper_functions)by(right;right;right;left;reflexivity).
 destruct(helper_entry _ GOOD[Vsingle v;Vsingle lo;Vsingle hi]original)as[SOURCE[SMALL CLEAN]].
 assert(RAW:Total.total Execution.ge(Returned original(Vsingle(constrained v lo hi)))
 (Callstate(Internal Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]Kstop original)).
 { apply constrain_total_cont;[exact FV|exact FL|exact FH|exact I|];intros mf OLD;apply Total.total_final;exact(conj eq_refl OLD). }
 change(Tracked.total Execution.ge Q(append_state base(Callstate(Internal Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]Kstop original))).
 eapply append_tracked;[eapply decorate_helper;[exact RAW|exact SOURCE|exact SMALL|exact CLEAN]|exact SOURCE|exact BASE|].
 intros result mf[VALUE OLD];subst result;apply END;exact OLD.
Qed.
Theorem bits_tracked:forall x m base Q,is_call_cont base->
 (forall mf,OldFrame m mf->Tracked.total Execution.ge Q(Returnstate(Vint(Float32.to_bits x))base mf))->
 Tracked.total Execution.ge Q(Callstate(Internal Source.f___FLOAT_BITS)[Vsingle x]base m).
Proof.
 intros x m base Q BASE END.
 assert(GOOD:In Source.f___FLOAT_BITS helper_functions)by(left;reflexivity).
 destruct(helper_entry _ GOOD[Vsingle x]m)as[SOURCE[SMALL CLEAN]].
 assert(RAW:Total.total Execution.ge(Returned m(Vint(Float32.to_bits x)))
 (Callstate(Internal Source.f___FLOAT_BITS)[Vsingle x]Kstop m)).
 { apply bits_total_cont;[exact I|];intros mf OLD;apply Total.total_final;exact(conj eq_refl OLD). }
 change(Tracked.total Execution.ge Q(append_state base(Callstate(Internal Source.f___FLOAT_BITS)[Vsingle x]Kstop m))).
 eapply append_tracked;[eapply decorate_helper;[exact RAW|exact SOURCE|exact SMALL|exact CLEAN]|exact SOURCE|exact BASE|].
 intros result mf[VALUE OLD];subst result;apply END;exact OLD.
Qed.
Print Assumptions constrain_tracked.
Print Assumptions bits_tracked.
