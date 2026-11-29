From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Locals Live.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Lemma assign_zero:forall ty ch m b v mf,
 access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.store ch m b 0 v=Some mf->assign_loc QE.ge ty m b Ptrofs.zero Full v E0 mf v.
Proof.
 intros;eapply assign_loc_value with(chunk:=ch);[exact H|exact H0|].
 unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true;[exact H1|].
 change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia.
Qed.
Theorem initialize:forall original qb qp wb wp,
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
