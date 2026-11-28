From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Contract Bits Memory.
From FivePIDResetSupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Lemma reset_access:forall m b p j,ResetMemory m b p->(j<23)%nat->
 Mem.valid_access m Mfloat32 b(base p+float_offset j)Writable.
Proof. intros m b p j M J;split.
 - intros z RG;apply(reset_range _ _ _ M);unfold float_offset in *;cbn[size_chunk]in RG;lia.
 - destruct(reset_align _ _ _ M)as[k EQ];change(4|base p+float_offset j);exists(k+Z.of_nat j);unfold float_offset;lia.
Qed.
Lemma reset_valid:forall m b p,ResetMemory m b p->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply reset_access;eauto;lia|constructor]. Qed.
Lemma reset_after_store:forall m mf b p ch bb z v,ResetMemory m b p->Mem.store ch m bb z v=Some mf->ResetMemory mf b p.
Proof. intros m mf b p ch bb z v M ST;constructor;[exact(reset_offset _ _ _ M)| |exact(reset_align _ _ _ M)].
 intros q RG;eapply Mem.perm_store_1;[exact ST|apply(reset_range _ _ _ M);exact RG]. Qed.
Lemma reset_after_old:forall m mf b p,ResetMemory m b p->OldFrame m mf->ResetMemory mf b p.
Proof. intros m mf b p M F;constructor;[exact(reset_offset _ _ _ M)| |exact(reset_align _ _ _ M)].
 intros z RG;assert(VA:Mem.valid_access m Mint8unsigned b z Writable).
 { split;[intros q Q;apply(reset_range _ _ _ M);cbn[size_chunk]in Q;lia|change(1|z);exists z;lia]. }
 pose proof(old_access _ _ F Mint8unsigned b z Writable VA)as NEW;apply(proj1 NEW);cbn[size_chunk];lia. Qed.
Lemma reset_field_pointer:forall m b p j,ResetMemory m b p->(j<16)%nat->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))=base p+float_offset j.
Proof. intros m b p j M J;destruct(reset_offset _ _ _ M)as[LO HI].
 assert(OFF:0<=float_offset j<=60)by(unfold float_offset;lia).
 rewrite Ptrofs.add_unsigned;rewrite(Ptrofs.unsigned_repr(float_offset j)ltac:(change(0<=float_offset j<=18446744073709551615);lia)).
 apply Ptrofs.unsigned_repr;unfold base in *;lia. Qed.
Definition pid_type:=Tstruct RS.__95 noattr.
Definition pid_pointer_type:=tptr pid_type.
Definition pid_pointer:expr:=Evalof(Evar RS._pid pid_pointer_type)pid_pointer_type.
Definition pid_object:expr:=Evalof(Ederef pid_pointer pid_type)pid_type.
Definition field_ids:list ident:=[RS._desired;RS._error;RS._prevMeasured;RS._integ;RS._deriv;RS._kp;RS._ki;RS._kd;RS._kff;RS._outP;RS._outI;RS._outD;RS._outFF;RS._iLimit;RS._outputLimit;RS._dt].
Definition pid_field(j:nat):expr:=Efield pid_object(nth j field_ids RS._desired)tfloat.
Lemma pid_composite:exists co,(genv_cenv RE.ge)!RS.__95=Some co/\forall j,(j<16)%nat->field_offset RE.ge(nth j field_ids RS._desired)(co_members co)=OK(float_offset j,Full).
Proof. eexists;split;[vm_compute;reflexivity|intros j J;do 16(destruct j as[|j];[vm_compute;reflexivity|]);lia]. Qed.
Lemma pointer_deref:forall m bp b p,Mem.load Mptr m bp 0=Some(Vptr b p)->
 Cexec.do_deref_loc RE.ge quiet_world pid_pointer_type m bp Ptrofs.zero Full=Some(quiet_world,E0,Vptr b p).
Proof. intros;cbv[Cexec.do_deref_loc pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);exact(f_equal(fun v=>option_map(fun z=>(quiet_world,E0,z))v)H). Qed.
Lemma object_deref:forall m b p,Cexec.do_deref_loc RE.ge quiet_world pid_type m b p Full=Some(quiet_world,E0,Vptr b p).
Proof. reflexivity. Qed.
Lemma pid_pointer_value:forall e m bp b p,e!RS._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->pure_rval RE.ge e m pid_pointer=Some(Vptr b p).
Proof. intros;unfold pid_pointer;eapply FivePIDSupport.Memory.pure_read;[reflexivity|eapply FivePIDSupport.Memory.pure_var;exact H|apply pointer_deref;exact H0]. Qed.
Lemma pid_object_value:forall e m bp b p,e!RS._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->pure_rval RE.ge e m pid_object=Some(Vptr b p).
Proof. intros;unfold pid_object;eapply FivePIDSupport.Memory.pure_read;[reflexivity| |apply object_deref];apply FivePIDSupport.Memory.pure_deref;eapply pid_pointer_value;eauto. Qed.
Lemma pid_field_lvalue:forall e m bp b p j,e!RS._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<16)%nat->pure_lval RE.ge e m(pid_field j)=Some(b,Ptrofs.add p(Ptrofs.repr(float_offset j)),Full).
Proof. intros e m bp b p j L D J;destruct pid_composite as[co[CO OFF]];unfold pid_field;eapply FivePIDSupport.Memory.pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|apply OFF;exact J]. Qed.
Lemma actual_value:forall e m bx x,e!RS._actual=Some(bx,tfloat)->Mem.load Mfloat32 m bx 0=Some(Vsingle x)->pure_rval RE.ge e m(Evalof(Evar RS._actual tfloat)tfloat)=Some(Vsingle x).
Proof. intros e m bx x LOOK LD;eapply FivePIDSupport.Memory.pure_read;[reflexivity|eapply FivePIDSupport.Memory.pure_var;exact LOOK|].
 cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite LD;reflexivity. Qed.
Print Assumptions reset_access.
Print Assumptions pid_field_lvalue.
