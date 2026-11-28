From Stdlib Require Import List ZArith Lia Reals Lra FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits BitsCalls BitExpressions Selectors CallMemory Constrain FloatClass Roundoff Memory Locals Atomic CallAssign.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDSupport Require Import Body.
From FivePIDFilteredSupport Require Import Contract Memory.
Import ListNotations.
Local Open Scope Z_scope.
Record Live(original:mem)(e:env)(m:mem)(bp bm byaw bo bd b:block)(p:ptrofs)(y:float32)(s:Snapshot)(out d:option float32):Prop:={
 live_locals:LocalContext original e m bp bm byaw bo bd b p y;
 live_object:PidMemory m b p s;
 live_frame:Frame original m b p dirty;
 live_valid:forall bb,Mem.valid_block original bb->Mem.valid_block m bb;
 live_origin:Mem.valid_block original b;
 live_output:MaybeLoad m bo out;live_delta:MaybeLoad m bd d;live_filter:e!FiveCrazyfliePID.Source._lpf2pApply=None
}.

Lemma live_after_old:forall original e m mf bp bm byaw bo bd b p y s out d,
 Live original e m bp bm byaw bo bd b p y s out d->OldFrame m mf->Live original e mf bp bm byaw bo bd b p y s out d.
Proof.
 intros original e m mf bp bm byaw bo bd b p y s out d C F;destruct C as[LOC MEM FRAME VALID ORIGIN O D FILTER];constructor.
 - eapply locals_after_old;eauto.
 - eapply pid_after_old;eauto.
 - eapply frame_after_old;eauto.
 - intros bb VB;eapply old_valid;eauto.
 - exact ORIGIN.
 - destruct out;cbn[MaybeLoad]in *;auto;rewrite(old_load _ _ F Mfloat32 bo 0(from_load_valid _ _ _ _ _ O));exact O.
 - destruct d;cbn[MaybeLoad]in *;auto;rewrite(old_load _ _ F Mfloat32 bd 0(from_load_valid _ _ _ _ _ D));exact D.
 - exact FILTER.
Qed.

Theorem live_object_store:forall original e m bp bm byaw bo bd b p y s out d j v,
 Live original e m bp bm byaw bo bd b p y s out d->(j<23)%nat->In(float_offset j)dirty->
 exists mf,Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf/\Live original e mf bp bm byaw bo bd b p y(put s j v)out d.
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v C J DIRTY.
 destruct C as[LOC MEM FRAME VALID ORIGIN O D FILTER].
 destruct(pid_store _ _ _ _ j v J MEM)as[mf[ST NEW]].
 destruct(fresh_object_distinct _ _ _ _ _ _ _ _ _ _ _ _ LOC ORIGIN)as[NP[NM[NY[NO ND]]]].
 exists mf;split;[exact ST|constructor].
 - eapply locals_after_store;eauto.
 - exact NEW.
 - eapply frame_store;eauto.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply VALID;exact VB].
 - exact ORIGIN.
 - destruct out;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact O.
 - destruct d;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact D.
 - exact FILTER.
Qed.

Theorem live_local_store:forall original e m bp bm byaw bo bd b p y s out d k v,
 Live original e m bp bm byaw bo bd b p y s out d->exists mf,
 Mem.store Mfloat32 m(target_block k bo bd)0(Vsingle v)=Some mf/\
 Live original e mf bp bm byaw bo bd b p y s(write_output k v out)(write_delta k v d).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d k v C.
 destruct C as[LOC MEM FRAME VALID ORIGIN O D FILTER].
 assert(ACCESS:Mem.valid_access m Mfloat32(target_block k bo bd)0 Writable).
 { destruct k;cbn[target_block];[exact(local_output_write _ _ _ _ _ _ _ _ _ _ _ LOC)|exact(local_delta_write _ _ _ _ _ _ _ _ _ _ _ LOC)]. }
 destruct(Mem.valid_access_store _ _ _ _ (Vsingle v) ACCESS)as[mf ST].
 destruct(local_target_separated _ _ _ _ _ _ _ _ _ _ _ k LOC)as[NP[NM[NY OD]]].
 assert(FRESH:~Mem.valid_block original(target_block k bo bd)).
 { intro VB;destruct k;cbn[target_block]in VB;eapply(local_fresh _ _ _ _ _ _ _ _ _ _ _ LOC);[exact VB| |exact VB|];[exact(local_output _ _ _ _ _ _ _ _ _ _ _ LOC)|exact(local_delta _ _ _ _ _ _ _ _ _ _ _ LOC)]. }
 exists mf;split;[exact ST|constructor].
 - eapply locals_after_store;eauto.
 - eapply pid_after_other_store with(q:=target_block k bo bd);[exact MEM|intro EQ;apply FRESH;rewrite EQ;exact ORIGIN|exact ST].
 - eapply frame_fresh_store;eauto.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply VALID;exact VB].
 - exact ORIGIN.
 - destruct k;cbn[write_output target_block MaybeLoad]in *.
   + erewrite Mem.load_store_same by exact ST;reflexivity.
   + destruct out;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;exact OD));exact O.
 - destruct k;cbn[write_delta target_block MaybeLoad]in *.
   + destruct d;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact D.
   + erewrite Mem.load_store_same by exact ST;reflexivity.
 - exact FILTER.
Qed.

Theorem object_assignment_total:forall original e m bp bm byaw bo bd b p y s out d j v rhs Q k,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j v)out d->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(pid_field j)rhs tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v rhs Q k C J DIRTY SIMPLE TYPE VALUE END.
 destruct(live_object_store original e m bp bm byaw bo bd b p y s out d j v C ltac:(lia)DIRTY)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pid_field_lvalue;eauto using local_pid,local_pid_load|exact VALUE| |eapply pid_field_end;eauto;lia].
   rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact STORE.
 - apply END;exact NEW.
Qed.

Theorem local_assignment_total:forall original e m bp bm byaw bo bd b p y s out d target v rhs Q k,
 Live original e m bp bm byaw bo bd b p y s out d->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target v out)(write_delta target v d)->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target v rhs Q k C SIMPLE TYPE VALUE END.
 destruct(live_local_store original e m bp bm byaw bo bd b p y s out d target v C)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply local_target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - apply END;exact NEW.
Qed.

Theorem object_assignop_total:forall original e m bp bm byaw bo bd b p y s out d j v z rhs op Q k,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 sem_binary_operation FiveCrazyfliePID.Execution.ge op(Vsingle(s j))tfloat(Vsingle v)tfloat m=Some(Vsingle z)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j z)out d->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassignop op(pid_field j)rhs tfloat tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j v z rhs op Q k C J DIRTY SIMPLE TYPE VALUE OP END.
 destruct(live_object_store original e m bp bm byaw bo bd b p y s out d j z C ltac:(lia)DIRTY)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle z)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assignop_float_eval;[reflexivity|exact TYPE|eapply pid_field_lvalue;eauto using local_pid,local_pid_load|exact VALUE| |exact OP| |eapply pid_field_end;eauto;lia].
   + rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact(pid_load _ _ _ _ MEM j ltac:(lia)).
   + rewrite(pid_field_pointer _ _ _ _ j MEM ltac:(lia));exact STORE.
 - apply END;exact NEW.
Qed.

Theorem local_assignop_total:forall original e m bp bm byaw bo bd b p y s out d target old v z rhs op Q k,
 Live original e m bp bm byaw bo bd b p y s out d->Mem.load Mfloat32 m(target_block target bo bd)0=Some(Vsingle old)->
 simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 sem_binary_operation FiveCrazyfliePID.Execution.ge op(Vsingle old)tfloat(Vsingle v)tfloat m=Some(Vsingle z)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target z out)(write_delta target z d)->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassignop op(Evar(target_id target)tfloat)rhs tfloat tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target old v z rhs op Q k C LOAD SIMPLE TYPE VALUE OP END.
 destruct(live_local_store original e m bp bm byaw bo bd b p y s out d target z C)as[mf[STORE NEW]].
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle z)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assignop_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply local_target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact LOAD|exact OP|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - apply END;exact NEW.
Qed.

Theorem object_call_total:forall original e m bp bm byaw bo bd b p y s out d j a1 a2 a3 v1 v2 v3 Q k,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->In(float_offset j)dirty->
 simple a1=true->simple a2=true->simple a3=true->typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a3=Some(Vsingle v3)->
 finite32 v1->finite32 v2->finite32 v3->
 (forall mf,Live original e mf bp bm byaw bo bd b p y(put s j(constrained v1 v2 v3))out d->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(pid_field j)(constrain_call a1 a2 a3)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j a1 a2 a3 v1 v2 v3 Q k C J DIRTY S1 S2 S3 T1 T2 T3 V1 V2 V3 F1 F2 F3 END.
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 pose proof(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC)as LOOK;pose proof(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC)as LOAD.
 apply Control.do_total;eapply assignment_call_prefix_total with(Slot:=field_slot bp b p j)(b:=b)(p:=Ptrofs.add p(Ptrofs.repr(float_offset j)))
 (fd:=Internal FiveCrazyfliePID.Source.f_constrain)(args:=[Vsingle v1;Vsingle v2;Vsingle v3])(res:=constrained v1 v2 v3).
 - eapply field_slot_data;eauto.
 - intros;eapply field_slot_lred;eauto.
 - intros;eapply field_slot_rred;eauto.
 - exists(pid_field j),(constrain_call a1 a2 a3);split;[reflexivity|split].
   + exists PtrName;reflexivity.
   + eapply constrain_pure_call;eauto using local_constrain.
 - eapply pid_field_end;eauto;lia.
 - intros base BASE CONT;eapply constrain_total_cont;eauto.
 - intros mf FRAME;pose proof(live_after_old _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C FRAME)as CURRENT.
   destruct(live_object_store original e mf bp bm byaw bo bd b p y s out d j(constrained v1 v2 v3)CURRENT ltac:(lia)DIRTY)as[ms[STORE NEW]].
   exists ms;split;[rewrite(pid_field_pointer _ _ _ _ j(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ CURRENT)ltac:(lia));exact STORE|apply END;exact NEW].
Qed.

Theorem local_call_total:forall original e m bp bm byaw bo bd b p y s out d target a1 a2 a3 v1 v2 v3 Q k,
 Live original e m bp bm byaw bo bd b p y s out d->
 simple a1=true->simple a2=true->simple a3=true->typeof a1=tfloat->typeof a2=tfloat->typeof a3=tfloat->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a1=Some(Vsingle v1)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a2=Some(Vsingle v2)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a3=Some(Vsingle v3)->
 finite32 v1->finite32 v2->finite32 v3->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s(write_output target(constrained v1 v2 v3)out)(write_delta target(constrained v1 v2 v3)d)->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sdo(Eassign(Evar(target_id target)tfloat)(constrain_call a1 a2 a3)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d target a1 a2 a3 v1 v2 v3 Q k C S1 S2 S3 T1 T2 T3 V1 V2 V3 F1 F2 F3 END.
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 pose proof(local_target_lookup _ _ _ _ _ _ _ _ _ _ _ target LOC)as LOOK.
 apply Control.do_total;eapply assignment_call_prefix_total with(Slot:=local_slot(target_id target)(target_block target bo bd))(b:=target_block target bo bd)(p:=Ptrofs.zero)
 (fd:=Internal FiveCrazyfliePID.Source.f_constrain)(args:=[Vsingle v1;Vsingle v2;Vsingle v3])(res:=constrained v1 v2 v3).
 - eapply local_slot_data;eauto.
 - intros;eapply local_slot_lred;eauto.
 - intros;eapply local_slot_rred;eauto.
 - exists(Evar(target_id target)tfloat),(constrain_call a1 a2 a3);split;[reflexivity|split].
   + left;reflexivity.
   + eapply constrain_pure_call;eauto using local_constrain.
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - intros base BASE CONT;eapply constrain_total_cont;eauto.
 - intros mf FRAME;pose proof(live_after_old _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C FRAME)as CURRENT.
   destruct(live_local_store original e mf bp bm byaw bo bd b p y s out d target(constrained v1 v2 v3)CURRENT)as[ms[STORE NEW]].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact STORE|apply END;exact NEW].
Qed.

Theorem field_nan_total:forall f e m k bp b p s Q,
 e!FiveCrazyfliePID.Source._pid=Some(bp,pid_pointer_type)->e!FiveCrazyfliePID.Source.___FLOAT_BITS=None->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->
 (forall mf,OldFrame m mf->Total.total FiveCrazyfliePID.Execution.ge Q(ExprState f(Eval(nan_value(s 4%nat))tint)k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(ExprState f(field_nan_test 4%nat)k e m).
Proof.
 intros f e m k bp b p s Q LOOK GLOBAL PD MEM END.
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
 let rec dag frame :=first[
 solve[apply END;exact frame]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal FiveCrazyfliePID.Source.f___FLOAT_BITS)[Vsingle ?xx]?base ?cur)=>
 eapply bits_total_cont;[exact I|];let mf:=fresh "mf"in let F:=fresh "BITFRAME"in intros mf F;
 let M:=fresh "MEM"in pose proof(pid_after_old _ _ _ _ _ MEM F)as M;
 let P:=fresh "PD"in assert(P:Mem.load Mptr mf bp 0=Some(Vptr b p))by(rewrite(old_load _ _ F Mptr bp 0(from_load_valid _ _ _ _ _ PD));exact PD);
 clear PD MEM PTR OBJ ARG;rename M into MEM;rename P into PD;
 pose proof(pointer_deref mf bp b p PD)as PTR;change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet pid_pointer_type mf bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p))in PTR;
 pose proof(object_deref mf b p)as OBJ;change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet pid_type mf b p Full=Some(Control.quiet,E0,Vptr b p))in OBJ;
 assert(ARG:Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet tfloat mf b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))by
 (change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge PureDenotation.quiet_world tfloat mf b(Ptrofs.add p(Ptrofs.repr(float_offset 4%nat)))Full=Some(PureDenotation.quiet_world,E0,Vsingle(s 4%nat)));
 apply float_deref_at;[rewrite(pid_field_pointer _ _ _ _ 4%nat MEM ltac:(lia));exact(pid_load _ _ _ _ MEM 4%nat ltac:(lia))|eapply pid_field_end;eauto;lia]);
 change(Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge Control.quiet tfloat mf b(Ptrofs.add p(Ptrofs.repr 16))Full=Some(Control.quiet,E0,Vsingle(s 4%nat)))in ARG;
 let NEW:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame F)as NEW;dag NEW end|
 eapply quiet_successors_total;[reflexivity|reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]]in dag FRAME.
Qed.

Theorem live_finish:forall original e m bp bm byaw bo bd b p y s out d,
 Live original e m bp bm byaw bo bd b p y s out d->exists mf,
 Mem.free_list m(blocks_of_env FiveCrazyfliePID.Execution.ge e)=Some mf/\PidMemory mf b p s/\Frame original mf b p dirty/\
 (forall bb,Mem.valid_block original bb->Mem.valid_block mf bb).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d C.
 destruct C as[LOC MEM FRAME VALID ORIGIN O D FILTER].
 pose proof(local_separated _ _ _ _ _ _ _ _ _ _ _ LOC)as SEP.
 pose proof(local_free _ _ _ _ _ _ _ _ _ _ _ LOC)as FREE.
 pose proof(local_fresh _ _ _ _ _ _ _ _ _ _ _ LOC)as FRESH.
 destruct(free_environment FiveCrazyfliePID.Execution.ge e m SEP FREE)as[mf[FM[LOAD ACCESS]]].
 exists mf;split;[exact FM|split;[constructor|split]].
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;rewrite(LOAD Mfloat32 b(base p+float_offset j)(FRESH b ORIGIN));exact(pid_load _ _ _ _ MEM j J).
 - intros j J;apply ACCESS;[exact(FRESH b ORIGIN)|exact(pid_write _ _ _ _ MEM j J)].
 - rewrite(LOAD Mbool b(base p+92)(FRESH b ORIGIN));exact(pid_enable _ _ _ _ MEM).
 - apply ACCESS;[exact(FRESH b ORIGIN)|exact(pid_enable_write _ _ _ _ MEM)].
 - intros bb z VB OUT;erewrite free_environment_bytes_frame by(exact FM||exact(FRESH bb VB));apply FRAME;assumption.
 - intros bb VB;eapply free_list_valid;[exact FM|apply VALID;exact VB].
Qed.

Theorem live_return_total:forall original e m bp bm byaw bo bd b p y s v d Q,
 Live original e m bp bm byaw bo bd b p y s(Some v)d->
 (forall mf,PidMemory mf b p s->Frame original mf b p dirty->(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)->Total.total FiveCrazyfliePID.Execution.ge Q(Returnstate(Vsingle v)Kstop mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sreturn(Some(local_float FiveCrazyfliePID.Source._output)))Kstop e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s v d Q C END.
 destruct(live_finish _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as[mf[FREE[MEM[FRAME VALID]]]].
 eapply Control.return_pure_total with(v:=Vsingle v)(res:=Vsingle v)(mf:=mf).
 - reflexivity.
 - change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float FiveCrazyfliePID.Source._output)=Some(Vsingle v)).
   eapply local_float_value;[exact(local_output _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)].
 - reflexivity.
 - exact FREE.
 - apply END;assumption.
Qed.
Fixpoint tail_at(n:nat)(st:statement):statement:=match n with O=>st|S k=>match st with Ssequence _ rest=>tail_at k rest|_=>st end end.

Theorem yaw_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate no k e m)->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse yaw_read yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q C END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply Control.if_pure_total with(v:=Vint Int.zero)(choice:=false);[reflexivity| |reflexivity|exact END].
 change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m yaw_read=Some(Vint Int.zero));unfold yaw_read;eapply local_yaw_value;eauto using local_yaw,local_yaw_load.
Qed.

Theorem enable_true_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate yes k e m)->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse enable_read yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q C END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply Control.if_pure_total with(v:=Vint Int.one)(choice:=true);[reflexivity| |reflexivity|exact END].
 change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m enable_read=Some(Vint Int.one));eapply enable_read_value;eauto using local_pid,local_pid_load,live_object.
Qed.

Theorem limit_true_total:forall original e m bp bm byaw bo bd b p y s out d j L yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->(j<16)%nat->s j=L->
 sem_binary_operation FiveCrazyfliePID.Execution.ge One(Vsingle L)tfloat(Vint Int.zero)tint m=Some(Vint Int.one)->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate yes k e m)->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse(limit_guard j)yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d j L yes no k Q C J VALUE SEM END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 eapply Control.if_pure_total with(v:=Vint Int.one)(choice:=true);[reflexivity| |reflexivity|exact END].
 change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(limit_guard j)=Some(Vint Int.one));unfold limit_guard.
 eapply pure_binary_eval;[reflexivity|reflexivity| |reflexivity|exact SEM].
 rewrite <-VALUE;eapply field_read_value;eauto using local_pid,local_pid_load,live_object.
Qed.

Theorem field_nan_false_total:forall original e m bp bm byaw bo bd b p y s out d yes no k Q,
 Live original e m bp bm byaw bo bd b p y s out d->finite32(s 4%nat)->
 (forall mf,Live original e mf bp bm byaw bo bd b p y s out d->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate no k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_pidUpdate(Sifthenelse(field_nan_test 4%nat)yes no)k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d yes no k Q C FIN END;
 pose proof(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC.
 apply Control.if_start_total;eapply field_nan_total.
 - exact(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(local_bits _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC).
 - exact(live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C).
 - intros mf FRAME;rewrite(finite_nan_guard _ FIN);eapply Control.if_value_total with(choice:=false);[reflexivity|apply END;eapply live_after_old;eauto].
Qed.
