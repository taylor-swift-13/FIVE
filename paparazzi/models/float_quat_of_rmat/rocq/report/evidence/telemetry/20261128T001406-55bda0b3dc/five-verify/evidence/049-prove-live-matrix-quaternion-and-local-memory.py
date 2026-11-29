
from pathlib import Path
root=Path.cwd();d=root/'paparazzi/models/float_quat_of_rmat/rocq/support'
prev=root/'paparazzi/models/float_quat_integrate_fi/rocq/support'
s=(root/'paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Frame.v').read_text()
s=s[:s.index('Record Except')].replace('FiveQuatComp','FiveQuatOfRmat');(d/'Stores.v').write_text(s)
s=(prev/'Live.v').read_text();s=s[:s.index('Lemma live_output_store')]
s=s.replace('FiveQuatIntegrate','FiveQuatOfRmat').replace('float_quat_integrate_fi','float_quat_of_rmat')
s=s.replace('Memory Rates Locals','QuatMemory Matrix Locals Stores').replace('QS._omega','QS._rm').replace('rptr','mptr')
a=s.index('Definition scalars:');b=s.index('Definition Initialized',a)
s=s[:a]+'Definition scalars:list ident:=map fst(fn_vars QS.f_float_quat_of_rmat).\n'+s[b:]
s=s.replace(' lv_ready:Initialized',' lv_mm:MMemory m wb wp;\n lv_ready:Initialized')
s=s.replace('Arguments lv_ready','Arguments lv_mm {original e sq sw qb qp wb wp m ready} _.\nArguments lv_ready')
s=s.replace(' - eapply initialized_local_store;', ' - eapply m_any_single_store;[exact(lv_mm L)|eapply Mem.store_valid_access_3;exact ST|exact ST].\n - eapply initialized_local_store;')
s+=r"""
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
 - erewrite Mem.load_store_other;[exact(lv_qptr L)|exact ST|left;apply OUT with(id:=QS._q)(ty:=qptr);exact(lv_qlook L)].
 - erewrite Mem.load_store_other;[exact(lv_wptr L)|exact ST|left;apply OUT with(id:=QS._rm)(ty:=mptr);exact(lv_wlook L)].
 - eapply q_after_store;eauto using lv_qm.
 - eapply m_any_single_store;[exact(lv_mm L)|eapply q_write;[exact(lv_qm L)|exact I]|exact ST].
 - intros id IN;destruct(lv_ready L id IN)as[b[y[LOOK LOAD]]];exists b,y;split;[exact LOOK|].
   erewrite Mem.load_store_other;[exact LOAD|exact ST|left;apply OUT with(id:=id)(ty:=tfloat);exact LOOK].
Qed.
"""
(d/'Live.v').write_text(s)
old=(prev/'Init.v').read_text();s=old[:old.index('Theorem initialize')].replace('FiveQuatIntegrate','FiveQuatOfRmat').replace('Memory Rates Locals Live','QuatMemory Matrix Locals Live')
s+=r"""Theorem initialize:forall original qb qp wb wp,
 QMemory original qb qp->MMemory original wb wp->
 exists e ma m sq sw,
 Cexec.do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_of_rmat)
 [Vptr qb qp;Vptr wb wp]=Some m /\
 Live original e sq sw qb qp wb wp m[].
Proof.
 intros original qb qp wb wp QM MM.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._q qptr ltac:(left;reflexivity))as[sq LQ].
 destruct(ALL QS._rm mptr ltac:(right;left;reflexivity))as[sw LW].
 assert(HAS:forall id,In id scalars->exists b,e!id=Some(b,tfloat)).
 { intros id IN;apply ALL.
   cbn[scalars fn_vars QS.f_float_quat_of_rmat map In]in IN;repeat destruct IN as[IN|IN];try contradiction;subst id;
   cbn[ds fn_params fn_vars QS.f_float_quat_of_rmat List.app In];auto 30. }
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block original b).
 { intros id b ty LOOK VB;exact(loc_fresh _ _ _ _ L b VB id ty LOOK). }
 assert(QW:sq<>sw).
 { intro EQ;subst sw;pose proof(loc_sep _ _ _ _ L QS._q QS._rm sq qptr mptr LQ LW)as EQ;vm_compute in EQ;discriminate. }
 destruct(Mem.valid_access_store ma Mint64 sq 0(Vptr qb qp)(local_access original e ma ds QS._q sq qptr Mint64 L LQ eq_refl))as[m1 SQ].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L SQ)as L1.
 destruct(Mem.valid_access_store m1 Mint64 sw 0(Vptr wb wp)(local_access original e m1 ds QS._rm sw mptr Mint64 L1 LW eq_refl))as[m SW].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L1 SW)as LM.
 assert(F1:Frame original m1)by(eapply frame_fresh_store;[exact F|eapply FRESH;exact LQ|exact SQ]).
 assert(FM:Frame original m)by(eapply frame_fresh_store;[exact F1|eapply FRESH;exact LW|exact SW]).
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_of_rmat)[Vptr qb qp;Vptr wb wp]=Some m).
 { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LQ|eapply assign_zero;[reflexivity|reflexivity|exact SQ]|].
   eapply bind_parameters_cons;[exact LW|eapply assign_zero;[reflexivity|reflexivity|exact SW]|constructor]. }
 exists e,ma,m,sq,sw;split;[exact AL|];split;[exact BIND|].
 constructor;auto.
 - erewrite Mem.load_store_other;[|exact SW|left;exact QW].
   erewrite Mem.load_store_same by exact SQ;reflexivity.
 - erewrite Mem.load_store_same by exact SW;reflexivity.
 - eapply q_after_frame;eauto.
 - eapply m_after_frame;eauto.
 - intros id BAD;contradiction.
 - exact(q_valid _ _ _ QM).
Qed.
"""
(d/'Init.v').write_text(s)
