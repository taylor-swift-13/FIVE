
from pathlib import Path
c=Path('paparazzi/models/float_quat_comp_norm_shortest');q=(c/'rocq/support/QuatMemory.v').read_text()
start=q.index('Lemma pointer_read:');body=q[start:q.index('Print Assumptions field_read.',start)]
body=body.replace('forall e m bp b p','forall id e m bp b p').replace('e!QS._q','e!id')
body=body.replace('qread','(readptr id)').replace('(field i)','(at_field id i)').replace('unfold field;','unfold at_field;')
body=body.replace('intros e m bp b p i LOOK LOAD I.','intros id e m bp b p i LOOK LOAD I.')
body=body.replace('intros e m bp b p i x LOOK PTR I BOUND LOAD.','intros id e m bp b p i x LOOK PTR I BOUND LOAD.')
body=body.replace('pointer_read','ptr_read').replace('field_location','location').replace('field_read','read')
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import PureEval Total.
From FiveQuatCompProof Require Import QuatMemory Pointers Norm Atomic.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatComp.Source.
Module QE:=FiveQuatComp.Execution.
Definition readptr(id:ident):=Evalof(Evar id qptr)qptr.
Definition at_field(id:ident)(i:nat):=
 Efield(Evalof(Ederef(readptr id)qtype)qtype)(field_id i)tfloat.
"""
(c/'rocq/support/Fields.v').write_text(head+body+r"""
Inductive Formula(xs:Inputs):expr->Prop:=
| form_field:forall id b p i,In(id,(b,p))xs->(i<4)%nat->Formula xs(Evalof(at_field id i)tfloat)
| form_neg:forall a,Formula xs a->Formula xs(Eunop Oneg a tfloat)
| form_bin:forall op a b,In op[Oadd;Osub;Omul;Odiv]->Formula xs a->Formula xs b->Formula xs(Ebinop op a b tfloat).
Lemma formula_type:forall xs a,Formula xs a->typeof a=tfloat.
Proof. intros xs a F;destruct F;reflexivity. Qed.
Lemma formula_simple:forall xs a,Formula xs a->simple a=true.
Proof. intros xs a F;induction F;cbn[simple];auto;rewrite IHFormula1,IHFormula2;reflexivity. Qed.
Lemma formula_eval:forall original e m xs target a,Context original e m xs target->Formula xs a->
 exists x,PureEval.pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros original e m xs target a C F;induction F.
 - destruct(ctx_rep _ _ _ _ _ C id b p H)as[bp[LOOK PTR]].
   pose proof(ctx_objects _ _ _ _ _ C id b p H)as QM.
   destruct(q_read _ _ _ QM i H0)as[x LOAD];exists x;eapply read;eauto using q_bound.
 - destruct IHF as[x X];exists(Float32.neg x).
   cbn[PureEval.pure_rval];fold(PureEval.pure_rval QE.ge e m).
   rewrite X,(formula_type _ _ F);reflexivity.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst op.
   all: eexists;rewrite Norm.float_bin with(x:=x)(y:=y);try apply formula_type;try eassumption;reflexivity.
Qed.
Theorem assignment_total:forall original e m xs target id p i rhs Q f k,
 Context original e m xs target->In(id,(target,p))xs->(i<4)%nat->Formula xs rhs->
 (forall mf,Context original e mf xs target->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo(Eassign(at_field id i)rhs tfloat))k e m).
Proof.
 intros original e m xs target id p i rhs Q f k C IN I F END.
 pose proof(ctx_objects _ _ _ _ _ C id target p IN)as QM.
 destruct(ctx_rep _ _ _ _ _ C id target p IN)as[bp[LOOK PTR]].
 destruct(formula_eval _ _ _ _ _ _ C F)as[x RV].
 pose proof(location _ _ _ _ _ _ _ LOOK PTR I)as LV.
 destruct(Mem.valid_access_store m Mfloat32 target(offset p i)(Vsingle x)(q_write _ _ _ QM i I))as[mf ST].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite(formula_simple _ _ F);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(at_field id i)=Some(target,Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some(Vsingle x))in RV.
   rewrite LV,RV;cbn[commit typeof at_field];rewrite(formula_type _ _ F).
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m target(Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)))Full(Vsingle x)with
   |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite address_unsigned by(eauto using q_bound).
   rewrite zle_true;[rewrite ST;reflexivity|].
   cbn[size_chunk];unfold offset;pose proof(q_bound _ _ _ QM);lia.
 - apply END;eapply context_after_store;[exact C|eapply q_write;eauto|exact ST].
Qed.
Print Assumptions assignment_total.
""")
