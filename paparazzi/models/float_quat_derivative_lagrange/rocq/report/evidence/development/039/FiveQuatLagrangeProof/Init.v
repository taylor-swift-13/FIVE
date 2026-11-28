From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveQuatLagrangeProof Require Import QuatMemory Rates Allocation Live.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatLagrange.Source.
Module QE:=FiveQuatLagrange.Execution.
Lemma assign_zero:forall ty ch m b v mf,
 access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.store ch m b 0 v=Some mf->assign_loc QE.ge ty m b Ptrofs.zero Full v E0 mf v.
Proof.
 intros;eapply assign_loc_value with(chunk:=ch);[exact H|exact H0|].
 unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true;[exact H1|].
 change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia.
Qed.
Theorem initialize:forall original ob op rb rp qb qp,
 QMemory original ob op->RMemory original rb rp->QMemory original qb qp->
 exists e ma m so sr sq,
 Cexec.do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_derivative_lagrange)
 [Vptr ob op;Vptr rb rp;Vptr qb qp]=Some m /\
 Live original e so sr sq ob op rb rp qb qp m[]/\Frame original m.
Proof.
 intros original ob op rb rp qb qp OM RM QM.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._qd qptr ltac:(left;reflexivity))as[so LO].
 destruct(ALL QS._r rptr ltac:(right;left;reflexivity))as[sr LR].
 destruct(ALL QS._q qptr ltac:(right;right;left;reflexivity))as[sq LQ].
 assert(HAS:forall id,In id scalars->exists b,e!id=Some(b,tfloat)).
 { intros id IN;apply ALL.
   cbn[scalars In]in IN;repeat destruct IN as[IN|IN];try contradiction;subst id;
   cbn[ds fn_params fn_vars QS.f_float_quat_derivative_lagrange List.app In];auto 20. }
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block original b).
 { intros id b ty LOOK VB;exact(Allocation.loc_fresh _ _ _ _ L b VB id ty LOOK). }
 assert(OR:so<>sr).
 { intro EQ;subst sr;pose proof(Allocation.loc_sep _ _ _ _ L QS._qd QS._r so qptr rptr LO LR)as EQ;vm_compute in EQ;discriminate. }
 assert(OQ:so<>sq).
 { intro EQ;subst sq;pose proof(Allocation.loc_sep _ _ _ _ L QS._qd QS._q so qptr qptr LO LQ)as EQ;vm_compute in EQ;discriminate. }
 assert(RQ:sr<>sq).
 { intro EQ;subst sq;pose proof(Allocation.loc_sep _ _ _ _ L QS._r QS._q sr rptr qptr LR LQ)as EQ;vm_compute in EQ;discriminate. }
 destruct(Mem.valid_access_store ma Mint64 so 0(Vptr ob op)(local_access original e ma QS._qd so qptr Mint64 L LO eq_refl))as[m1 SO].
 pose proof(Allocation.locals_store _ _ _ _ _ _ _ _ _ L SO)as L1.
 destruct(Mem.valid_access_store m1 Mint64 sr 0(Vptr rb rp)(local_access original e m1 QS._r sr rptr Mint64 L1 LR eq_refl))as[m2 SR].
 pose proof(Allocation.locals_store _ _ _ _ _ _ _ _ _ L1 SR)as L2.
 destruct(Mem.valid_access_store m2 Mint64 sq 0(Vptr qb qp)(local_access original e m2 QS._q sq qptr Mint64 L2 LQ eq_refl))as[m SQ].
 pose proof(Allocation.locals_store _ _ _ _ _ _ _ _ _ L2 SQ)as LM.
 assert(F1:Frame original m1)by(eapply Allocation.frame_fresh_store;[exact F|eapply FRESH;exact LO|exact SO]).
 assert(F2:Frame original m2)by(eapply Allocation.frame_fresh_store;[exact F1|eapply FRESH;exact LR|exact SR]).
 assert(FM:Frame original m)by(eapply Allocation.frame_fresh_store;[exact F2|eapply FRESH;exact LQ|exact SQ]).
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_derivative_lagrange)[Vptr ob op;Vptr rb rp;Vptr qb qp]=Some m).
 { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LO|eapply assign_zero;[reflexivity|reflexivity|exact SO]|].
   eapply bind_parameters_cons;[exact LR|eapply assign_zero;[reflexivity|reflexivity|exact SR]|].
   eapply bind_parameters_cons;[exact LQ|eapply assign_zero;[reflexivity|reflexivity|exact SQ]|constructor]. }
 exists e,ma,m,so,sr,sq;split;[exact AL|];split;[exact BIND|];split;[|exact FM].
 constructor;auto.
 - erewrite Mem.load_store_other;[|exact SQ|left;exact OQ].
   erewrite Mem.load_store_other;[|exact SR|left;exact OR].
   erewrite Mem.load_store_same by exact SO;reflexivity.
 - erewrite Mem.load_store_other;[|exact SQ|left;exact RQ].
   erewrite Mem.load_store_same by exact SR;reflexivity.
 - erewrite Mem.load_store_same by exact SQ;reflexivity.
 - eapply q_after_frame;[exact FM|exact OM].
 - eapply q_after_frame;[exact FM|exact QM].
 - eapply r_after_frame;[exact FM|exact RM].
 - intros id BAD;contradiction.
 - exact(q_valid _ _ _ OM).
Qed.
