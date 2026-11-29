From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From FiveQuatOfRmatProof Require Import QuatMemory Atomic.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition local_slot(id:ident)(bb:block)(a:expr):Prop:=a=Evar id tfloat\/a=Eloc bb Ptrofs.zero Full tfloat.
Lemma local_slot_data:forall e m id bb,e!id=Some(bb,tfloat)->forall lhs,local_slot id bb lhs->
 simple lhs=true/\typeof lhs=tfloat/\forall mf,Frame m mf->pure_lval QE.ge e mf lhs=Some(bb,Ptrofs.zero,Full).
Proof.
 intros e m id bb LOOK lhs[EQ|EQ];subst lhs;repeat split;try reflexivity;intros.
 cbn[pure_lval];rewrite LOOK,dec_eq_true;reflexivity.
Qed.
Lemma local_slot_lred:forall e m id bb lhs from C a a' mf,
 e!id=Some(bb,tfloat)->local_slot id bb lhs->context from LV C->from=LV->lhs=C a->lred QE.ge e a m a' mf->mf=m/\local_slot id bb(C a').
Proof.
 intros e m id bb lhs from C a a' mf LOOK SLOT CT KIND EQ LR;subst from.
 destruct SLOT as[SL|SL];subst lhs;inversion CT;subst;cbn in EQ;try discriminate;subst a;inversion LR;subst;try congruence;
 match goal with H:e!id=Some _|-_=>rewrite LOOK in H;inversion H;subst;split;[reflexivity|right;reflexivity]end.
Qed.
Lemma local_slot_rred:forall(e:env)m id bb lhs C a a' t mf,
 local_slot id bb lhs->context RV LV C->lhs=C a->rred QE.ge a m t a' mf->mf=m/\local_slot id bb(C a').
Proof. intros e m id bb lhs C a a' t mf[SL|SL]CT EQ RR;subst lhs;inversion CT;subst;cbn in EQ;discriminate. Qed.
