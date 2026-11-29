From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals CompState Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Inductive Formula:expr->Prop:=
| form_matrix:forall id i,In id[QS._m_a2b;QS._m_b2c]->(i<9)%nat->Formula(Evalof(cell id i)tfloat)
| form_bin:forall op a b,In op[Oadd;Omul]->Formula a->Formula b->Formula(Ebinop op a b tfloat).
Lemma formula_type:forall a,Formula a->typeof a=tfloat.
Proof. intros a F;destruct F;reflexivity. Qed.
Lemma formula_simple:forall a,Formula a->simple a=true.
Proof. intros a F;induction F;[reflexivity|cbn[simple];rewrite IHF1,IHF2;reflexivity]. Qed.
Lemma binary:forall e m op a b va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b tfloat)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Lemma formula_eval:forall original e ob op ab ap bb bp m done a,
 Live original e ob op ab ap bb bp m done->Formula a->
 exists x,pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros original e ob op ab ap bb bp m done a L F;induction F.
 - destruct H as[EQ|[EQ|BAD]];try contradiction;subst id.
   + destruct(lv_repr L QS._m_a2b ab ap ltac:(right;left;reflexivity))as[slot[LOOK PTR]].
     destruct(m_read _ _ _ (lv_am L)i H0)as[x LD];exists x;eapply matrix_read;eauto using m_bound,lv_am.
   + destruct(lv_repr L QS._m_b2c bb bp ltac:(right;right;left;reflexivity))as[slot[LOOK PTR]].
     destruct(m_read _ _ _ (lv_bm L)i H0)as[x LD];exists x;eapply matrix_read;eauto using m_bound,lv_bm.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|BAD]];try contradiction;subst op0.
   all:eexists;rewrite binary with(va:=Vsingle x)(vb:=Vsingle y);try eassumption;
    rewrite(formula_type _ F1),(formula_type _ F2);reflexivity.
Qed.
Theorem assignment_total:forall original e ob op ab ap bb bp m done i rhs Q cont,
 Live original e ob op ab ap bb bp m done->(i<9)%nat->Formula rhs->
 (forall mf,Live original e ob op ab ap bb bp mf(i::done)->
 Total.total QE.ge Q(State QS.f_float_rmat_comp Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_comp(Sdo(Eassign(cell QS._m_a2c i)rhs tfloat))cont e m).
Proof.
 intros original e ob op ab ap bb bp m done i rhs Q cont L I F END.
 destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ L F)as[x RV].
 destruct(lv_repr L QS._m_a2c ob op ltac:(left;reflexivity))as[slot[LOOK PTR]].
 pose proof(matrix_cell_location QS._m_a2c _ _ _ _ _ _ LOOK PTR I)as LV.
 destruct(Mem.valid_access_store m Mfloat32 ob(offset op i)(Vsingle x)(lv_write L i I))as[mf ST].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite(formula_simple _ F);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(cell QS._m_a2c i)=Some(ob,Ptrofs.add op(Ptrofs.repr(4*Z.of_nat i)),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some(Vsingle x))in RV.
   rewrite LV,RV;unfold commit;rewrite(formula_type _ F).
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m ob
    (Ptrofs.add op(Ptrofs.repr(4*Z.of_nat i)))Full(Vsingle x)with
    |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite matrix_unsigned by(eauto using lv_bound).
   rewrite zle_true;[rewrite ST;reflexivity|].
   cbn[size_chunk];unfold offset;pose proof(lv_bound L);lia.
 - apply END;eapply live_output_store;eauto.
Qed.
