From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatCompInv Require Import Source Execution.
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
