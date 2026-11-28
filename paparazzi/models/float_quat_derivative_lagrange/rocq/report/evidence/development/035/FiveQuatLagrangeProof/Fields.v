From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval Total.
From FiveQuatLagrangeProof Require Import QuatMemory Norm Atomic.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatLagrange.Source.
Module QE:=FiveQuatLagrange.Execution.
Definition readptr(id:ident):=Evalof(Evar id qptr)qptr.
Definition at_field(id:ident)(i:nat):=
 Efield(Evalof(Ederef(readptr id)qtype)qtype)(field_id i)tfloat.
Lemma ptr_read:forall id e m bp b p,
 e!id=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 PureEval.pure_rval QE.ge e m (readptr id)=Some(Vptr b p).
Proof.
 intros;eapply LocalMemory.read_scalar_local with(b:=bp)(ch:=Mint64);eauto;reflexivity.
Qed.
Lemma location:forall id e m bp b p i,
 e!id=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->(i<4)%nat->
 PureEval.pure_lval QE.ge e m(at_field id i)=Some(b,Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)),Full).
Proof.
 intros id e m bp b p i LOOK LOAD I.
 assert(P:PureEval.pure_rval QE.ge e m (readptr id)=Some(Vptr b p))by(eapply ptr_read;eauto).
 assert(D:Cexec.do_deref_loc QE.ge PureEval.quiet_world qtype m b p Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[apply deref_loc_copy;reflexivity|constructor]. }
 assert(DP:Cexec.do_deref_loc QE.ge PureEval.quiet_world qptr m bp Ptrofs.zero Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[|constructor].
   eapply deref_loc_value with(chunk:=Mint64);[reflexivity|reflexivity|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero.
   rewrite zle_true;[exact LOAD|change(8<=18446744073709551616);lia]. }
 unfold at_field;cbn[PureEval.pure_lval PureEval.pure_rval].
 fold (PureEval.pure_rval QE.ge e m).
 rewrite P;cbn[typeof];repeat rewrite dec_eq_true;rewrite D.
 destruct i as[|[|[|[|i]]]];try lia;reflexivity.
Qed.
Lemma read:forall id e m bp b p i x,
 e!id=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 (i<4)%nat->base p+16<=Ptrofs.modulus->
 Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)->
 PureEval.pure_rval QE.ge e m(Evalof(at_field id i)tfloat)=Some(Vsingle x).
Proof.
 intros id e m bp b p i x LOOK PTR I BOUND LOAD.
 eapply LocalMemory.read_location_rvalue with(ch:=Mfloat32)(b:=b)(ofs:=Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)));try reflexivity.
 - eapply location;eauto.
 - unfold Mem.loadv;rewrite address_unsigned by assumption.
   rewrite zle_true;[exact LOAD|].
   cbn[size_chunk];unfold offset;destruct i as[|[|[|[|i]]]];cbn in *;try lia.
Qed.

