From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FivePIDSupport Require Import Contract Bits.
From FiveGuidanceAllOrder Require Import PureDenotation.
From PprzTrigRelationSupport Require Import PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Definition put(s:Snapshot)(j:nat)(v:float32):Snapshot:=fun k=>if Nat.eq_dec k j then v else s k.
Lemma pid_valid:forall m b p s,PidMemory m b p s->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply pid_write;eauto;lia|constructor]. Qed.
Lemma pid_field_pointer:forall m b p s j,PidMemory m b p s->(j<23)%nat->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))=base p+float_offset j.
Proof.
 intros m b p s j MEM J;destruct(pid_offset _ _ _ _ MEM)as[LO HI].
 assert(OFF:0<=float_offset j<=88)by(unfold float_offset;lia).
 rewrite Ptrofs.add_unsigned.
 rewrite(Ptrofs.unsigned_repr(float_offset j)ltac:(change(0<=float_offset j<=18446744073709551615);lia)).
 apply Ptrofs.unsigned_repr;unfold base in *;lia.
Qed.
Theorem pid_store:forall m b p s j v,(j<23)%nat->PidMemory m b p s->exists mf,
 Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf/\PidMemory mf b p(put s j v).
Proof.
 intros m b p s j v J MEM.
 destruct(Mem.valid_access_store m Mfloat32 b(base p+float_offset j)(Vsingle v)(pid_write _ _ _ _ MEM j J))as[mf ST].
 exists mf;split;[exact ST|constructor].
 - exact(pid_offset _ _ _ _ MEM).
 - intros k K;unfold put;destruct(Nat.eq_dec k j)as[EQ|NE];[subst k;erewrite Mem.load_store_same by exact ST;reflexivity|].
   erewrite Mem.load_store_other by(exact ST||(right;unfold float_offset;cbn[size_chunk];lia)).
   eapply pid_load;eauto.
 - intros k K;eapply Mem.store_valid_access_1;[exact ST|eapply pid_write;eauto].
 - erewrite Mem.load_store_other by(exact ST||(right;right;unfold float_offset;cbn[size_chunk];lia));eapply pid_enable;exact MEM.
 - eapply Mem.store_valid_access_1;[exact ST|eapply pid_enable_write;exact MEM].
Qed.
Lemma frame_refl:forall m b p offsets,Frame m m b p offsets.
Proof. intros;red;auto. Qed.
Lemma frame_store:forall original m mf b p offsets j v,
 Frame original m b p offsets->In(float_offset j)offsets->
 Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf->Frame original mf b p offsets.
Proof.
 intros original m mf b p offsets j v OLD J ST bb z VB OUT.
 erewrite Mem.loadbytes_store_other by(exact ST||
 (destruct OUT as[NE|NO];[left;exact NE|];right;right;cbn[size_chunk];
 destruct(Z_le_gt_dec(z+1)(base p+float_offset j));[left;assumption|right];
 assert(~(float_offset j<=z-base p<float_offset j+4))by(intro R;apply NO;exists(float_offset j);auto);lia)).
 apply OLD;assumption.
Qed.
Lemma frame_after_old:forall original m mf b p offsets,
 Frame original m b p offsets->(forall bb,Mem.valid_block original bb->Mem.valid_block m bb)->OldFrame m mf->Frame original mf b p offsets.
Proof. intros original m mf b p offsets F V OLD bb z VB OUT;rewrite(old_bytes _ _ OLD bb z 1(V bb VB));apply F;assumption. Qed.
Definition pid_type:=Tstruct Source.__98 noattr.
Definition pid_pointer_type:=tptr pid_type.
Definition pid_pointer:expr:=Evalof(Evar Source._pid pid_pointer_type)pid_pointer_type.
Definition pid_object:expr:=Evalof(Ederef pid_pointer pid_type)pid_type.
Definition field_ids:list ident:=[Source._desired;Source._error;Source._prevMeasured;Source._integ;Source._deriv;
 Source._kp;Source._ki;Source._kd;Source._kff;Source._outP;Source._outI;Source._outD;Source._outFF;Source._iLimit;Source._outputLimit;Source._dt].
Definition pid_field(j:nat):expr:=Efield pid_object(nth j field_ids Source._desired)tfloat.
Lemma pid_composite:exists co,
 (genv_cenv Execution.ge)!Source.__98=Some co /\
 forall j,(j<16)%nat->field_offset Execution.ge(nth j field_ids Source._desired)(co_members co)=OK(float_offset j,Full).
Proof.
 eexists;split;[vm_compute;reflexivity|].
 intros j J;do 16(destruct j as[|j];[vm_compute;reflexivity|]);lia.
Qed.
Lemma pointer_deref:forall m bp b p,
 Mem.load Mptr m bp 0=Some(Vptr b p)->
 Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world pid_pointer_type m bp Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,Vptr b p).
Proof.
 intros;cbv[Cexec.do_deref_loc pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);exact(f_equal(fun v=>option_map(fun z=>(PureDenotation.quiet_world,E0,z))v)H).
Qed.
Lemma object_deref:forall m b p,
 Cexec.do_deref_loc Execution.ge PureDenotation.quiet_world pid_type m b p Full=Some(PureDenotation.quiet_world,E0,Vptr b p).
Proof. reflexivity. Qed.
Lemma pure_read:forall ge e m l ty b p v,
 typeof l=ty->PureDenotation.pure_lval ge e m l=Some(b,p,Full)->
 Cexec.do_deref_loc ge PureDenotation.quiet_world ty m b p Full=Some(PureDenotation.quiet_world,E0,v)->
 PureDenotation.pure_rval ge e m(Evalof l ty)=Some v.
Proof. intros;change((if type_eq ty(typeof l)then match PureDenotation.pure_lval ge e m l with Some(bb,pp,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world ty m bb pp bf with Some(_,_,vv)=>Some vv|None=>None end|None=>None end else None)=Some v);rewrite H,dec_eq_true,H0,H1;reflexivity. Qed.
Lemma pure_var:forall ge e m id ty b,e!id=Some(b,ty)->PureDenotation.pure_lval ge e m(Evar id ty)=Some(b,Ptrofs.zero,Full).
Proof. intros;cbn[PureDenotation.pure_lval];rewrite H,dec_eq_true;reflexivity. Qed.
Lemma pid_pointer_value:forall e m bp b p,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval Execution.ge e m pid_pointer=Some(Vptr b p).
Proof. intros;unfold pid_pointer;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply pointer_deref;exact H0]. Qed.
Lemma pure_deref:forall ge e m a ty b p,
 PureDenotation.pure_rval ge e m a=Some(Vptr b p)->
 PureDenotation.pure_lval ge e m(Ederef a ty)=Some(b,p,Full).
Proof. intros;change(match PureDenotation.pure_rval ge e m a with Some(Vptr bb pp)=>Some(bb,pp,Full)|_=>None end=Some(b,p,Full));rewrite H;reflexivity. Qed.
Lemma pid_object_value:forall e m bp b p,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval Execution.ge e m pid_object=Some(Vptr b p).
Proof.
 intros;unfold pid_object;eapply pure_read;[reflexivity| |apply object_deref].
 apply pure_deref;eapply pid_pointer_value;eauto.
Qed.
Lemma pure_field:forall ge e m obj id ty sid co b p off,
 PureDenotation.pure_rval ge e m obj=Some(Vptr b p)->typeof obj=Tstruct sid noattr->
 (genv_cenv ge)!sid=Some co->field_offset ge id(co_members co)=OK(off,Full)->
 PureDenotation.pure_lval ge e m(Efield obj id ty)=Some(b,Ptrofs.add p(Ptrofs.repr off),Full).
Proof. intros;cbn[PureDenotation.pure_lval];fold(PureDenotation.pure_rval ge e m obj);rewrite H,H0,H1,H2;reflexivity. Qed.
Theorem pid_field_lvalue:forall e m bp b p j,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->
 PureDenotation.pure_lval Execution.ge e m(pid_field j)=Some(b,Ptrofs.add p(Ptrofs.repr(float_offset j)),Full).
Proof.
 intros e m bp b p j LOOK LOAD J;destruct pid_composite as[co[CO OFF]].
 unfold pid_field;eapply pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|apply OFF;exact J].
Qed.
Print Assumptions pid_store.
Print Assumptions pid_field_lvalue.

Local Opaque Execution.ge.
Inductive AddressStage:=PtrName|PtrLocation|PtrValue|ObjectLocation|ObjectValue|FieldLocation.
Definition object_res(bp b:block)(p:ptrofs)(st:AddressStage):expr:=match st with
 |PtrName=>pid_object
 |PtrLocation=>Evalof(Ederef(Evalof(Eloc bp Ptrofs.zero Full pid_pointer_type)pid_pointer_type)pid_type)pid_type
 |PtrValue=>Evalof(Ederef(Eval(Vptr b p)pid_pointer_type)pid_type)pid_type
 |ObjectLocation=>Evalof(Eloc b p Full pid_type)pid_type
 |_=>Eval(Vptr b p)pid_type end.
Definition address_res(bp b:block)(p:ptrofs)(j:nat)(st:AddressStage):expr:=match st with
 |FieldLocation=>Eloc b(Ptrofs.add p(Ptrofs.repr(float_offset j)))Full tfloat
 |_=>Efield(object_res bp b p st)(nth j field_ids Source._desired)tfloat end.
Definition field_slot(bp b:block)(p:ptrofs)(j:nat)(a:expr):Prop:=exists st,a=address_res bp b p j st.
Lemma pointer_loc_value:forall e m bp b p,Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval Execution.ge e m(Evalof(Eloc bp Ptrofs.zero Full pid_pointer_type)pid_pointer_type)=Some(Vptr b p).
Proof. intros;eapply pure_read;[reflexivity|reflexivity|apply pointer_deref;exact H]. Qed.
Lemma object_res_value:forall e m bp b p st,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval Execution.ge e m(object_res bp b p st)=Some(Vptr b p).
Proof.
 intros e m bp b p st LOOK LOAD;destruct st;cbn[object_res];try reflexivity.
 - eapply pid_object_value;eauto.
 - eapply pure_read;[reflexivity| |apply object_deref].
   apply pure_deref;apply pointer_loc_value;exact LOAD.
Qed.
Theorem field_slot_data:forall e m bp b p j,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->
 forall a,field_slot bp b p j a->simple a=true/\typeof a=tfloat/\
 forall mf,OldFrame m mf->PureEval.pure_lval Execution.ge e mf a=Some(b,Ptrofs.add p(Ptrofs.repr(float_offset j)),Full).
Proof.
 intros e m bp b p j LOOK LOAD J a[st EQ];subst a;split;[destruct st;reflexivity|split;[destruct st;reflexivity|]].
 intros mf FRAME;assert(LD:Mem.load Mptr mf bp 0=Some(Vptr b p))by(rewrite(old_load _ _ FRAME Mptr bp 0 ltac:(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LOAD|constructor]));exact LOAD).
 change(PureDenotation.pure_lval Execution.ge e mf(address_res bp b p j st)=Some(b,Ptrofs.add p(Ptrofs.repr(float_offset j)),Full)).
 destruct st;cbn[address_res];try reflexivity.
 all:destruct pid_composite as[co[CO OFF]];eapply pure_field;
 [eapply object_res_value;eauto|reflexivity|exact CO|apply OFF;exact J].
Qed.
Definition address_next(st:AddressStage):AddressStage:=match st with PtrName=>PtrLocation|PtrLocation=>PtrValue|PtrValue=>ObjectLocation|ObjectLocation=>ObjectValue|_=>FieldLocation end.
Definition address_target(f:function)(e:env)(m:mem)(bp b:block)(p:ptrofs)(j:nat)(st:AddressStage):Csem.state:=
 match st with
 |FieldLocation=>ExprState f(Eval(Vptr b(Ptrofs.add p(Ptrofs.repr(float_offset j))))(tptr tfloat))Kstop e m
 |_=>ExprState f(Eaddrof(address_res bp b p j(address_next st))(tptr tfloat))Kstop e m end.
Lemma address_do_step:forall f e m bp b p j st,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->
 exists rule,Cexec.do_step Execution.ge Control.none_callback Control.none_callback Control.quiet
 (ExprState f(Eaddrof(address_res bp b p j st)(tptr tfloat))Kstop e m)=
 [TR rule E0(address_target f e m bp b p j st)].
Proof.
 intros f e m bp b p j st LOOK LOAD J;destruct pid_composite as[co[CO OFF]].
 pose proof(pointer_deref m bp b p LOAD)as PTR;pose proof(object_deref m b p)as OBJ.
 change(Cexec.do_deref_loc Execution.ge Control.quiet pid_pointer_type m bp Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b p))in PTR.
 change(Cexec.do_deref_loc Execution.ge Control.quiet pid_type m b p Full=Some(Control.quiet,E0,Vptr b p))in OBJ.
 destruct st;eexists;
 repeat(progress(cbn[address_res object_res address_next address_target pid_object pid_pointer pid_type pid_pointer_type tptr tfloat noattr
 Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd typeof];rewrite ?LOOK,?PTR,?OBJ,?CO,?(OFF j J),?dec_eq_true));reflexivity.
Qed.
Lemma field_slot_step:forall e m bp b p j a t a' mf,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->field_slot bp b p j a->
 Csem.step Execution.ge(ExprState Source.f_pidUpdate(Eaddrof a(tptr tfloat))Kstop e m)t
 (ExprState Source.f_pidUpdate(Eaddrof a'(tptr tfloat))Kstop e mf)->mf=m/\field_slot bp b p j a'.
Proof.
 intros e m bp b p j a t a' mf LOOK LOAD J[st EQ]STEP;subst a.
 destruct(address_do_step Source.f_pidUpdate e m bp b p j st LOOK LOAD J)as[rule DS].
 assert(QUIET:quiet_expr(Eaddrof(address_res bp b p j st)(tptr tfloat))=true)by(destruct st;reflexivity).
 assert(CB:callback_free_state(ExprState Source.f_pidUpdate(Eaddrof(address_res bp b p j st)(tptr tfloat))Kstop e m))by(apply quiet_no_builtin;exact QUIET).
 assert(SIL:silent_state Execution.ge(ExprState Source.f_pidUpdate(Eaddrof(address_res bp b p j st)(tptr tfloat))Kstop e m))by(apply quiet_expression_silent;exact QUIET).
 destruct(proj2(pure_do_step_exact Execution.ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL)STEP)as[r IN].
 rewrite DS in IN;cbn in IN;destruct IN as[EQ|BAD];[|contradiction].
 destruct st;cbn[address_target]in EQ;inversion EQ;subst;split;try reflexivity;unfold field_slot;
 first[solve[exists PtrLocation;reflexivity]|solve[exists PtrValue;reflexivity]|solve[exists ObjectLocation;reflexivity]|solve[exists ObjectValue;reflexivity]|solve[exists FieldLocation;reflexivity]].
Qed.
Theorem field_slot_lred:forall e m bp b p j lhs from C a a' mf,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->
 field_slot bp b p j lhs->context from LV C->from=LV->lhs=C a->lred Execution.ge e a m a' mf->mf=m/\field_slot bp b p j(C a').
Proof.
 intros e m bp b p j lhs from C a a' mf LOOK LOAD J SLOT CT KIND EQ LR;subst from lhs.
 eapply field_slot_step;eauto;left;eapply Csem.step_lred with(C:=fun x=>Eaddrof(C x)(tptr tfloat));[exact LR|constructor;exact CT].
Qed.
Theorem field_slot_rred:forall e m bp b p j lhs C a a' t mf,
 e!Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->
 field_slot bp b p j lhs->context RV LV C->lhs=C a->rred Execution.ge a m t a' mf->mf=m/\field_slot bp b p j(C a').
Proof.
 intros e m bp b p j lhs C a a' t mf LOOK LOAD J SLOT CT EQ RR;subst lhs.
 eapply field_slot_step;eauto;left;eapply Csem.step_rred with(C:=fun x=>Eaddrof(C x)(tptr tfloat));[exact RR|constructor;exact CT].
Qed.
Print Assumptions field_slot_data.
Print Assumptions field_slot_lred.
Print Assumptions field_slot_rred.
