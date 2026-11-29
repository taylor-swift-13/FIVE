
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/State.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Definition ds:=fn_params QS.f_float_rmat_reorthogonalize++fn_vars QS.f_float_rmat_reorthogonalize.
Definition Initialized(e:env)(m:mem)(ready:list Key):Prop:=
 forall k,In k ready->exists b x,Binding e k b/\Mem.load Mfloat32 m b(key_offset k)=Some(Vsingle x).
Record Live(original:mem)(e:env)(bp mb:block)(mp:ptrofs)(m:mem)(ready:list Key):Prop:={
 lv_locals:Locals original e m ds;
 lv_look:e!QS._rm=Some(bp,mptr);
 lv_ptr:Mem.load Mint64 m bp 0=Some(Vptr mb mp);
 lv_matrix:MMemory m mb mp;
 lv_write:forall i,(i<9)%nat->Mem.valid_access m Mfloat32 mb(offset mp i)Writable;
 lv_has:forall k,Valid k->exists b,Binding e k b;
 lv_ready:Initialized e m ready;
 lv_old:Mem.valid_block original mb
}.
Arguments lv_locals {original e bp mb mp m ready} _.
Arguments lv_look {original e bp mb mp m ready} _.
Arguments lv_ptr {original e bp mb mp m ready} _.
Arguments lv_matrix {original e bp mb mp m ready} _.
Arguments lv_write {original e bp mb mp m ready} _.
Arguments lv_has {original e bp mb mp m ready} _.
Arguments lv_ready {original e bp mb mp m ready} _.
Arguments lv_old {original e bp mb mp m ready} _.
Lemma key_pointer_separate:forall e k b bp,
 env_separated e->Binding e k b->e!QS._rm=Some(bp,mptr)->bp<>b.
Proof.
 intros e k b bp SEP K PTR EQ;subst bp.
 pose proof(SEP(fst k)QS._rm b(key_type k)mptr K PTR)as ID.
 unfold Binding in K;rewrite<-ID in PTR;rewrite K in PTR;inversion PTR.
 unfold key_type in *;destruct(is_scalar(fst k));discriminate.
Qed.
Lemma live_frame:forall original e bp mb mp m mf ready,
 Live original e bp mb mp m ready->Frame m mf->Live original e bp mb mp mf ready.
Proof.
 intros original e bp mb mp m mf ready L F;constructor;eauto using lv_look,lv_has,lv_old.
 - eapply locals_frame;eauto using lv_locals.
 - rewrite(frame_load _ _ F);[exact(lv_ptr L)|eapply Mem.load_valid_access;exact(lv_ptr L)].
 - eapply m_after_frame;eauto using lv_matrix.
 - intros;eapply frame_access;[exact F|apply(lv_write L);assumption].
 - intros k IN;destruct(lv_ready L k IN)as[b[x[LOOK LOAD]]];exists b,x;split;[exact LOOK|].
   rewrite(frame_load _ _ F);[exact LOAD|eapply Mem.load_valid_access;exact LOAD].
Qed.
Lemma live_local_store:forall original e bp mb mp m mf ready k b x,
 Live original e bp mb mp m ready->Binding e k b->
 Mem.store Mfloat32 m b(key_offset k)(Vsingle x)=Some mf->
 Live original e bp mb mp mf(k::ready).
Proof.
 intros original e bp mb mp m mf ready k b x L K ST.
 assert(NP:bp<>b)by(eapply key_pointer_separate;[exact(loc_sep _ _ _ _ (lv_locals L))|exact K|exact(lv_look L)]).
 constructor;eauto using lv_look,lv_has,lv_old.
 - eapply locals_store;eauto using lv_locals.
 - erewrite Mem.load_store_other;[exact(lv_ptr L)|exact ST|left;exact NP].
 - eapply m_any_single_store;[exact(lv_matrix L)|eapply Mem.store_valid_access_3;exact ST|exact ST].
 - intros;eapply Mem.store_valid_access_1;[exact ST|apply(lv_write L);assumption].
 - intros l IN;destruct(key_eq_dec k l)as[EQ|NE].
   + subst l;exists b,x;split;[exact K|erewrite Mem.load_store_same by exact ST;reflexivity].
   + destruct IN as[EQ|IN];[congruence|].
     destruct(lv_ready L l IN)as[c[y[J LD]]];exists c,y;split;[exact J|].
     erewrite Mem.load_store_other;[exact LD|exact ST|].
     eapply key_disjoint;[exact(lv_locals L)|exact K|exact J|exact NE].
Qed.
Lemma live_matrix_store:forall original e bp mb mp m mf ready i x,
 Live original e bp mb mp m ready->(i<9)%nat->
 Mem.store Mfloat32 m mb(offset mp i)(Vsingle x)=Some mf->
 Live original e bp mb mp mf ready.
Proof.
 intros original e bp mb mp m mf ready i x L I ST.
 assert(NE:forall id b ty,e!id=Some(b,ty)->b<>mb).
 { intros id b ty LOOK EQ;subst b;exact(loc_fresh _ _ _ _ (lv_locals L)mb(lv_old L)id ty LOOK). }
 constructor;eauto using lv_look,lv_has,lv_old.
 - eapply locals_store;eauto using lv_locals.
 - erewrite Mem.load_store_other;[exact(lv_ptr L)|exact ST|left;eapply NE;exact(lv_look L)].
 - eapply m_any_single_store;[exact(lv_matrix L)|exact(lv_write L i I)|exact ST].
 - intros;eapply Mem.store_valid_access_1;[exact ST|apply(lv_write L);assumption].
 - intros k IN;destruct(lv_ready L k IN)as[b[y[K LD]]];exists b,y;split;[exact K|].
   erewrite Mem.load_store_other;[exact LD|exact ST|left;eapply NE;exact K].
Qed.
""")
