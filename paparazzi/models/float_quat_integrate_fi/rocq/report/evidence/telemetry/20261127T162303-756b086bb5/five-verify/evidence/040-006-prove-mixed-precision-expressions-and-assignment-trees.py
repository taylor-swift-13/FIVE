
from pathlib import Path
p=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Expressions.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveQuatIntegrateProof Require Import Memory Rates Locals Live Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatIntegrate.Source.
Module QE:=FiveQuatIntegrate.Execution.
Definition read_local(id:ident):=Evalof(Evar id tfloat)tfloat.
Lemma pure_binary:forall e m op a b ty va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Lemma float_bin:forall e m op a b x y ty,typeof a=tfloat->typeof b=tfloat->
 pure_rval QE.ge e m a=Some(Vsingle x)->pure_rval QE.ge e m b=Some(Vsingle y)->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op(Vsingle x)tfloat(Vsingle y)tfloat m.
Proof. intros;rewrite pure_binary with(va:=Vsingle x)(vb:=Vsingle y);[rewrite H,H0;reflexivity|assumption|assumption]. Qed.
Lemma mixed_mul:forall e m a b x y,
 typeof a=tdouble->typeof b=tfloat->
 pure_rval QE.ge e m a=Some(Vfloat x)->pure_rval QE.ge e m b=Some(Vsingle y)->
 pure_rval QE.ge e m(Ebinop Omul a b tdouble)=Some(Vfloat(Float.mul x(Float.of_single y))).
Proof. intros;rewrite pure_binary with(va:=Vfloat x)(vb:=Vsingle y);[rewrite H,H0;reflexivity|assumption|assumption]. Qed.
Inductive Formula(ready:list ident):expr->Prop:=
 | form_local:forall id,In id ready->Formula ready(read_local id)
 | form_bin:forall op a b,In op[Oadd;Osub;Omul]->Formula ready a->Formula ready b->Formula ready(Ebinop op a b tfloat).
Lemma formula_type:forall ready a,Formula ready a->typeof a=tfloat.
Proof. intros ready a F;destruct F;reflexivity. Qed.
Lemma formula_simple:forall ready a,Formula ready a->simple a=true.
Proof. intros ready a F;induction F;[reflexivity|cbn[simple];rewrite IHF1,IHF2;reflexivity]. Qed.
Lemma formula_eval:forall e m ready a,Initialized e m ready->Formula ready a->
 exists x,pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros e m ready a INIT F;induction F.
 - destruct(INIT id H)as[b[x[LOOK LOAD]]];exists x;unfold read_local;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst op.
   all:eexists;rewrite float_bin with(x:=x)(y:=y);try solve[eapply formula_type;eassumption];try eassumption;reflexivity.
Qed.
Theorem local_assignment_total:forall original e sq sw qb qp wb wp m ready id rhs v x Q k,
 Live original e sq sw qb qp wb wp m ready->Frame original m->
 In id scalars->simple rhs=true->pure_rval QE.ge e m rhs=Some v->
 sem_cast v(typeof rhs)tfloat m=Some(Vsingle x)->
 (forall mf,Live original e sq sw qb qp wb wp mf(id::ready)->Frame original mf->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi(Sdo(Eassign(Evar id tfloat)rhs tfloat))k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready id rhs v x Q k L F IN SI RV CAST END.
 destruct(lv_has L id IN)as[b LOOK].
 destruct(Mem.valid_access_store m Mfloat32 b 0(Vsingle x)(local_access _ _ _ _ _ _ _ _ (lv_locals L)LOOK eq_refl))as[mf ST].
 assert(LV:PureDenotation.pure_lval QE.ge e m(Evar id tfloat)=Some(b,Ptrofs.zero,Full)).
 { cbn[PureDenotation.pure_lval];rewrite LOOK,dec_eq_true;reflexivity. }
 change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite SI;reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true,LV,RV.
   unfold commit;rewrite CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_zero;rewrite zle_true by(change(4<=18446744073709551616);lia);rewrite ST;reflexivity.
 - apply END.
   + eapply live_local_store;eauto.
   + eapply frame_fresh_store;[exact F| |exact ST].
     intro VB;exact(loc_fresh _ _ _ _ (lv_locals L)b VB id tfloat LOOK).
Qed.
Theorem output_assignment_total:forall original e sq sw qb qp wb wp m ready i rhs Q k,
 Live original e sq sw qb qp wb wp m ready->(i<4)%nat->Formula ready rhs->
 (forall mf,Live original e sq sw qb qp wb wp mf ready->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi(Sdo(Eassign(field i)rhs tfloat))k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready i rhs Q k L I F END.
 destruct(formula_eval _ _ _ _ (lv_ready L)F)as[x RV].
 pose proof(field_location _ _ _ _ _ _ (lv_qlook L)(lv_qptr L)I)as LV.
 destruct(Mem.valid_access_store m Mfloat32 qb(offset qp i)(Vsingle x)(q_write _ _ _ (lv_qm L)i I))as[mf ST].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite(formula_simple _ _ F);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(field i)=Some(qb,Ptrofs.add qp(Ptrofs.repr(4*Z.of_nat i)),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some(Vsingle x))in RV.
   rewrite LV,RV;cbn[commit typeof field];rewrite(formula_type _ _ F).
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m qb(Ptrofs.add qp(Ptrofs.repr(4*Z.of_nat i)))Full(Vsingle x)with
   |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite address_unsigned by(eauto using q_bound,lv_qm).
   rewrite zle_true;[rewrite ST;reflexivity|].
   cbn[size_chunk];unfold offset;pose proof(q_bound _ _ _ (lv_qm L));lia.
 - apply END;eapply live_output_store;eauto.
Qed.
Print Assumptions local_assignment_total.
Print Assumptions output_assignment_total.
""")
