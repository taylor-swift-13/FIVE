From Stdlib Require Import List ZArith Lia Reals Lra FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits BitsCalls BitExpressions Selectors CallMemory Constrain FloatClass Roundoff Memory Locals Atomic CallAssign.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
From FivePIDSupport Require Import Body Chain.
From FivePIDRecheckSupport Require Import MathGuards.
From FivePIDFilteredSupport Require Import Contract Memory Body Tracked PidControl PidAtomic PidTrAssign Calls.
Import FivePIDFilteredSupport.Contract FivePIDFilteredSupport.Memory FivePIDFilteredSupport.Body.
Local Opaque FiveCrazyfliePID.Execution.ge.
Lemma field_math:forall e m j,fp_math_guarded FiveCrazyfliePID.Execution.ge e m(pid_field j).
Proof. intros;unfold pid_field,pid_object,pid_pointer;PidControl.trivial_math. Qed.
Lemma field_slot_math:forall e m bp b p j lhs,field_slot bp b p j lhs->fp_math_guarded FiveCrazyfliePID.Execution.ge e m lhs.
Proof. intros e m bp b p j lhs[st EQ];subst lhs;destruct st;unfold address_res,object_res,pid_field,pid_object,pid_pointer;PidControl.trivial_math. Qed.
Theorem object_assignment_total:forall original e m bp bm byaw bo bd b p y s out d j v rhs Q k,forall{CODE:AllowedStatement(Sdo(Eassign(pid_field j)rhs tfloat))},
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m rhs->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j v)out d->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(pid_field j)rhs tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v rhs Q k CODE C J DIRTY SIMPLE TYPE VALUE MATH END.
 destruct(live_object_store original e m bp bm byaw bo bd b p y s out d j v C ltac:(lia)DIRTY)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 eapply PidControl.do_total;[exact CODE|];eapply PidAtomic.atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pid_field_lvalue;eauto using local_pid,local_pid_load|exact VALUE| |eapply pid_field_end;eauto;lia].
   rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact STORE.
 - split;[cbn[fp_math_guarded];split;[apply field_math|exact MATH]|exact I].
 - apply END;exact NEW.
Qed.

Theorem local_assignment_total:forall original e m bp bm byaw bo bd b p y s out d target v rhs Q k,forall{CODE:AllowedStatement(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))},
 Live original e m bp bm byaw bo bd b p y s out d->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m rhs->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target v out)(write_delta target v d)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target v rhs Q k CODE C SIMPLE TYPE VALUE MATH END.
 destruct(live_local_store original e m bp bm byaw bo bd b p y s out d target v C)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply PidControl.do_total;[exact CODE|];eapply PidAtomic.atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply local_target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - split;[cbn[fp_math_guarded];split;[exact I|exact MATH]|exact I].
 - apply END;exact NEW.
Qed.

Theorem object_assignop_total:forall original e m bp bm byaw bo bd b p y s out d j v z rhs op Q k,forall{CODE:AllowedStatement(Sdo(Eassignop op(pid_field j)rhs tfloat tfloat))},
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m rhs->
 sem_binary_operation FiveCrazyfliePID.Execution.ge op(Vsingle(s j))tfloat(Vsingle v)tfloat m=Some(Vsingle z)->fp_binary_math_guard op(Vsingle (s j))(Vsingle v)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j z)out d->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassignop op(pid_field j)rhs tfloat tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v z rhs op Q k CODE C J DIRTY SIMPLE TYPE VALUE MATH OP GUARD END.
 destruct(live_object_store original e m bp bm byaw bo bd b p y s out d j z C ltac:(lia)DIRTY)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 eapply PidControl.do_total;[exact CODE|];eapply PidAtomic.atomic_do_prefix_total with(v:=Vsingle z)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assignop_float_eval;[reflexivity|exact TYPE|eapply pid_field_lvalue;eauto using local_pid,local_pid_load|exact VALUE| |exact OP| |eapply pid_field_end;eauto;lia].
   + rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact(pid_load _ _ _ _ MEM j ltac:(lia)).
   + rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact STORE.
 - split;[cbn[fp_math_guarded];split;[apply field_math|exact MATH]|cbn[compound_guard];intros vl vr LV RV;
   assert(READ:PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(field_read j)=Some(Vsingle(s j)))by(eapply field_read_value;eauto using local_pid,local_pid_load);
   change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(field_read j)=Some vl)in LV;
   rewrite READ in LV;rewrite VALUE in RV;inversion LV;inversion RV;subst;exact GUARD].
 - apply END;exact NEW.
Qed.

Theorem local_assignop_total:forall original e m bp bm byaw bo bd b p y s out d target old v z rhs op Q k,forall{CODE:AllowedStatement(Sdo(Eassignop op(Evar(target_id target)tfloat)rhs tfloat tfloat))},
 Live original e m bp bm byaw bo bd b p y s out d->Mem.load Mfloat32 m(target_block target bo bd)0=Some(Vsingle old)->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m rhs->
 sem_binary_operation FiveCrazyfliePID.Execution.ge op(Vsingle old)tfloat(Vsingle v)tfloat m=Some(Vsingle z)->fp_binary_math_guard op(Vsingle old)(Vsingle v)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target z out)(write_delta target z d)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassignop op(Evar(target_id target)tfloat)rhs tfloat tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target old v z rhs op Q k CODE C LOAD SIMPLE TYPE VALUE MATH OP GUARD END.
 destruct(live_local_store original e m bp bm byaw bo bd b p y s out d target z C)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply PidControl.do_total;[exact CODE|];eapply PidAtomic.atomic_do_prefix_total with(v:=Vsingle z)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assignop_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply local_target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact LOAD|exact OP|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - split;[cbn[fp_math_guarded];split;[exact I|exact MATH]|cbn[compound_guard];intros vl vr LV RV;
   assert(READ:PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float(target_id target))=Some(Vsingle old))by(eapply local_float_value;[eapply local_target_lookup;exact LOC|exact LOAD]);
   change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float(target_id target))=Some vl)in LV;
   rewrite READ in LV;rewrite VALUE in RV;inversion LV;inversion RV;subst;exact GUARD].
 - apply END;exact NEW.
Qed.

Theorem object_call_total:forall original e m bp bm byaw bo bd b p y s out d j a1 a2 a3 v1 v2 v3 Q k,forall{CODE:AllowedStatement(Sdo(Eassign(pid_field j)(constrain_call a1 a2 a3)tfloat))},
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple a1=true->simple a2=true->simple a3=true->typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a3=Some(Vsingle v3)->
 finite32 v1->finite32 v2->finite32 v3->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a1->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a2->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a3->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j(constrained v1 v2 v3))out d->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(pid_field j)(constrain_call a1 a2 a3)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j a1 a2 a3 v1 v2 v3 Q k CODE C J DIRTY S1 S2 S3 T1 T2 T3 V1 V2 V3 F1 F2 F3 G1 G2 G3 END.
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 pose proof(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC)as LOOK;pose proof(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC)as LOAD.
 eapply PidControl.do_total;[exact CODE|];eapply PidTrAssign.assignment_call_prefix_total with(Slot:=field_slot bp b p j)(b:=b)(p:=Ptrofs.add p(Ptrofs.repr(float_offset j)))
 (fd:=Internal FiveCrazyfliePID.Source.f_constrain)(args:=[Vsingle v1;Vsingle v2;Vsingle v3])(res:=constrained v1 v2 v3).
 - eapply field_slot_data;eauto.
 - intros;eapply field_slot_lred;eauto.
 - intros;eapply field_slot_rred;eauto.
 - intros lhs SLOT mf FRAME;eapply field_slot_math;exact SLOT.
 - exists(pid_field j),(constrain_call a1 a2 a3);split;[reflexivity|split].
   + exists PtrName;reflexivity.
   + eapply constrain_pure_call;eauto using local_constrain.
 - cbn[fp_math_guarded constrain_call];split;[apply field_math|];split;[unfold constrain_function_expr;PidControl.trivial_math|];exact(conj G1(conj G2(conj G3 I))).
 - eapply pid_field_end;eauto;lia.
 - intros base BASE CONT;eapply Calls.constrain_tracked;eauto.
 - intros mf FRAME;pose proof(live_after_old _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C FRAME)as CURRENT.
   destruct(live_object_store original e mf bp bm byaw bo bd b p y s out d j(constrained v1 v2 v3)CURRENT ltac:(lia)DIRTY)as[ms[STORE NEW]].
   exists ms;split;[rewrite(pid_field_pointer _ _ _ _ j(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ CURRENT)ltac:(lia));exact STORE|apply END;exact NEW].
Qed.

Theorem local_call_total:forall original e m bp bm byaw bo bd b p y s out d target a1 a2 a3 v1 v2 v3 Q k,forall{CODE:AllowedStatement(Sdo(Eassign(Evar(target_id target)tfloat)(constrain_call a1 a2 a3)tfloat))},
 Live original e m bp bm byaw bo bd b p y s out d->
 simple a1=true->simple a2=true->simple a3=true->typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a3=Some(Vsingle v3)->
 finite32 v1->finite32 v2->finite32 v3->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a1->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a2->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a3->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target(constrained v1 v2 v3)out)(write_delta target(constrained v1 v2 v3)d)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(Evar(target_id target)tfloat)(constrain_call a1 a2 a3)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target a1 a2 a3 v1 v2 v3 Q k CODE C S1 S2 S3 T1 T2 T3 V1 V2 V3 F1 F2 F3 G1 G2 G3 END.
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 pose proof(local_target_lookup _ _ _ _ _ _ _ _ _ _ _ target LOC)as LOOK.
 eapply PidControl.do_total;[exact CODE|];eapply PidTrAssign.assignment_call_prefix_total with(Slot:=local_slot(target_id target)(target_block target bo bd))(b:=target_block target bo bd)(p:=Ptrofs.zero)
 (fd:=Internal FiveCrazyfliePID.Source.f_constrain)(args:=[Vsingle v1;Vsingle v2;Vsingle v3])(res:=constrained v1 v2 v3).
 - eapply local_slot_data;eauto.
 - intros;eapply local_slot_lred;eauto.
 - intros;eapply local_slot_rred;eauto.
 - intros lhs[SLOT|SLOT]mf FRAME;subst lhs;exact I.
 - exists(Evar(target_id target)tfloat),(constrain_call a1 a2 a3);split;[reflexivity|split].
   + left;reflexivity.
   + eapply constrain_pure_call;eauto using local_constrain.
 - cbn[fp_math_guarded constrain_call];split;[exact I|];split;[unfold constrain_function_expr;PidControl.trivial_math|];exact(conj G1(conj G2(conj G3 I))).
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - intros base BASE CONT;eapply Calls.constrain_tracked;eauto.
 - intros mf FRAME;pose proof(live_after_old _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C FRAME)as CURRENT.
   destruct(live_local_store original e mf bp bm byaw bo bd b p y s out d target(constrained v1 v2 v3)CURRENT)as[ms[STORE NEW]].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact STORE|apply END;exact NEW].
Qed.

Theorem field_nan_total:forall e m k bp b p s Q,
 e!FiveCrazyfliePID.Source._pid=Some(bp,pid_pointer_type)->e!FiveCrazyfliePID.Source.___FLOAT_BITS=None->Mem.load Mptr m bp 0=Some(Vptr b p)->FivePIDFilteredSupport.Contract.PidMemory m b p s->
 (forall mf,OldFrame m mf->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_pidUpdate(Eval(nan_value(s 4%nat))tint)k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_pidUpdate(field_nan_test 4%nat)k e m).
Proof.
 intros e m k bp b p s Q LOOK GLOBAL PD MEM END.
 destruct pid_composite as[co[CO OFF]].
 pose proof(OFF 4%nat ltac:(lia))as FIELD_OFFSET;change(field_offset FiveCrazyfliePID.Execution.ge FiveCrazyfliePID.Source._deriv(co_members co)=OK(16,Full))in FIELD_OFFSET.
 pose proof(old_frame_refl m)as FRAME.
 let facts cur :=
 pose proof(pointer_deref cur bp b p PD)as PTR;
 change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet pid_pointer_type cur bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p))in PTR;
 pose proof(object_deref cur b p)as OBJ;
 change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet pid_type cur b p Full=Some(Control.quiet,E0,Vptr b p))in OBJ;
 assert(ARG:Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet tfloat cur b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))by
 (change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge PureDenotation.quiet_world tfloat cur b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(PureDenotation.quiet_world,E0,Vsingle(s 4%nat)));
 apply float_deref_at;[rewrite(pid_field_pointer _ _ _ _ 4%nat MEM ltac:(lia));exact(pid_load _ _ _ _ MEM 4%nat ltac:(lia))|eapply pid_field_end;eauto;lia]);
 change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet tfloat cur b(Ptrofs.add p(Ptrofs.repr 16))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))in ARG in
 facts m.
 let rec reduce := repeat(progress(
 cbn[field_nan_test field_read pid_field pid_object pid_pointer bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint pid_pointer_type pid_type tptr noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?PTR,?OBJ,?ARG,?CO,?FIELD_OFFSET,?uint_mask_eval,?uint_gt_eval,?dec_eq_true))in
 let rec reduce_in IN := repeat(progress(
 cbn[field_nan_test field_read pid_field pid_object pid_pointer bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint pid_pointer_type pid_type tptr noattr
 sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?PTR,?OBJ,?ARG,?CO,?FIELD_OFFSET,?uint_mask_eval,?uint_gt_eval,?dec_eq_true in IN))in
 let rec dag frame :=tryif solve[apply END;exact frame]then idtac else lazymatch goal with
 | |-FivePIDFilteredSupport.Tracked.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>apply PidControl.return_to_caller_total;dag frame
 | |-FivePIDFilteredSupport.Tracked.total _ _ (Callstate(Internal FiveCrazyfliePID.Source.f___FLOAT_BITS)[Vsingle ?xx]?base ?cur)=>
 eapply Calls.bits_tracked;[exact I|];let mf:=fresh "mf"in let F:=fresh "BITFRAME"in intros mf F;
 let M:=fresh "MEM"in pose proof(pid_after_old _ _ _ _ _ MEM F)as M;
 let P:=fresh "PD"in assert(P:Mem.load Mptr mf bp 0=Some(Vptr b p))by(rewrite(old_load _ _ F Mptr bp 0(from_load_valid _ _ _ _ _ PD));exact PD);
 clear PD MEM PTR OBJ ARG;rename M into MEM;rename P into PD;
 pose proof(pointer_deref mf bp b p PD)as PTR;change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet pid_pointer_type mf bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p))in PTR;
 pose proof(object_deref mf b p)as OBJ;change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet pid_type mf b p Full=Some(Control.quiet,E0,Vptr b p))in OBJ;
 assert(ARG:Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet tfloat mf b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))by
 (change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge PureDenotation.quiet_world tfloat mf b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(PureDenotation.quiet_world,E0,Vsingle(s 4%nat)));
 apply float_deref_at;[rewrite(pid_field_pointer _ _ _ _ 4%nat MEM ltac:(lia));exact(pid_load _ _ _ _ MEM 4%nat ltac:(lia))|eapply pid_field_end;eauto;lia]);
 change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet tfloat mf b(Ptrofs.add p(Ptrofs.repr 16))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))in ARG;
 let NEW:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame F)as NEW;dag NEW
 |_=>
 eapply PidControl.quiet_successors_total;[typeclasses eauto|reflexivity|reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]
 end in dag FRAME.
Qed.

Theorem live_return_total:forall original e m bp bm byaw bo bd b p y s v d Q,forall{CODE:AllowedStatement(Sreturn(Some(local_float FiveCrazyfliePID.Source._output)))},
 Live original e m bp bm byaw bo bd b p y s(Some v)d->
 (forall mf,FivePIDFilteredSupport.Contract.PidMemory mf b p s->Frame original mf b p dirty->(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate(Vsingle v)Kstop mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sreturn(Some(local_float FiveCrazyfliePID.Source._output)))Kstop e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s v d Q CODE C END.
 destruct(live_finish _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as[mf[FREE[MEM[FRAME VALID]]]].
 eapply PidControl.return_pure_total with(v:=Vsingle v)(result:=Vsingle v)(mf:=mf).
 - exact CODE.
 - reflexivity.
 - change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float FiveCrazyfliePID.Source._output)=Some(Vsingle v)).
   eapply local_float_value;[exact(local_output _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)].
 - unfold local_float;PidControl.trivial_math.
 - reflexivity.
 - exact FREE.
 - apply END;assumption.
Qed.

Theorem yaw_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,forall{CODE:AllowedStatement(Sifthenelse yaw_read yes no)},
 Live original e m bp bm byaw bo bd b p y s out d->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate no k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse yaw_read yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q CODE C END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply PidControl.if_pure_total with(v:=Vint Int.zero)(choice:=false);[exact CODE|reflexivity| |unfold yaw_read;PidControl.trivial_math|reflexivity|exact END].
 change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m yaw_read=Some(Vint Int.zero));unfold yaw_read;eapply local_yaw_value;eauto using local_yaw,local_yaw_load.
Qed.

Theorem enable_true_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,forall{CODE:AllowedStatement(Sifthenelse enable_read yes no)},
 Live original e m bp bm byaw bo bd b p y s out d->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate yes k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse enable_read yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q CODE C END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply PidControl.if_pure_total with(v:=Vint Int.one)(choice:=true);[exact CODE|reflexivity| |unfold enable_read,pid_object,pid_pointer;PidControl.trivial_math|reflexivity|exact END].
 change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m enable_read=Some(Vint Int.one));eapply enable_read_value;eauto using local_pid,local_pid_load,live_object.
Qed.

Theorem limit_true_total:forall original e m bp bm byaw bo bd b p y s out d j L yes no k Q,forall{CODE:AllowedStatement(Sifthenelse(limit_guard j)yes no)},
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->s j=L->
 sem_binary_operation FiveCrazyfliePID.Execution.ge One(Vsingle L)tfloat(Vint Int.zero)tint m=Some(Vint Int.one)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate yes k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse(limit_guard j)yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j L yes no k Q CODE C J VALUE SEM END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply PidControl.if_pure_total with(v:=Vint Int.one)(choice:=true);[exact CODE|reflexivity| |unfold limit_guard,field_read,pid_field,pid_object,pid_pointer;PidControl.trivial_math|reflexivity|exact END].
 change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(limit_guard j)=Some(Vint Int.one));unfold limit_guard.
 eapply pure_binary_eval;[reflexivity|reflexivity| |reflexivity|exact SEM].
 rewrite <-VALUE;eapply field_read_value;eauto using local_pid,local_pid_load,live_object.
Qed.

Theorem field_nan_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,forall{CODE:AllowedStatement(Sifthenelse(field_nan_test 4%nat)yes no)},
 Live original e m bp bm byaw bo bd b p y s out d->finite32(s 4%nat)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s out d->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate no k e mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse(field_nan_test 4%nat)yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q CODE C FIN END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply PidControl.if_start_total;[exact CODE|];eapply field_nan_total.
 - exact(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(local_bits _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C).
 - intros mf FRAME;rewrite(finite_nan_guard _ FIN);eapply PidControl.if_value_total with(choice:=false);[reflexivity|apply END;eapply live_after_old;eauto].
Qed.
