From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveQuatNormalize Require Import Source Execution.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval.
Import ListNotations.
Local Open Scope Z_scope.
Module QS := FiveQuatNormalize.Source.
Module QE := FiveQuatNormalize.Execution.
Definition base := Ptrofs.unsigned.
Definition qtype := Tstruct QS._FloatQuat noattr.
Definition qptr := tptr qtype.
Definition offset(p:ptrofs)(i:nat) := base p + 4*Z.of_nat i.
Definition field_id(i:nat):ident := match i with 0%nat=>QS._qi|1%nat=>QS._qx|2%nat=>QS._qy|_=>QS._qz end.
Definition qread := Evalof(Evar QS._q qptr)qptr.
Definition field(i:nat) := Efield(Evalof(Ederef qread qtype)qtype)(field_id i)tfloat.
Record Frame(m mf:mem):Prop := {
 frame_access:forall ch b ofs perm,Mem.valid_access m ch b ofs perm->Mem.valid_access mf ch b ofs perm;
 frame_load:forall ch b ofs,Mem.valid_access m ch b ofs Readable->Mem.load ch mf b ofs=Mem.load ch m b ofs
}.
Lemma frame_refl:forall m,Frame m m.
Proof. intros;constructor;auto. Qed.
Lemma frame_trans:forall m ma mf,Frame m ma->Frame ma mf->Frame m mf.
Proof. intros m ma mf A B;constructor;intros;eauto using frame_access.
 rewrite(frame_load _ _ B _ _ _ (frame_access _ _ A _ _ _ _ H));eapply frame_load;eauto.
Qed.
Lemma access_valid:forall m ch b z p,Mem.valid_access m ch b z p->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact H|constructor]. Qed.
Record QMemory(m:mem)(b:block)(p:ptrofs):Prop := {
 q_bound:base p+16<=Ptrofs.modulus;
 q_write:forall i,(i<4)%nat->Mem.valid_access m Mfloat32 b(offset p i)Writable;
 q_read:forall i,(i<4)%nat->exists x,Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)
}.
Lemma q_valid:forall m b p,QMemory m b p->Mem.valid_block m b.
Proof. intros m b p M;pose proof(q_write m b p M 0%nat ltac:(lia))as W;exact(access_valid _ _ _ _ _ W). Qed.
Lemma q_after_frame:forall m mf b p,Frame m mf->QMemory m b p->QMemory mf b p.
Proof.
 intros m mf b p F M;constructor;[exact(q_bound _ _ _ M)| |].
 - intros;eapply frame_access;[exact F|eapply q_write;eauto].
 - intros i I;destruct(q_read _ _ _ M i I)as[x LD];exists x.
   rewrite(frame_load _ _ F Mfloat32 b(offset p i));[exact LD|].
   eapply Mem.valid_access_implies;[eapply q_write;eauto|constructor].
Qed.
Lemma q_after_store:forall m mf b p i x,QMemory m b p->(i<4)%nat->
 Mem.store Mfloat32 m b(offset p i)(Vsingle x)=Some mf->QMemory mf b p.
Proof.
 intros m mf b p i x M I ST;constructor;[exact(q_bound _ _ _ M)| |].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply q_write;eauto].
 - intros j J;destruct(Nat.eq_dec i j)as[EQ|NE].
   + subst j;exists x;erewrite Mem.load_store_same by exact ST;reflexivity.
   + destruct(q_read _ _ _ M j J)as[y LD];exists y.
     erewrite Mem.load_store_other;[exact LD|exact ST|].
     right;unfold offset.
     destruct i as[|[|[|[|i]]]],j as[|[|[|[|j]]]];cbn in *;try lia.
Qed.
Lemma address_unsigned:forall p i,(i<4)%nat->base p+16<=Ptrofs.modulus->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)))=offset p i.
Proof.
 intros p i I B.
 assert(K:0<=4*Z.of_nat i<=12)by lia.
 assert(U:Ptrofs.unsigned(Ptrofs.repr(4*Z.of_nat i))=4*Z.of_nat i).
 { apply Ptrofs.unsigned_repr;change(0<=4*Z.of_nat i<=18446744073709551615);lia. }
 unfold Ptrofs.add,offset,base;rewrite U;apply Ptrofs.unsigned_repr.
 unfold base in B;change(Ptrofs.unsigned p+16<=18446744073709551616)in B.
 pose proof(Ptrofs.unsigned_range p)as P;change(0<=Ptrofs.unsigned p<18446744073709551616)in P.
 change(0<=Ptrofs.unsigned p+4*Z.of_nat i<=18446744073709551615);lia.
Qed.
Lemma pointer_read:forall e m bp b p,
 e!QS._q=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 PureEval.pure_rval QE.ge e m qread=Some(Vptr b p).
Proof.
 intros;eapply LocalMemory.read_scalar_local with(b:=bp)(ch:=Mint64);eauto;reflexivity.
Qed.
Lemma field_location:forall e m bp b p i,
 e!QS._q=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->(i<4)%nat->
 PureEval.pure_lval QE.ge e m(field i)=Some(b,Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)),Full).
Proof.
 intros e m bp b p i LOOK LOAD I.
 assert(P:PureEval.pure_rval QE.ge e m qread=Some(Vptr b p))by(eapply pointer_read;eauto).
 assert(D:Cexec.do_deref_loc QE.ge PureEval.quiet_world qtype m b p Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[apply deref_loc_copy;reflexivity|constructor]. }
 assert(DP:Cexec.do_deref_loc QE.ge PureEval.quiet_world qptr m bp Ptrofs.zero Full=Some(PureEval.quiet_world,E0,Vptr b p)).
 { apply Cexec.do_deref_loc_complete;[|constructor].
   eapply deref_loc_value with(chunk:=Mint64);[reflexivity|reflexivity|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero.
   rewrite zle_true;[exact LOAD|change(8<=18446744073709551616);lia]. }
 unfold field;cbn[PureEval.pure_lval PureEval.pure_rval].
 fold (PureEval.pure_rval QE.ge e m).
 rewrite P;cbn[typeof];repeat rewrite dec_eq_true;rewrite D.
 destruct i as[|[|[|[|i]]]];try lia;reflexivity.
Qed.
Lemma field_read:forall e m bp b p i x,
 e!QS._q=Some(bp,qptr)->Mem.load Mint64 m bp 0=Some(Vptr b p)->
 (i<4)%nat->base p+16<=Ptrofs.modulus->
 Mem.load Mfloat32 m b(offset p i)=Some(Vsingle x)->
 PureEval.pure_rval QE.ge e m(Evalof(field i)tfloat)=Some(Vsingle x).
Proof.
 intros e m bp b p i x LOOK PTR I BOUND LOAD.
 eapply LocalMemory.read_location_rvalue with(ch:=Mfloat32)(b:=b)(ofs:=Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)));try reflexivity.
 - eapply field_location;eauto.
 - unfold Mem.loadv;rewrite address_unsigned by assumption.
   rewrite zle_true;[exact LOAD|].
   cbn[size_chunk];unfold offset;destruct i as[|[|[|[|i]]]];cbn in *;try lia.
Qed.
Print Assumptions field_read.
