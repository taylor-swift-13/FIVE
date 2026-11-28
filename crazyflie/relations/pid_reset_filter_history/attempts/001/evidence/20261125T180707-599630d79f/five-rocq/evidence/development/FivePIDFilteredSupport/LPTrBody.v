From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Contract Bits CallMemory Memory Locals Atomic Selectors.
From FiveLPSupport Require Import Contract.
From FivePIDFilteredSupport Require Import LPGeometry LPLocals LPFinite.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FiveCrazyfliePID.Execution.ge.
Local Arguments lc_p {original e m bp bx bd bo b p x} _.
Local Arguments lc_x {original e m bp bx bd bo b p x} _.
Local Arguments lc_d {original e m bp bx bd bo b p x} _.
Local Arguments lc_o {original e m bp bx bd bo b p x} _.
Local Arguments lc_load_p {original e m bp bx bd bo b p x} _.
Local Arguments lc_load_x {original e m bp bx bd bo b p x} _.
Local Arguments lc_separated {original e m bp bx bd bo b p x} _.
Local Arguments lc_free {original e m bp bx bd bo b p x} _.
Local Arguments lc_fresh {original e m bp bx bd bo b p x} _.
Local Arguments lc_write_d {original e m bp bx bd bo b p x} _.
Local Arguments lc_write_o {original e m bp bx bd bo b p x} _.
Local Arguments lc_bits {original e m bp bx bd bo b p x} _.
From FivePIDFilteredSupport Require Import LPBody Tracked LPControl LPAtomic LPTrFinite.
From FivePIDRecheckSupport Require Import MathGuards.
Lemma field_math:forall e m j,fp_math_guarded FiveCrazyfliePID.Execution.ge e m(LPGeometry.lp_field j).
Proof. intros;unfold LPGeometry.lp_field,LPGeometry.lp_object,LPGeometry.lp_pointer;LPControl.trivial_math. Qed.
Theorem object_assignment_total:forall original e m bp bx bd bo b p x s d o j v rhs Q k,forall{CODE:AllowedStatement(Sdo(Eassign(lp_field j)rhs tfloat))},
 LPLive original e m bp bx bd bo b p x s d o->(j<7)%nat->In(float_offset j)lp_dirty->simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m rhs->
 (forall mf,LPLive original e mf bp bx bd bo b p x(put s j v)d o->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sdo(Eassign(lp_field j)rhs tfloat))k e m).
Proof.
 intros original e m bp bx bd bo b p x s d o j v rhs Q k CODE C J DIRTY SIMPLE TYPE VALUE MATH END.
 destruct(live_object_store _ _ _ _ _ _ _ _ _ _ _ _ _ j v C J DIRTY)as[mf[STORE NEW]].
 pose proof(lv_locals C)as LOC;pose proof(lv_object C)as MEM.
 eapply LPControl.do_total;[exact CODE|];eapply LPAtomic.atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply lp_field_lvalue;eauto using lc_p,lc_load_p|exact VALUE| |eapply lp_field_end;eauto].
   rewrite(lp_field_pointer _ _ _ _ j MEM J);exact STORE.
 - split;[cbn[fp_math_guarded];split;[apply field_math|exact MATH]|exact I].
 - apply END;exact NEW.
Qed.
Theorem local_assignment_total:forall original e m bp bx bd bo b p x s d o target v rhs Q k,forall{CODE:AllowedStatement(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))},
 LPLive original e m bp bx bd bo b p x s d o->simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m rhs->
 (forall mf,LPLive original e mf bp bx bd bo b p x s(write_raw target v d)(write_out target v o)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))k e m).
Proof.
 intros original e m bp bx bd bo b p x s d o target v rhs Q k CODE C SIMPLE TYPE VALUE MATH END.
 destruct(live_local_store _ _ _ _ _ _ _ _ _ _ _ _ _ target v C)as[mf[STORE NEW]].
 pose proof(lv_locals C)as LOC.
 eapply LPControl.do_total;[exact CODE|];eapply LPAtomic.atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - split;[cbn[fp_math_guarded];split;[exact I|exact MATH]|exact I].
 - apply END;exact NEW.
Qed.
Theorem finite_guard_total:forall original e m bp bx bd bo b p x s v o yes no k Q,forall{CODE:AllowedStatement(Sifthenelse(finite_test FiveCrazyfliePID.Source._delay_element_0)yes no)},
 LPLive original e m bp bx bd bo b p x s(Some v)o->finite32 v->
 (forall mf,LPLive original e mf bp bx bd bo b p x s(Some v)o->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply no k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sifthenelse(finite_test FiveCrazyfliePID.Source._delay_element_0)yes no)k e m).
Proof.
 intros original e m bp bx bd bo b p x s v o yes no k Q CODE C F END;pose proof(lv_locals C)as LOC.
 eapply LPControl.if_start_total;[exact CODE|];eapply LPTrFinite.finite_test_total;[exact F|exact(lc_d LOC)|exact(lc_bits LOC)|exact(lv_d C)|].
 intros mf FRAME;eapply LPControl.if_value_total with(choice:=false);[reflexivity|apply END;eapply live_after_old;eauto].
Qed.
Theorem live_return_total:forall original e m bp bx bd bo b p x s d v Q,forall{CODE:AllowedStatement(Sreturn(Some(local_float FiveCrazyfliePID.Source._output)))},
 LPLive original e m bp bx bd bo b p x s d(Some v)->
 (forall mf,LPMemory mf b p s->Frame original mf b p lp_dirty->(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)->KeepAccess original mf->LPKeep original mf b p->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate(Vsingle v)Kstop mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sreturn(Some(local_float FiveCrazyfliePID.Source._output)))Kstop e m).
Proof.
 intros original e m bp bx bd bo b p x s d v Q CODE C END;destruct(live_finish _ _ _ _ _ _ _ _ _ _ _ _ _ C)as[mf[FREE[MEM[FRAME[VALID[ACCESS KEEP]]]]]].
 eapply LPControl.return_pure_total with(v:=Vsingle v)(result:=Vsingle v)(mf:=mf).
 - exact CODE.
 - reflexivity.
 - change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float FiveCrazyfliePID.Source._output)=Some(Vsingle v));eapply local_float_value;[exact(lc_o(lv_locals C))|exact(lv_o C)].
 - unfold local_float;LPControl.trivial_math.
 - reflexivity.
 - exact FREE.
 - apply END;assumption.
Qed.
