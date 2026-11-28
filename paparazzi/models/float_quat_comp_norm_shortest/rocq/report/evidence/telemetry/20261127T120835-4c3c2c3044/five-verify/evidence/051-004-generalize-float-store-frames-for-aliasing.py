
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Frame.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Csyntax Csem Cexec.
From FiveGuidanceEntry Require Import BigstepSupport StackCleanup.
From FiveQuatCompProof Require Import QuatMemory Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QE:=FiveQuatComp.Execution.
Lemma q_any_single_store:forall m mf qb qp wb z x,
 QMemory m qb qp->Mem.valid_access m Mfloat32 wb z Writable->
 Mem.store Mfloat32 m wb z(Vsingle x)=Some mf->QMemory mf qb qp.
Proof.
 intros m mf qb qp wb z x QM VA ST;constructor;[exact(q_bound _ _ _ QM)| |].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply q_write;eauto].
 - intros i I;destruct(peq qb wb)as[EQ|NE].
   + subst wb;destruct(Z.eq_dec(offset qp i)z)as[EQ|NE].
     * exists x;rewrite EQ;erewrite Mem.load_store_same by exact ST;reflexivity.
     * destruct(q_read _ _ _ QM i I)as[y LD];exists y.
       erewrite Mem.load_store_other;[exact LD|exact ST|right].
       pose proof(proj2(q_write _ _ _ QM i I))as A.
       pose proof(proj2 VA)as B.
       destruct A as[k A];destruct B as[l B];cbn[align_chunk size_chunk]in *;lia.
   + destruct(q_read _ _ _ QM i I)as[y LD];exists y.
     erewrite Mem.load_store_other;[exact LD|exact ST|left;exact NE].
Qed.
Record Except(original:mem)(target:block)(mf:mem):Prop:={
 ex_access:forall ch b z p,Mem.valid_access original ch b z p->Mem.valid_access mf ch b z p;
 ex_load:forall ch b z,b<>target->Mem.valid_access original ch b z Readable->Mem.load ch mf b z=Mem.load ch original b z;
 ex_quat:forall b p,QMemory original b p->QMemory mf b p
}.
Lemma except_refl:forall m b,Except m b m.
Proof. intros;constructor;auto. Qed.
Lemma except_of_frame:forall m b mf,Frame m mf->Except m b mf.
Proof. intros m b mf F;constructor;intros;eauto using frame_access,frame_load,q_after_frame. Qed.
Lemma except_trans:forall m b ma mf,Except m b ma->Except ma b mf->Except m b mf.
Proof.
 intros m b ma mf A B;constructor;intros;eauto using ex_access,ex_quat.
 rewrite(ex_load _ _ _ B _ _ _ H(ex_access _ _ _ A _ _ _ _ H0));eapply ex_load;eauto.
Qed.
Lemma except_frame_right:forall m b ma mf,Except m b ma->Frame ma mf->Except m b mf.
Proof. intros;eapply except_trans;[exact H|apply except_of_frame;exact H0]. Qed.
Lemma except_store:forall m b mf z x,
 Mem.valid_access m Mfloat32 b z Writable->
 Mem.store Mfloat32 m b z(Vsingle x)=Some mf->Except m b mf.
Proof.
 intros;constructor;intros.
 - eapply Mem.store_valid_access_1;eauto.
 - erewrite Mem.load_store_other;[reflexivity|eassumption|left;assumption].
 - eapply q_any_single_store;eauto.
Qed.
Lemma except_store_trans:forall original b m mf z x,
 Except original b m->Mem.valid_access m Mfloat32 b z Writable->
 Mem.store Mfloat32 m b z(Vsingle x)=Some mf->Except original b mf.
Proof. intros;eapply except_trans;[eassumption|eapply except_store;eauto]. Qed.
Lemma frame_fresh_store:forall original m mf ch b z v,
 Frame original m->~Mem.valid_block original b->
 Mem.store ch m b z v=Some mf->Frame original mf.
Proof.
 intros original m mf ch b z v F FRESH ST;constructor;intros.
 - eapply Mem.store_valid_access_1;[exact ST|eapply frame_access;eauto].
 - erewrite Mem.load_store_other;[eapply frame_load;eauto|exact ST|left].
   intro EQ;subst b0;apply FRESH;eapply access_valid;eauto.
Qed.
Lemma locals_access:forall original e m mf vars,
 Locals original e m vars->access_preserved m mf->Locals original e mf vars.
Proof.
 intros original e m mf vars L A;constructor.
 - exact(loc_sep _ _ _ _ L).
 - intros id b ty LOOK;eapply range_perm_access_preserved;[exact A|eapply loc_free;eauto].
 - exact(loc_fresh _ _ _ _ L).
 - exact(loc_none _ _ _ _ L).
Qed.
Lemma free_except:forall original b e m vars,
 Locals original e m vars->Except original b m->
 exists mf,Mem.free_list m(blocks_of_env QE.ge e)=Some mf/\Except original b mf.
Proof.
 intros original b e m vars L F.
 destruct(free_environment QE.ge e m(loc_sep _ _ _ _ L)(loc_free _ _ _ _ L))as[mf[FREE[LOAD ACCESS]]].
 exists mf;split;[exact FREE|];constructor.
 - intros ch bb z perm VA;apply ACCESS.
   + apply(loc_fresh _ _ _ _ L bb(access_valid _ _ _ _ _ VA)).
   + exact(ex_access _ _ _ F _ _ _ _ VA).
 - intros ch bb z NE VA.
   rewrite(LOAD ch bb z(loc_fresh _ _ _ _ L bb(access_valid _ _ _ _ _ VA))).
   eapply ex_load;eauto.
 - intros bb p QM;pose proof(ex_quat _ _ _ F bb p QM)as CUR.
   assert(OUT:forall id ty,e!id=Some(bb,ty)->False).
   { apply(loc_fresh _ _ _ _ L bb(q_valid _ _ _ QM)). }
   constructor;[exact(q_bound _ _ _ CUR)| |].
   + intros i I;apply ACCESS;[exact OUT|eapply q_write;eauto].
   + intros i I;destruct(q_read _ _ _ CUR i I)as[x LD];exists x;rewrite(LOAD Mfloat32 bb(offset p i)OUT);exact LD.
Qed.
Print Assumptions q_any_single_store.
Print Assumptions free_except.
""")
