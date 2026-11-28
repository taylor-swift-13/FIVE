
from pathlib import Path
d=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support')
src=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Fields.v').read_text()
src=src[:src.index('Inductive Formula')].replace('FiveQuatComp','FiveQuatLagrange').replace('QuatMemory Pointers Norm Atomic','QuatMemory Norm Atomic')
(d/'Fields.v').write_text(src)
p=d/'Rates.v';s=p.read_text()
s+=r"""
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
"""
p.write_text(s)
(d/'Live.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveQuatLagrangeProof Require Import QuatMemory Rates Allocation Frame.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatLagrange.Source.
Module QE:=FiveQuatLagrange.Execution.
Definition ds:=fn_params QS.f_float_quat_derivative_lagrange++fn_vars QS.f_float_quat_derivative_lagrange.
Definition scalars:=[QS._K_LAGRANGE;QS._c].
Definition Initialized(e:env)(m:mem)(ready:list ident):Prop:=
 forall id,In id ready->exists b x,e!id=Some(b,tfloat)/\Mem.load Mfloat32 m b 0=Some(Vsingle x).
Record Live(original:mem)(e:env)(so sr sq ob:block)(op:ptrofs)(rb:block)(rp:ptrofs)(qb:block)(qp:ptrofs)(m:mem)(ready:list ident):Prop:={
 lv_locals:Allocation.Locals original e m ds;
 lv_olook:e!QS._qd=Some(so,qptr);
 lv_rlook:e!QS._r=Some(sr,rptr);
 lv_qlook:e!QS._q=Some(sq,qptr);
 lv_optr:Mem.load Mint64 m so 0=Some(Vptr ob op);
 lv_rptr:Mem.load Mint64 m sr 0=Some(Vptr rb rp);
 lv_qptr:Mem.load Mint64 m sq 0=Some(Vptr qb qp);
 lv_om:QMemory m ob op;
 lv_qm:QMemory m qb qp;
 lv_rm:RMemory m rb rp;
 lv_has:forall id,In id scalars->exists b,e!id=Some(b,tfloat);
 lv_ready:Initialized e m ready;
 lv_old:Mem.valid_block original ob
}.
Arguments lv_locals {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_olook {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_rlook {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_qlook {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_optr {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_rptr {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_qptr {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_om {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_qm {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_rm {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_has {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_ready {original e so sr sq ob op rb rp qb qp m ready}.
Arguments lv_old {original e so sr sq ob op rb rp qb qp m ready}.
Lemma local_access:forall original e m id b ty ch,
 Allocation.Locals original e m ds->e!id=Some(b,ty)->
 access_mode ty=By_value ch->Mem.valid_access m ch b 0 Writable.
Proof.
 intros original e m id b ty ch L LOOK MODE;constructor.
 - intros z Z;eapply Mem.perm_implies;[eapply Allocation.loc_free;eauto|constructor].
   destruct ty;cbn[access_mode]in MODE;try discriminate;
   try destruct f;try destruct i;try destruct s;try destruct s0;try discriminate;
   inversion MODE;subst;cbn[size_chunk sizeof]in *;lia.
 - exists 0;lia.
Qed.
Lemma live_frame:forall original e so sr sq ob op rb rp qb qp m mf ready,
 Live original e so sr sq ob op rb rp qb qp m ready->Frame m mf->
 Live original e so sr sq ob op rb rp qb qp mf ready.
Proof.
 intros original e so sr sq ob op rb rp qb qp m mf ready L F;constructor;
 try solve[exact(lv_olook L)|exact(lv_rlook L)|exact(lv_qlook L)|exact(lv_has L)|exact(lv_old L)].
 - eapply Allocation.locals_frame;eauto using lv_locals.
 - rewrite(frame_load _ _ F);[exact(lv_optr L)|eapply Mem.load_valid_access;exact(lv_optr L)].
 - rewrite(frame_load _ _ F);[exact(lv_rptr L)|eapply Mem.load_valid_access;exact(lv_rptr L)].
 - rewrite(frame_load _ _ F);[exact(lv_qptr L)|eapply Mem.load_valid_access;exact(lv_qptr L)].
 - eapply q_after_frame;eauto using lv_om.
 - eapply q_after_frame;eauto using lv_qm.
 - eapply r_after_frame;eauto using lv_rm.
 - intros id IN;destruct(lv_ready L id IN)as[b[x[LOOK LOAD]]];exists b,x;split;[exact LOOK|].
   rewrite(frame_load _ _ F);[exact LOAD|eapply Mem.load_valid_access;exact LOAD].
Qed.
Lemma live_local_store:forall original e so sr sq ob op rb rp qb qp m mf ready id b x,
 Live original e so sr sq ob op rb rp qb qp m ready->
 In id scalars->e!id=Some(b,tfloat)->Mem.store Mfloat32 m b 0(Vsingle x)=Some mf->
 Live original e so sr sq ob op rb rp qb qp mf(id::ready).
Proof.
 intros original e so sr sq ob op rb rp qb qp m mf ready id b x L IN LOOK ST.
 assert(FRESH:~Mem.valid_block original b)by(exact(Allocation.loc_fresh _ _ _ _ (lv_locals L)b)).
 assert(FR:Frame m mf).
 { constructor;intros.
   - eapply Mem.store_valid_access_1;eauto.
   - erewrite Mem.load_store_other;[reflexivity|exact ST|left].
     intro EQ;subst b0.
     (* Only fresh-local pointer/scalar loads are needed below; a full Frame is not valid. *)
     admit. }
Admitted.
""")
# remove unfinished helper; implement without claiming Frame
p=d/'Live.v';s=p.read_text();s=s[:s.index('Lemma live_local_store')]
s+=r"""
Lemma live_output_store:forall original e so sr sq ob op rb rp qb qp m mf ready i x,
 Live original e so sr sq ob op rb rp qb qp m ready->(i<4)%nat->
 Mem.store Mfloat32 m ob(offset op i)(Vsingle x)=Some mf->
 Live original e so sr sq ob op rb rp qb qp mf ready.
Proof.
 intros original e so sr sq ob op rb rp qb qp m mf ready i x L I ST.
 assert(NE:forall id b ty,e!id=Some(b,ty)->b<>ob).
 { intros id b ty LOOK EQ;subst b;exact(Allocation.loc_fresh _ _ _ _ (lv_locals L)ob(lv_old L)id ty LOOK). }
 constructor;try solve[exact(lv_olook L)|exact(lv_rlook L)|exact(lv_qlook L)|exact(lv_has L)|exact(lv_old L)].
 - eapply Allocation.locals_store;eauto using lv_locals.
 - erewrite Mem.load_store_other;[exact(lv_optr L)|exact ST|left;eapply NE;exact(lv_olook L)].
 - erewrite Mem.load_store_other;[exact(lv_rptr L)|exact ST|left;eapply NE;exact(lv_rlook L)].
 - erewrite Mem.load_store_other;[exact(lv_qptr L)|exact ST|left;eapply NE;exact(lv_qlook L)].
 - eapply q_after_store;eauto using lv_om.
 - eapply Frame.q_any_single_store;[exact(lv_qm L)|eapply q_write;[exact(lv_om L)|exact I]|exact ST].
 - eapply r_any_single_store;[exact(lv_rm L)|eapply q_write;[exact(lv_om L)|exact I]|exact ST].
 - intros id IN;destruct(lv_ready L id IN)as[b[y[LOOK LOAD]]];exists b,y;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left;eapply NE;exact LOOK].
Qed.
Lemma live_local_store:forall original e so sr sq ob op rb rp qb qp m mf ready id b x,
 Live original e so sr sq ob op rb rp qb qp m ready->
 Frame original m->In id scalars->e!id=Some(b,tfloat)->
 Mem.store Mfloat32 m b 0(Vsingle x)=Some mf->
 Live original e so sr sq ob op rb rp qb qp mf(id::ready)/\Frame original mf.
Proof.
 intros original e so sr sq ob op rb rp qb qp m mf ready id b x L F IN LOOK ST.
 assert(FRESH:~Mem.valid_block original b).
 { intro VB;exact(Allocation.loc_fresh _ _ _ _ (lv_locals L)b VB id tfloat LOOK). }
 assert(FM:Frame original mf)by(eapply Allocation.frame_fresh_store;eauto).
 assert(NP:forall id' bp ty,id<>id'->e!id'=Some(bp,ty)->b<>bp).
 { intros id' bp ty NE LP EQ;subst bp;apply NE;eapply Allocation.loc_sep;eauto using lv_locals. }
 split;[|exact FM];constructor;try solve[exact(lv_olook L)|exact(lv_rlook L)|exact(lv_qlook L)|exact(lv_has L)|exact(lv_old L)].
 - eapply Allocation.locals_store;eauto using lv_locals.
 - erewrite Mem.load_store_other;[exact(lv_optr L)|exact ST|left;intro EQ;apply(NP QS._qd so qptr);[cbn[scalars In]in IN;intuition discriminate|exact(lv_olook L)|symmetry;exact EQ]].
 - erewrite Mem.load_store_other;[exact(lv_rptr L)|exact ST|left;intro EQ;apply(NP QS._r sr rptr);[cbn[scalars In]in IN;intuition discriminate|exact(lv_rlook L)|symmetry;exact EQ]].
 - erewrite Mem.load_store_other;[exact(lv_qptr L)|exact ST|left;intro EQ;apply(NP QS._q sq qptr);[cbn[scalars In]in IN;intuition discriminate|exact(lv_qlook L)|symmetry;exact EQ]].
 - constructor;[exact(q_bound _ _ _ (lv_om L))| |].
   + intros;eapply Mem.store_valid_access_1;[exact ST|eapply q_write;eauto using lv_om].
   + intros j J;destruct(q_read _ _ _ (lv_om L)j J)as[y LD];exists y.
     erewrite Mem.load_store_other;[exact LD|exact ST|left;intro EQ;subst b;exact(FRESH(lv_old L))].
 - eapply Frame.q_any_single_store;[exact(lv_qm L)|eapply Mem.store_valid_access_3;exact ST|exact ST].
 - eapply r_any_single_store;[exact(lv_rm L)|eapply Mem.store_valid_access_3;exact ST|exact ST].
 - intros id'[EQ|REST].
   + subst id';exists b,x;split;[exact LOOK|erewrite Mem.load_store_same by exact ST;reflexivity].
   + destruct(lv_ready L id' REST)as[b'[y[LP LD]]];destruct(peq id id')as[EQ|NE].
     * subst id';rewrite LOOK in LP;inversion LP;subst b';exists b,x;split;[exact LOOK|erewrite Mem.load_store_same by exact ST;reflexivity].
     * exists b',y;split;[exact LP|];erewrite Mem.load_store_other;[exact LD|exact ST|left;intro EQ;apply(NP id' b' tfloat NE LP);symmetry;exact EQ].
Qed.
"""
p.write_text(s)
