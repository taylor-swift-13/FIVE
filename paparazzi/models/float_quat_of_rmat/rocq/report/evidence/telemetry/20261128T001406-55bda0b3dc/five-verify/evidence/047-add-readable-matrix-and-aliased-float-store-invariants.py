
from pathlib import Path
d=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
(d/'Matrix.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval.
From FiveQuatOfRmatProof Require Import QuatMemory.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition mtype:=Tstruct QS._FloatRMat noattr.
Definition mptr:=tptr mtype.
Definition mread:=Evalof(Evar QS._rm mptr)mptr.
Definition mfield:=Efield(Evalof(Ederef mread mtype)mtype)QS._m(tarray tfloat 9).
Definition marray:=Evalof mfield(tarray tfloat 9).
Definition index(i:nat):=Ebinop Oadd
 (Ebinop Omul(Eval(Vint(Int.repr(Z.of_nat(Nat.div i 3))))tint)(Eval(Vint(Int.repr 3))tint)tint)
 (Eval(Vint(Int.repr(Z.of_nat(Nat.modulo i 3))))tint)tint.
Definition cell(i:nat):=Ederef(Ebinop Oadd marray(index i)(tptr tfloat))tfloat.
Record MMemory(m:mem)(b:block)(p:ptrofs):Prop:={
 m_bound:base p+36<=Ptrofs.modulus;
 m_read:forall i,(i<9)%nat->exists x,Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)
}.
Lemma m_after_frame:forall m mf b p,Frame m mf->MMemory m b p->MMemory mf b p.
Proof.
 intros m mf b p F M;constructor;[exact(m_bound _ _ _ M)|].
 intros i I;destruct(m_read _ _ _ M i I)as[x LD];exists x;rewrite(frame_load _ _ F);[exact LD|eapply Mem.load_valid_access;exact LD].
Qed.
Lemma m_any_single_store:forall m mf rb rp wb z x,
 MMemory m rb rp->Mem.valid_access m Mfloat32 wb z Writable->
 Mem.store Mfloat32 m wb z(Vsingle x)=Some mf->MMemory mf rb rp.
Proof.
 intros m mf rb rp wb z x MM VA ST;constructor;[exact(m_bound _ _ _ MM)|].
 intros i I;destruct(m_read _ _ _ MM i I)as[y LD].
 destruct(peq rb wb)as[EQ|NE].
 - subst wb;destruct(Z.eq_dec(offset rp i)z)as[EQ|NE].
   + exists x;rewrite EQ;erewrite Mem.load_store_same by exact ST;reflexivity.
   + exists y;erewrite Mem.load_store_other;[exact LD|exact ST|right].
     pose proof(proj2(Mem.load_valid_access _ _ _ _ _ LD))as A.
     pose proof(proj2 VA)as B;destruct A as[k A];destruct B as[l B];cbn[align_chunk size_chunk]in *;lia.
 - exists y;erewrite Mem.load_store_other;[exact LD|exact ST|left;exact NE].
Qed.
Lemma matrix_unsigned:forall p i,(i<9)%nat->base p+36<=Ptrofs.modulus->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)))=offset p i.
Proof.
 intros p i I B;assert(K:0<=4*Z.of_nat i<=32)by lia.
 assert(U:Ptrofs.unsigned(Ptrofs.repr(4*Z.of_nat i))=4*Z.of_nat i).
 { apply Ptrofs.unsigned_repr;change(0<=4*Z.of_nat i<=18446744073709551615);lia. }
 unfold Ptrofs.add,offset,base;rewrite U;apply Ptrofs.unsigned_repr.
 unfold base in B;change(Ptrofs.unsigned p+36<=18446744073709551616)in B.
 pose proof(Ptrofs.unsigned_range p)as P;change(0<=Ptrofs.unsigned p<18446744073709551616)in P.
 change(0<=Ptrofs.unsigned p+4*Z.of_nat i<=18446744073709551615);lia.
Qed.
Lemma matrix_pointer_read:forall e m bp b p,
 e!QS._rm=Some(bp,mptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 pure_rval QE.ge e m mread=Some(Vptr b p).
Proof. intros;eapply LocalMemory.read_scalar_local with(b:=bp)(ch:=Mint64);eauto;reflexivity. Qed.
Lemma matrix_field_location:forall e m bp b p,
 e!QS._rm=Some(bp,mptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 pure_lval QE.ge e m mfield=Some(b,p,Full).
Proof.
 intros e m bp b p LOOK LOAD.
 assert(P:pure_rval QE.ge e m mread=Some(Vptr b p))by(eapply matrix_pointer_read;eauto).
 assert(D:Cexec.do_deref_loc QE.ge PureEval.quiet_world mtype m b p Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[apply deref_loc_copy;reflexivity|constructor]. }
 unfold mfield;cbn[pure_lval pure_rval];fold(pure_rval QE.ge e m).
 rewrite P;cbn[typeof];repeat rewrite dec_eq_true;rewrite D.
 change(Some(b,Ptrofs.add p Ptrofs.zero,Full)=Some(b,p,Full)).
 rewrite Ptrofs.add_zero;reflexivity.
Qed.
Lemma matrix_array_value:forall e m bp b p,
 e!QS._rm=Some(bp,mptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 pure_rval QE.ge e m marray=Some(Vptr b p).
Proof.
 intros e m bp b p LOOK LOAD;unfold marray.
 change((match pure_lval QE.ge e m mfield with Some(b,ofs,bf)=>
 match Cexec.do_deref_loc QE.ge PureEval.quiet_world(tarray tfloat 9)m b ofs bf with
 |Some(_,_,v)=>Some v|None=>None end|None=>None end)=Some(Vptr b p)).
 rewrite(matrix_field_location _ _ _ _ _ LOOK LOAD);reflexivity.
Qed.
Lemma matrix_cell_location:forall e m bp b p i,
 e!QS._rm=Some(bp,mptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->(i<9)%nat->
 pure_lval QE.ge e m(cell i)=Some(b,Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)),Full).
Proof.
 intros e m bp b p i LOOK LOAD I.
 unfold cell;cbn[pure_lval pure_rval];fold(pure_rval QE.ge e m).
 rewrite(matrix_array_value _ _ _ _ _ LOOK LOAD).
 destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;reflexivity.
Qed.
Lemma matrix_read:forall e m bp b p i x,
 e!QS._rm=Some(bp,mptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 (i<9)%nat->base p+36<=Ptrofs.modulus->
 Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)->
 pure_rval QE.ge e m(Evalof(cell i)tfloat)=Some(Vsingle x).
Proof.
 intros e m bp b p i x LOOK PTR I BOUND LOAD.
 eapply LocalMemory.read_location_rvalue with(ch:=Mfloat32)(b:=b)(ofs:=Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)));try reflexivity.
 - eapply matrix_cell_location;eauto.
 - unfold Mem.loadv;rewrite matrix_unsigned by assumption.
   rewrite zle_true;[exact LOAD|].
   cbn[size_chunk];unfold offset;pose proof(Ptrofs.unsigned_range p);lia.
Qed.
""")
