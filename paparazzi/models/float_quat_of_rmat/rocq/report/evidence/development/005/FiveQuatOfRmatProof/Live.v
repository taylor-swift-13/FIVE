From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Locals Stores.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition ds:=fn_params QS.f_float_quat_of_rmat++fn_vars QS.f_float_quat_of_rmat.
Definition scalars:list ident:=map fst(fn_vars QS.f_float_quat_of_rmat).
Definition Initialized(e:env)(m:mem)(ids:list ident):Prop:=
 forall id,In id ids->exists b x,e!id=Some(b,tfloat)/\Mem.load Mfloat32 m b 0=Some(Vsingle x).
Record Live(original:mem)(e:env)(sq sw qb:block)(qp:ptrofs)(wb:block)(wp:ptrofs)(m:mem)(ready:list ident):Prop:={
 lv_locals:Locals original e m ds;
 lv_qlook:e!QS._q=Some(sq,qptr);
 lv_wlook:e!QS._rm=Some(sw,mptr);
 lv_has:forall id,In id scalars->exists b,e!id=Some(b,tfloat);
 lv_qptr:Mem.load Mint64 m sq 0=Some(Vptr qb qp);
 lv_wptr:Mem.load Mint64 m sw 0=Some(Vptr wb wp);
 lv_qm:QMemory m qb qp;
 lv_mm:MMemory m wb wp;
 lv_ready:Initialized e m ready;
 lv_orig:Mem.valid_block original qb
}.
Arguments lv_locals {original e sq sw qb qp wb wp m ready} _.
Arguments lv_qlook {original e sq sw qb qp wb wp m ready} _.
Arguments lv_wlook {original e sq sw qb qp wb wp m ready} _.
Arguments lv_has {original e sq sw qb qp wb wp m ready} _.
Arguments lv_qptr {original e sq sw qb qp wb wp m ready} _.
Arguments lv_wptr {original e sq sw qb qp wb wp m ready} _.
Arguments lv_qm {original e sq sw qb qp wb wp m ready} _.
Arguments lv_mm {original e sq sw qb qp wb wp m ready} _.
Arguments lv_ready {original e sq sw qb qp wb wp m ready} _.
Arguments lv_orig {original e sq sw qb qp wb wp m ready} _.
Lemma local_access:forall original e m vars id b ty ch,
 Locals original e m vars->e!id=Some(b,ty)->sizeof QE.ge ty=size_chunk ch->
 Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m vars id b ty ch L LOOK SIZE;constructor;[|exists 0;lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b ty LOOK);rewrite SIZE;exact Z|constructor].
Qed.
Lemma scalar_pointer_separate:forall e id b pid bp ty,
 env_separated e->e!id=Some(b,tfloat)->e!pid=Some(bp,ty)->ty<>tfloat->b<>bp.
Proof.
 intros e id b pid bp ty SEP LOOK PTR TY EQ;subst bp.
 pose proof(SEP id pid b tfloat ty LOOK PTR)as ID;subst pid;rewrite LOOK in PTR;inversion PTR;subst;apply TY;reflexivity.
Qed.
Lemma initialized_local_store:forall e m mf ready id b x,
 env_separated e->Initialized e m ready->e!id=Some(b,tfloat)->
 Mem.store Mfloat32 m b 0(Vsingle x)=Some mf->Initialized e mf(id::ready).
Proof.
 intros e m mf ready id b x SEP INIT LOOK ST other IN.
 destruct(peq other id)as[EQ|NE].
 - subst other;exists b,x;split;[exact LOOK|erewrite Mem.load_store_same by exact ST;reflexivity].
 - destruct IN as[EQ|IN];[congruence|].
   destruct(INIT other IN)as[bb[y[LB LD]]];exists bb,y;split;[exact LB|].
   erewrite Mem.load_store_other;[exact LD|exact ST|left].
   intro EQ;subst bb;apply NE;eapply SEP;eauto.
Qed.
Lemma live_local_store:forall original e sq sw qb qp wb wp m ready id b x mf,
 Live original e sq sw qb qp wb wp m ready->e!id=Some(b,tfloat)->
 Mem.store Mfloat32 m b 0(Vsingle x)=Some mf->
 Live original e sq sw qb qp wb wp mf(id::ready).
Proof.
 intros original e sq sw qb qp wb wp m ready id b x mf L LOOK ST.
 assert(SQ:b<>sq)by(eapply scalar_pointer_separate;[exact(loc_sep _ _ _ _ (lv_locals L))|exact LOOK|exact(lv_qlook L)|discriminate]).
 assert(SW:b<>sw)by(eapply scalar_pointer_separate;[exact(loc_sep _ _ _ _ (lv_locals L))|exact LOOK|exact(lv_wlook L)|discriminate]).
 assert(QB:qb<>b).
 { intro EQ;subst b;exact(loc_fresh _ _ _ _ (lv_locals L)qb(lv_orig L)id tfloat LOOK). }
 constructor;eauto using lv_qlook,lv_wlook,lv_has,lv_orig.
 - eapply locals_store;[exact(lv_locals L)|exact ST].
 - erewrite Mem.load_store_other;[exact(lv_qptr L)|exact ST|left;congruence].
 - erewrite Mem.load_store_other;[exact(lv_wptr L)|exact ST|left;congruence].
 - constructor;[exact(q_bound _ _ _ (lv_qm L))| |].
   + intros;eapply Mem.store_valid_access_1;[exact ST|eapply q_write;[exact(lv_qm L)|assumption]].
   + intros i I;destruct(q_read _ _ _ (lv_qm L)i I)as[y LD];exists y.
     erewrite Mem.load_store_other;[exact LD|exact ST|left;exact QB].
 - eapply m_any_single_store;[exact(lv_mm L)|eapply Mem.store_valid_access_3;exact ST|exact ST].
 - eapply initialized_local_store;[exact(loc_sep _ _ _ _ (lv_locals L))|exact(lv_ready L)|exact LOOK|exact ST].
Qed.

Lemma live_frame:forall original e sq sw qb qp wb wp m mf ready,
 Live original e sq sw qb qp wb wp m ready->Frame m mf->
 Live original e sq sw qb qp wb wp mf ready.
Proof.
 intros original e sq sw qb qp wb wp m mf ready L F;constructor;
 try solve[exact(lv_qlook L)|exact(lv_wlook L)|exact(lv_has L)|exact(lv_orig L)].
 - eapply locals_frame;eauto using lv_locals.
 - rewrite(frame_load _ _ F);[exact(lv_qptr L)|eapply Mem.load_valid_access;exact(lv_qptr L)].
 - rewrite(frame_load _ _ F);[exact(lv_wptr L)|eapply Mem.load_valid_access;exact(lv_wptr L)].
 - eapply q_after_frame;eauto using lv_qm.
 - eapply m_after_frame;eauto using lv_mm.
 - intros id IN;destruct(lv_ready L id IN)as[b[x[LOOK LOAD]]];exists b,x;split;[exact LOOK|].
   rewrite(frame_load _ _ F);[exact LOAD|eapply Mem.load_valid_access;exact LOAD].
Qed.
Lemma live_output_store:forall original e sq sw qb qp wb wp m ready i x mf,
 Live original e sq sw qb qp wb wp m ready->(i<4)%nat->
 Mem.store Mfloat32 m qb(offset qp i)(Vsingle x)=Some mf->
 Live original e sq sw qb qp wb wp mf ready.
Proof.
 intros original e sq sw qb qp wb wp m ready i x mf L I ST.
 assert(OUT:forall id b ty,e!id=Some(b,ty)->qb<>b).
 { intros id b ty LOOK EQ;subst b;exact(loc_fresh _ _ _ _ (lv_locals L)qb(lv_orig L)id ty LOOK). }
 constructor;eauto using lv_qlook,lv_wlook,lv_has,lv_orig.
 - eapply locals_store;[exact(lv_locals L)|exact ST].
 - erewrite Mem.load_store_other;[exact(lv_qptr L)|exact ST|left;intro EQ;apply(OUT QS._q sq qptr(lv_qlook L));symmetry;exact EQ].
 - erewrite Mem.load_store_other;[exact(lv_wptr L)|exact ST|left;intro EQ;apply(OUT QS._rm sw mptr(lv_wlook L));symmetry;exact EQ].
 - eapply q_after_store;eauto using lv_qm.
 - eapply m_any_single_store;[exact(lv_mm L)|eapply q_write;[exact(lv_qm L)|exact I]|exact ST].
 - intros id IN;destruct(lv_ready L id IN)as[b[y[LOOK LOAD]]];exists b,y;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left;intro EQ;apply(OUT id b tfloat LOOK);symmetry;exact EQ].
Qed.
