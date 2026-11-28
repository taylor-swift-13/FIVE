From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval.
From FiveQuatLagrangeProof Require Import QuatMemory.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatLagrange.Source.
Module QE:=FiveQuatLagrange.Execution.
Definition rtype:=Tstruct QS._FloatRates noattr.
Definition rptr:=tptr rtype.
Definition wread:=Evalof(Evar QS._r rptr)rptr.
Definition rate_id(i:nat):ident:=match i with 0%nat=>QS._p|1%nat=>QS._q|_=>QS._r end.
Definition rate_field(i:nat):=Efield(Evalof(Ederef wread rtype)rtype)(rate_id i)tfloat.
Record RMemory(m:mem)(b:block)(p:ptrofs):Prop:={
 r_bound:base p+12<=Ptrofs.modulus;
 r_read:forall i,(i<3)%nat->exists x,Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)
}.
Lemma r_after_frame:forall m mf b p,Frame m mf->RMemory m b p->RMemory mf b p.
Proof.
 intros m mf b p F R;constructor;[exact(r_bound _ _ _ R)|].
 intros i I;destruct(r_read _ _ _ R i I)as[x LD];exists x;rewrite(frame_load _ _ F);[exact LD|eapply Mem.load_valid_access;exact LD].
Qed.
Lemma rates_unsigned:forall p i,(i<3)%nat->base p+12<=Ptrofs.modulus->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)))=offset p i.
Proof.
 intros p i I B.
 assert(K:0<=4*Z.of_nat i<=8)by lia.
 assert(U:Ptrofs.unsigned(Ptrofs.repr(4*Z.of_nat i))=4*Z.of_nat i).
 { apply Ptrofs.unsigned_repr;change(0<=4*Z.of_nat i<=18446744073709551615);lia. }
 unfold Ptrofs.add,offset,base;rewrite U;apply Ptrofs.unsigned_repr.
 unfold base in B;change(Ptrofs.unsigned p+12<=18446744073709551616)in B.
 pose proof(Ptrofs.unsigned_range p)as P;change(0<=Ptrofs.unsigned p<18446744073709551616)in P.
 change(0<=Ptrofs.unsigned p+4*Z.of_nat i<=18446744073709551615);lia.
Qed.
Lemma rates_pointer_read:forall e m bp b p,
 e!QS._r=Some(bp,rptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 PureEval.pure_rval QE.ge e m wread=Some(Vptr b p).
Proof.
 intros;eapply LocalMemory.read_scalar_local with(b:=bp)(ch:=Mint64);eauto;reflexivity.
Qed.
Lemma rates_location:forall e m bp b p i,
 e!QS._r=Some(bp,rptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->(i<3)%nat->
 PureEval.pure_lval QE.ge e m(rate_field i)=Some(b,Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)),Full).
Proof.
 intros e m bp b p i LOOK LOAD I.
 assert(P:PureEval.pure_rval QE.ge e m wread=Some(Vptr b p))by(eapply rates_pointer_read;eauto).
 assert(D:Cexec.do_deref_loc QE.ge PureEval.quiet_world rtype m b p Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[apply deref_loc_copy;reflexivity|constructor]. }
 assert(DP:Cexec.do_deref_loc QE.ge PureEval.quiet_world rptr m bp Ptrofs.zero Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[|constructor].
   eapply deref_loc_value with(chunk:=Mint64);[reflexivity|reflexivity|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero.
   rewrite zle_true;[exact LOAD|change(8<=18446744073709551616);lia]. }
 unfold rate_field;cbn[PureEval.pure_lval PureEval.pure_rval].
 fold (PureEval.pure_rval QE.ge e m).
 rewrite P;cbn[typeof];repeat rewrite dec_eq_true;rewrite D.
 destruct i as[|[|[|[|i]]]];try lia;reflexivity.
Qed.
Lemma rates_read:forall e m bp b p i x,
 e!QS._r=Some(bp,rptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 (i<3)%nat->base p+12<=Ptrofs.modulus->
 Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)->
 PureEval.pure_rval QE.ge e m(Evalof(rate_field i)tfloat)=Some(Vsingle x).
Proof.
 intros e m bp b p i x LOOK PTR I BOUND LOAD.
 eapply LocalMemory.read_location_rvalue with(ch:=Mfloat32)(b:=b)(ofs:=Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)));try reflexivity.
 - eapply rates_location;eauto.
 - unfold Mem.loadv;rewrite rates_unsigned by assumption.
   rewrite zle_true;[exact LOAD|].
   cbn[size_chunk];unfold offset;destruct i as[|[|[|[|i]]]];cbn in *;try lia.
Qed.

Lemma r_any_single_store:forall m mf rb rp wb z x,
 RMemory m rb rp->Mem.valid_access m Mfloat32 wb z Writable->
 Mem.store Mfloat32 m wb z(Vsingle x)=Some mf->RMemory mf rb rp.
Proof.
 intros m mf rb rp wb z x RM VA ST;constructor;[exact(r_bound _ _ _ RM)|].
 intros i I;destruct(r_read _ _ _ RM i I)as[y LD].
 destruct(peq rb wb)as[EQ|NE].
 - subst wb;destruct(Z.eq_dec(offset rp i)z)as[EQ|NE].
   + exists x;rewrite EQ;erewrite Mem.load_store_same by exact ST;reflexivity.
   + exists y;erewrite Mem.load_store_other;[exact LD|exact ST|right].
     pose proof(proj2(Mem.load_valid_access _ _ _ _ _ LD))as A.
     pose proof(proj2 VA)as B;destruct A as[k A];destruct B as[l B];cbn[align_chunk size_chunk]in *;lia.
 - exists y;erewrite Mem.load_store_other;[exact LD|exact ST|left;exact NE].
Qed.
