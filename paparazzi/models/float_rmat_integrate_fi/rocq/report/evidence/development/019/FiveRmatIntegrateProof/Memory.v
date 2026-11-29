From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatIntegrate Require Import Source Execution.
Import ListNotations. Local Open Scope Z_scope.
Definition base:=Ptrofs.unsigned.
Definition offset(p:ptrofs)(i:nat):=base p+4*Z.of_nat i.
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

Record Outside(original current:mem)(changed:block):Prop:={
 outside_access:forall ch b z perm,Mem.valid_access original ch b z perm->Mem.valid_access current ch b z perm;
 outside_load:forall ch b z,b<>changed->Mem.valid_access original ch b z Readable->Mem.load ch current b z=Mem.load ch original b z
}.
Lemma outside_of_frame:forall m mf b,Frame m mf->Outside m mf b.
Proof. intros;constructor;intros;eauto using frame_access,frame_load. Qed.
Lemma outside_store:forall original m mf ch changed z v,
 Outside original m changed->Mem.store ch m changed z v=Some mf->Outside original mf changed.
Proof.
 intros original m mf ch changed z v F ST;constructor;intros.
 - eapply Mem.store_valid_access_1;[exact ST|eapply outside_access;eauto].
 - erewrite Mem.load_store_other;[eapply outside_load;eauto|exact ST|left;exact H].
Qed.

Lemma outside_storebytes:forall original m mf changed z bytes,
 Frame original m->Mem.storebytes m changed z bytes=Some mf->Outside original mf changed.
Proof.
 intros original m mf changed z bytes F ST;constructor;intros.
 - eapply Mem.storebytes_valid_access_1;[exact ST|eapply frame_access;eauto].
 - erewrite Mem.load_storebytes_other;[eapply frame_load;eauto|exact ST|left;exact H].
Qed.
