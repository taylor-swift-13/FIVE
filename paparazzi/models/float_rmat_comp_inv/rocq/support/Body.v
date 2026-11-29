From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveRmatCompInvProof Require Import Memory Matrix Locals State Init Expressions.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveRmatCompInv.Source. Module QE:=FiveRmatCompInv.Execution.
Inductive Plan:statement->Prop:=
| pl_skip:Plan Sskip
| pl_assign:forall i rhs,i<9->Formula rhs->Plan(Sdo(Eassign(cell QS._m_a2b i)rhs tfloat))
| pl_seq:forall a b,Plan a->Plan b->Plan(Ssequence a b).
Theorem plan_total:forall s,Plan s->forall original e ob op ab ap bb bp m Q cont,
 Live original e ob op ab ap bb bp m->
 (forall mf,Live original e ob op ab ap bb bp mf->
 Total.total QE.ge Q(State QS.f_float_rmat_comp_inv Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_comp_inv s cont e m).
Proof.
 intros s P;induction P;intros original e ob op ab ap bb bp m Q cont L END.
 - apply END;exact L.
 - eapply assignment_total;eauto.
 - apply Control.sequence_total;eapply IHP1;[exact L|].
   intros mm LM;apply Control.skip_sequence_total;eapply IHP2;eauto.
Qed.
Ltac solve_formula:=
 repeat first[
 eapply form_bin;[cbn;tauto| |]|
 eapply form_matrix with(i:=0);[cbn;auto 10|lia]|eapply form_matrix with(i:=1);[cbn;auto 10|lia]|eapply form_matrix with(i:=2);[cbn;auto 10|lia]|eapply form_matrix with(i:=3);[cbn;auto 10|lia]|eapply form_matrix with(i:=4);[cbn;auto 10|lia]|eapply form_matrix with(i:=5);[cbn;auto 10|lia]|eapply form_matrix with(i:=6);[cbn;auto 10|lia]|eapply form_matrix with(i:=7);[cbn;auto 10|lia]|eapply form_matrix with(i:=8);[cbn;auto 10|lia]].
Lemma source_plan:Plan(fn_body QS.f_float_rmat_comp_inv).
Proof.
 unfold QS.f_float_rmat_comp_inv;cbn[fn_body].
 repeat first[apply pl_seq|eapply pl_assign with(i:=0);[lia|solve_formula]|
 eapply pl_assign with(i:=1);[lia|solve_formula]|
 eapply pl_assign with(i:=2);[lia|solve_formula]|
 eapply pl_assign with(i:=3);[lia|solve_formula]|
 eapply pl_assign with(i:=4);[lia|solve_formula]|
 eapply pl_assign with(i:=5);[lia|solve_formula]|
 eapply pl_assign with(i:=6);[lia|solve_formula]|
 eapply pl_assign with(i:=7);[lia|solve_formula]|
 eapply pl_assign with(i:=8);[lia|solve_formula]|apply pl_skip].
Qed.
Theorem entry_total:forall original ob op ab ap bb bp,
 MMemory original ob op->MMemory original ab ap->MMemory original bb bp->
 (forall i,i<9->Mem.valid_access original Mfloat32 ob(offset op i)Writable)->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr ob op;Vptr ab ap;Vptr bb bp]original).
Proof.
 intros original ob op ab ap bb bp OM AM BM WRITE.
 destruct(initialize original ob op ab ap bb bp OM AM BM WRITE)as[e[ma[m[AL[BIND[L FRAME]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - eapply plan_total;[exact source_plan|exact L|].
   intros mf LM;destruct(free_locals _ _ _ _ (lv_locals LM))as[mout FREE].
   eapply Control.skip_call_total;[exact I|exact FREE|constructor;exact I].
Qed.
Print Assumptions entry_total.
