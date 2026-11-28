From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FivePIDSupport Require Import Contract Bits Memory.
From FiveLPSupport Require Import Contract.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FiveCrazyflieLPF2P Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Lemma lp_valid:forall m b p s,LPMemory m b p s->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply lp_write;eauto;lia|constructor]. Qed.
Lemma lp_field_pointer:forall m b p s j,LPMemory m b p s->(j<7)%nat->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))=base p+float_offset j.
Proof.
 intros m b p s j MEM J;destruct(lp_offset _ _ _ _ MEM)as[LO HI].
 assert(OFF:0<=float_offset j<=24)by(unfold float_offset;lia).
 rewrite Ptrofs.add_unsigned,(Ptrofs.unsigned_repr(float_offset j)ltac:(change(0<=float_offset j<=18446744073709551615);lia)).
 apply Ptrofs.unsigned_repr;unfold base in *;lia.
Qed.
Theorem lp_store:forall m b p s j v,(j<7)%nat->LPMemory m b p s->exists mf,
 Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf/\LPMemory mf b p(put s j v).
Proof.
 intros m b p s j v J MEM.
 destruct(Mem.valid_access_store m Mfloat32 b(base p+float_offset j)(Vsingle v)(lp_write _ _ _ _ MEM j J))as[mf ST].
 exists mf;split;[exact ST|constructor].
 - exact(lp_offset _ _ _ _ MEM).
 - intros k K;unfold put;destruct(Nat.eq_dec k j)as[EQ|NE];[subst k;erewrite Mem.load_store_same by exact ST;reflexivity|].
   erewrite Mem.load_store_other by(exact ST||(right;unfold float_offset;cbn[size_chunk];lia));eapply lp_load;eauto.
 - intros k K;eapply Mem.store_valid_access_1;[exact ST|eapply lp_write;eauto].
Qed.
Definition lp_type:=Tstruct FiveCrazyflieLPF2P.Source.__93 noattr.
Definition lp_pointer_type:=tptr lp_type.
Definition lp_pointer:expr:=Evalof(Evar FiveCrazyflieLPF2P.Source._lpfData lp_pointer_type)lp_pointer_type.
Definition lp_object:expr:=Evalof(Ederef lp_pointer lp_type)lp_type.
Definition field_ids:list ident:=[FiveCrazyflieLPF2P.Source._a1;FiveCrazyflieLPF2P.Source._a2;FiveCrazyflieLPF2P.Source._b0;FiveCrazyflieLPF2P.Source._b1;FiveCrazyflieLPF2P.Source._b2;FiveCrazyflieLPF2P.Source._delay_element_1;FiveCrazyflieLPF2P.Source._delay_element_2].
Definition lp_field(j:nat):expr:=Efield lp_object(nth j field_ids FiveCrazyflieLPF2P.Source._a1)tfloat.
Lemma lp_composite:exists co,(genv_cenv FiveCrazyflieLPF2P.Execution.ge)!FiveCrazyflieLPF2P.Source.__93=Some co/\
 forall j,(j<7)%nat->field_offset FiveCrazyflieLPF2P.Execution.ge(nth j field_ids FiveCrazyflieLPF2P.Source._a1)(co_members co)=OK(float_offset j,Full).
Proof. eexists;split;[vm_compute;reflexivity|];intros j J;do 7(destruct j as[|j];[vm_compute;reflexivity|]);lia. Qed.
Lemma pointer_deref:forall m bp b p,Mem.load Mptr m bp 0=Some(Vptr b p)->
 Cexec.do_deref_loc FiveCrazyflieLPF2P.Execution.ge PureDenotation.quiet_world lp_pointer_type m bp Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,Vptr b p).
Proof.
 intros;cbv[Cexec.do_deref_loc lp_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);exact(f_equal(fun v=>option_map(fun z=>(PureDenotation.quiet_world,E0,z))v)H).
Qed.
Lemma object_deref:forall m b p,Cexec.do_deref_loc FiveCrazyflieLPF2P.Execution.ge PureDenotation.quiet_world lp_type m b p Full=Some(PureDenotation.quiet_world,E0,Vptr b p).
Proof. reflexivity. Qed.
Lemma lp_pointer_value:forall e m bp b p,e!FiveCrazyflieLPF2P.Source._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval FiveCrazyflieLPF2P.Execution.ge e m lp_pointer=Some(Vptr b p).
Proof. intros;unfold lp_pointer;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply pointer_deref;exact H0]. Qed.
Lemma lp_object_value:forall e m bp b p,e!FiveCrazyflieLPF2P.Source._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval FiveCrazyflieLPF2P.Execution.ge e m lp_object=Some(Vptr b p).
Proof. intros;unfold lp_object;eapply pure_read;[reflexivity| |apply object_deref];apply pure_deref;eapply lp_pointer_value;eauto. Qed.
Theorem lp_field_lvalue:forall e m bp b p j,e!FiveCrazyflieLPF2P.Source._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->(j<7)%nat->
 PureDenotation.pure_lval FiveCrazyflieLPF2P.Execution.ge e m(lp_field j)=Some(b,Ptrofs.add p(Ptrofs.repr(float_offset j)),Full).
Proof. intros e m bp b p j LOOK LOAD J;destruct lp_composite as[co[CO OFF]];unfold lp_field;eapply pure_field;[eapply lp_object_value;eauto|reflexivity|exact CO|apply OFF;exact J]. Qed.
Lemma lp_after_old:forall m mf b p s,LPMemory m b p s->OldFrame m mf->LPMemory mf b p s.
Proof.
 intros m mf b p s MEM F;constructor.
 - exact(lp_offset _ _ _ _ MEM).
 - intros j J;rewrite(old_load _ _ F Mfloat32 b(base p+float_offset j)(lp_valid _ _ _ _ MEM));apply lp_load;assumption.
 - intros j J;eapply old_access;[exact F|eapply lp_write;eauto].
Qed.
Lemma lp_after_other_store:forall m mf b p s ch q ofs v,LPMemory m b p s->q<>b->Mem.store ch m q ofs v=Some mf->LPMemory mf b p s.
Proof.
 intros m mf b p s ch q ofs v MEM NE ST;constructor.
 - exact(lp_offset _ _ _ _ MEM).
 - intros j J;erewrite Mem.load_store_other by(exact ST||(left;congruence));eapply lp_load;eauto.
 - intros j J;eapply Mem.store_valid_access_1;[exact ST|eapply lp_write;eauto].
Qed.
