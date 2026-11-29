From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Fields Cells MainState MainExpr MainShape Invert Vector Entry Body.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Lemma addr_value:forall e m id b ty,e!id=Some(b,ty)->
 pure_rval QE.ge e m(Eaddrof(Evar id ty)(tptr ty))=Some(Vptr b Ptrofs.zero).
Proof. intros;cbn[pure_rval pure_lval];rewrite H,dec_eq_true;reflexivity. Qed.
Lemma args_cons:forall e m a rest v values,
 pure_rval QE.ge e m a=Some v->pure_args QE.ge e m rest=Some values->
 pure_args QE.ge e m(Econs a rest)=Some(Econs(Eval v(typeof a))values).
Proof. intros;cbn[pure_args];rewrite H,H0;reflexivity. Qed.
Ltac pure_start action blk lits :=
 unfold action;match goal with |-pure_call _ _ _ (Ecall ?rf ?args tvoid) _ _ _=>
 exists rf,args,(Vptr blk Ptrofs.zero),lits;
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split end.
Lemma invert_pure:forall original e xs m done b bq pq,
 MainState.Live original e xs m done->e!QS._qinv=Some(b,qtype)->
 In(QS._quat,(bq,pq))xs->
 pure_call QE.ge e m act3(Internal QS.f_float_quat_invert)[Vptr b Ptrofs.zero;Vptr bq pq]tvoid.
Proof.
 intros original e xs m done b bq pq L LOOK IN.
 destruct(ml_rep _ _ _ _ _ L QS._quat bq pq IN)as[slot[LP LD]].
 assert(NONE:e!QS._float_quat_invert=None)by(apply(loc_none _ _ _ _ (ml_locals _ _ _ _ _ L));vm_compute;intuition discriminate).
 pure_start act3 63%positive(Econs(Eval(Vptr b Ptrofs.zero)qptr)(Econs(Eval(Vptr bq pq)qptr)Enil)).
 - cbn[pure_rval pure_lval];rewrite NONE;reflexivity.
 - split.
   + eapply args_cons;[apply addr_value;exact LOOK|].
     eapply args_cons;[eapply Fields.ptr_read;eauto|reflexivity].
   + eapply red_call with(tyargs:=[qptr;qptr])(tyres:=tvoid)(cconv:=cc_default);try reflexivity;repeat constructor.
Qed.
Lemma vector_pure:forall original e xs m done out q z,
 MainState.Live original e xs m done->e!QS._z_rot=Some(out,vtype)->
 e!QS._qinv=Some(q,qtype)->e!QS._z=Some(z,vtype)->
 pure_call QE.ge e m act4(Internal QS.f_float_quat_vmult)[Vptr out Ptrofs.zero;Vptr q Ptrofs.zero;Vptr z Ptrofs.zero]tvoid.
Proof.
 intros original e xs m done out q z L OUT Q Z.
 assert(NONE:e!QS._float_quat_vmult=None)by(apply(loc_none _ _ _ _ (ml_locals _ _ _ _ _ L));vm_compute;intuition discriminate).
 pure_start act4 64%positive(Econs(Eval(Vptr out Ptrofs.zero)(tptr vtype))(Econs(Eval(Vptr q Ptrofs.zero)qptr)(Econs(Eval(Vptr z Ptrofs.zero)(tptr vtype))Enil))).
 - cbn[pure_rval pure_lval];rewrite NONE;reflexivity.
 - split.
   + eapply args_cons;[apply addr_value;exact OUT|].
     eapply args_cons;[apply addr_value;exact Q|].
     eapply args_cons;[apply addr_value;exact Z|reflexivity].
   + eapply red_call with(tyargs:=[tptr vtype;qptr;tptr vtype])(tyres:=tvoid)(cconv:=cc_default);try reflexivity;repeat constructor.
Qed.
Lemma normalize_pure:forall original e bt pt bw pw bq pq m done,
 MainState.Live original e(MainState.inputs bt pt bw pw bq pq)m done->
 pure_call QE.ge e m act12(Internal QS.f_float_quat_normalize)[Vptr bt pt]tvoid.
Proof.
 intros original e bt pt bw pw bq pq m done L.
 change(pure_call QE.ge e m(call_expr QS._float_quat_normalize[(QS._tilt,(bt,pt))])(Internal QS.f_float_quat_normalize)[Vptr bt pt]tvoid).
 eapply pure_void_call with(blk:=59%positive).
 - intros id b p[EQ|BAD];[inversion EQ;subst;eapply ml_rep;[exact L|left;reflexivity]|contradiction].
 - apply(loc_none _ _ _ _ (ml_locals _ _ _ _ _ L));vm_compute;intuition discriminate.
 - reflexivity.
 - reflexivity.
 - reflexivity.
Qed.
Lemma chain_pure:forall original e bt pt bw pw bq pq m done,
 MainState.Live original e(MainState.inputs bt pt bw pw bq pq)m done->
 pure_call QE.ge e m act13(Internal QS.f_float_quat_inv_comp_norm_shortest)[Vptr bw pw;Vptr bt pt;Vptr bq pq]tvoid.
Proof.
 intros original e bt pt bw pw bq pq m done L.
 change(pure_call QE.ge e m(call_expr QS._float_quat_inv_comp_norm_shortest[(QS._twist,(bw,pw));(QS._tilt,(bt,pt));(QS._quat,(bq,pq))])(Internal QS.f_float_quat_inv_comp_norm_shortest)[Vptr bw pw;Vptr bt pt;Vptr bq pq]tvoid).
 eapply pure_void_call with(blk:=62%positive).
 - intros id b p IN;eapply ml_rep;[exact L|].
   destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;cbn[MainState.inputs In];auto 10.
 - apply(loc_none _ _ _ _ (ml_locals _ _ _ _ _ L));vm_compute;intuition discriminate.
 - reflexivity.
 - reflexivity.
 - reflexivity.
Qed.
