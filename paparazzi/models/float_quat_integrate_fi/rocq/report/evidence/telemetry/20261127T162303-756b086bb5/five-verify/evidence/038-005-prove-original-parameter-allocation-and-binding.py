
from pathlib import Path
p=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Init.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveQuatIntegrateProof Require Import Memory Rates Locals Live.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatIntegrate.Source.
Module QE:=FiveQuatIntegrate.Execution.
Lemma assign_zero:forall ty ch m b v mf,
 access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.store ch m b 0 v=Some mf->assign_loc QE.ge ty m b Ptrofs.zero Full v E0 mf v.
Proof.
 intros;eapply assign_loc_value with(chunk:=ch);[exact H|exact H0|].
 unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true;[exact H1|].
 change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia.
Qed.
Theorem initialize:forall original qb qp wb wp dt,
 QMemory original qb qp->RMemory original wb wp->
 exists e ma m sq sw,
 Cexec.do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_integrate_fi)
 [Vptr qb qp;Vptr wb wp;Vsingle dt]=Some m /\
 Live original e sq sw qb qp wb wp m[QS._dt]/\Frame original m.
Proof.
 intros original qb qp wb wp dt QM RM.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._q qptr ltac:(left;reflexivity))as[sq LQ].
 destruct(ALL QS._omega rptr ltac:(right;left;reflexivity))as[sw LW].
 destruct(ALL QS._dt tfloat ltac:(right;right;left;reflexivity))as[sd LD].
 assert(HAS:forall id,In id scalars->exists b,e!id=Some(b,tfloat)).
 { intros id IN;apply ALL.
   cbn[scalars In]in IN;repeat destruct IN as[IN|IN];try contradiction;subst id;
   cbn[ds fn_params fn_vars QS.f_float_quat_integrate_fi In];auto 20. }
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block original b).
 { intros id b ty LOOK VB;exact(loc_fresh _ _ _ _ L b VB id ty LOOK). }
 assert(QW:sq<>sw).
 { intro EQ;subst sw;pose proof(loc_sep _ _ _ _ L QS._q QS._omega sq qptr rptr LQ LW)as EQ;vm_compute in EQ;discriminate. }
 assert(QD:sq<>sd).
 { intro EQ;subst sd;pose proof(loc_sep _ _ _ _ L QS._q QS._dt sq qptr tfloat LQ LD)as EQ;vm_compute in EQ;discriminate. }
 assert(WD:sw<>sd).
 { intro EQ;subst sd;pose proof(loc_sep _ _ _ _ L QS._omega QS._dt sw rptr tfloat LW LD)as EQ;vm_compute in EQ;discriminate. }
 destruct(Mem.valid_access_store ma Mint64 sq 0(Vptr qb qp)(local_access _ _ _ _ _ _ _ _ L LQ eq_refl))as[m1 SQ].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L SQ)as L1.
 destruct(Mem.valid_access_store m1 Mint64 sw 0(Vptr wb wp)(local_access _ _ _ _ _ _ _ _ L1 LW eq_refl))as[m2 SW].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L1 SW)as L2.
 destruct(Mem.valid_access_store m2 Mfloat32 sd 0(Vsingle dt)(local_access _ _ _ _ _ _ _ _ L2 LD eq_refl))as[m SD].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L2 SD)as LM.
 assert(F1:Frame original m1)by(eapply frame_fresh_store;[exact F|eapply FRESH;exact LQ|exact SQ]).
 assert(F2:Frame original m2)by(eapply frame_fresh_store;[exact F1|eapply FRESH;exact LW|exact SW]).
 assert(FM:Frame original m)by(eapply frame_fresh_store;[exact F2|eapply FRESH;exact LD|exact SD]).
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_integrate_fi)[Vptr qb qp;Vptr wb wp;Vsingle dt]=Some m).
 { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LQ|eapply assign_zero;[reflexivity|reflexivity|exact SQ]|].
   eapply bind_parameters_cons;[exact LW|eapply assign_zero;[reflexivity|reflexivity|exact SW]|].
   eapply bind_parameters_cons;[exact LD|eapply assign_zero;[reflexivity|reflexivity|exact SD]|constructor]. }
 exists e,ma,m,sq,sw;split;[exact AL|];split;[exact BIND|];split;[|exact FM].
 constructor;auto.
 - erewrite Mem.load_store_other;[|exact SD|left;exact QD].
   erewrite Mem.load_store_other;[|exact SW|left;exact QW].
   erewrite Mem.load_store_same by exact SQ;reflexivity.
 - erewrite Mem.load_store_other;[|exact SD|left;exact WD].
   erewrite Mem.load_store_same by exact SW;reflexivity.
 - eapply q_after_frame;eauto.
 - intros id[EQ|BAD];[subst id|contradiction];exists sd,dt;split;[exact LD|].
   erewrite Mem.load_store_same by exact SD;reflexivity.
 - exact(q_valid _ _ _ QM).
Qed.
Print Assumptions initialize.
""")
