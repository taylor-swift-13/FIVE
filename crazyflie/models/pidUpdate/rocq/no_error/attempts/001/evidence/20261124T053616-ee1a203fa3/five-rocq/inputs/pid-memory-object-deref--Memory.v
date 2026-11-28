From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FivePIDSupport Require Import Contract Bits.
From FiveGuidanceAllOrder Require Import PureDenotation.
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
