
from pathlib import Path
c=Path('paparazzi/models/float_quat_integrate_fi');s=c/'rocq/support'
q=(s/'Memory.v').read_text();adr=q[q.index('Lemma address_unsigned:'):q.index('Lemma pointer_read:')]
adr=adr.replace('address_unsigned','rates_unsigned').replace('(i<4)%nat','(i<3)%nat').replace('p+16','p+12').replace('p + 16','p + 12').replace('i<=12','i<=8')
body=q[q.index('Lemma pointer_read:'):q.index('Print Assumptions field_read.')]
for a,b in [('pointer_read','rates_pointer_read'),('field_location','rates_location'),('field_read','rates_read'),('address_unsigned','rates_unsigned'),('qptr','rptr'),('qtype','rtype'),('qread','wread'),('field_id','rate_id'),('(field i)','(rate_field i)'),('unfold field;','unfold rate_field;'),('QS._q=','QS._omega='),('Evar QS._q ','Evar QS._omega '),('(i<4)%nat','(i<3)%nat'),('p+16','p+12')]:body=body.replace(a,b)
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval.
From FiveQuatIntegrateProof Require Import Memory.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatIntegrate.Source.
Module QE:=FiveQuatIntegrate.Execution.
Definition rtype:=Tstruct QS._FloatRates noattr.
Definition rptr:=tptr rtype.
Definition wread:=Evalof(Evar QS._omega rptr)rptr.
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
"""
(s/'Rates.v').write_text(head+adr+body)
(s/'Live.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveQuatIntegrateProof Require Import Memory Rates Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatIntegrate.Source.
Module QE:=FiveQuatIntegrate.Execution.
Definition ds:=fn_params QS.f_float_quat_integrate_fi++fn_vars QS.f_float_quat_integrate_fi.
Definition scalars:list ident:=[QS._dt;QS._qi;QS._qx;QS._qy;QS._qz;QS._dp;QS._dq;QS._dr].
Definition Initialized(e:env)(m:mem)(ids:list ident):Prop:=
 forall id,In id ids->exists b x,e!id=Some(b,tfloat)/\Mem.load Mfloat32 m b 0=Some(Vsingle x).
Record Live(original:mem)(e:env)(sq sw qb:block)(qp:ptrofs)(wb:block)(wp:ptrofs)(m:mem)(ready:list ident):Prop:={
 lv_locals:Locals original e m ds;
 lv_qlook:e!QS._q=Some(sq,qptr);
 lv_wlook:e!QS._omega=Some(sw,rptr);
 lv_has:forall id,In id scalars->exists b,e!id=Some(b,tfloat);
 lv_qptr:Mem.load Mint64 m sq 0=Some(Vptr qb qp);
 lv_wptr:Mem.load Mint64 m sw 0=Some(Vptr wb wp);
 lv_qm:QMemory m qb qp;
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
 - destruct IN as[EQ|IN];[contradiction|].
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
 - eapply initialized_local_store;[exact(loc_sep _ _ _ _ (lv_locals L))|exact(lv_ready L)|exact LOOK|exact ST].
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
 - erewrite Mem.load_store_other;[exact(lv_qptr L)|exact ST|left;intro EQ;apply(OUT _ _ _ (lv_qlook L));symmetry;exact EQ].
 - erewrite Mem.load_store_other;[exact(lv_wptr L)|exact ST|left;intro EQ;apply(OUT _ _ _ (lv_wlook L));symmetry;exact EQ].
 - eapply q_after_store;[exact(lv_qm L)|exact I|exact ST].
 - intros id IN;destruct(lv_ready L id IN)as[b[y[LOOK LD]]];exists b,y;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LD|exact ST|left;intro EQ;apply(OUT _ _ _ LOOK);symmetry;exact EQ].
Qed.
Lemma live_weaken:forall original e sq sw qb qp wb wp m ready ids,
 Live original e sq sw qb qp wb wp m ready->incl ids ready->
 Live original e sq sw qb qp wb wp m ids.
Proof. intros;destruct H;constructor;auto;intros id IN;eapply lv_ready0;apply H0;exact IN. Qed.
Print Assumptions live_output_store.
""")
