From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From FiveGuidanceEntry Require Import StackCleanup.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals CompState CompInit CompExpressions.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Inductive Plan:list nat->statement->list nat->Prop:=
| pl_skip:forall done,Plan done Sskip done
| pl_assign:forall done i rhs,i<9->Formula rhs->Plan done(Sdo(Eassign(cell QS._m_a2c i)rhs tfloat))(i::done)
| pl_seq:forall before a mid b after,Plan before a mid->Plan mid b after->Plan before(Ssequence a b)after.
Theorem plan_total:forall before s after,Plan before s after->forall original e ob op ab ap bb bp m Q cont,
 Live original e ob op ab ap bb bp m before->
 (forall mf,Live original e ob op ab ap bb bp mf after->
 Total.total QE.ge Q(State QS.f_float_rmat_comp Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_comp s cont e m).
Proof.
 intros before s after P;induction P;intros original e ob op ab ap bb bp m Q cont L END.
 - apply END;exact L.
 - eapply assignment_total;eauto.
 - apply Control.sequence_total;eapply IHP1;[exact L|].
   intros mm LM;apply Control.skip_sequence_total;eapply IHP2;eauto.
Qed.
Ltac solve_formula:=repeat first[eapply form_bin;[cbn;tauto| |]|
eapply form_matrix with(i:=0);[cbn;auto 10|lia]|
eapply form_matrix with(i:=1);[cbn;auto 10|lia]|
eapply form_matrix with(i:=2);[cbn;auto 10|lia]|
eapply form_matrix with(i:=3);[cbn;auto 10|lia]|
eapply form_matrix with(i:=4);[cbn;auto 10|lia]|
eapply form_matrix with(i:=5);[cbn;auto 10|lia]|
eapply form_matrix with(i:=6);[cbn;auto 10|lia]|
eapply form_matrix with(i:=7);[cbn;auto 10|lia]|
eapply form_matrix with(i:=8);[cbn;auto 10|lia]].
Definition completed:list nat:=[8;7;6;5;4;3;2;1;0].
Lemma source_plan:Plan[](fn_body QS.f_float_rmat_comp)completed.
Proof.
 unfold QS.f_float_rmat_comp;cbn[fn_body];unfold completed.
 eapply pl_seq with(mid:=[0]);[eapply pl_assign with(i:=0);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[1;0]);[eapply pl_assign with(i:=1);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[2;1;0]);[eapply pl_assign with(i:=2);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[3;2;1;0]);[eapply pl_assign with(i:=3);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[4;3;2;1;0]);[eapply pl_assign with(i:=4);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[5;4;3;2;1;0]);[eapply pl_assign with(i:=5);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[6;5;4;3;2;1;0]);[eapply pl_assign with(i:=6);[lia|solve_formula]|].
 eapply pl_seq with(mid:=[7;6;5;4;3;2;1;0]);[eapply pl_assign with(i:=7);[lia|solve_formula]|].
 eapply pl_assign with(i:=8);[lia|solve_formula].
Qed.
Theorem comp_total:forall original ob op ab ap bb bp,
 (base op+36<=Ptrofs.modulus)%Z->MMemory original ab ap->MMemory original bb bp->
 (forall i,i<9->Mem.valid_access original Mfloat32 ob(offset op i)Writable)->
 forall Q k,is_call_cont k->
 (forall mf,Outside original mf ob->MMemory mf ob op->
 (forall i,i<9->Mem.valid_access mf Mfloat32 ob(offset op i)Writable)->
 Total.total QE.ge Q(Returnstate Vundef k mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_rmat_comp)[Vptr ob op;Vptr ab ap;Vptr bb bp]k original).
Proof.
 intros original ob op ab ap bb bp BOUND AM BM WRITE Q k KC END.
 destruct(initialize original ob op ab ap bb bp BOUND AM BM WRITE)as[e[ma[m[AL[BIND[L FRAME]]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - eapply plan_total;[exact source_plan|exact L|].
   intros mm LM.
   destruct(free_environment QE.ge e mm(loc_sep _ _ _ _ (lv_locals LM))(loc_free _ _ _ _ (lv_locals LM)))as[mf[FREE[LOAD ACCESS]]].
   assert(NLOCAL:forall b,Mem.valid_block original b->forall id ty,e!id=Some(b,ty)->False).
   { intros;eapply loc_fresh;eauto using lv_locals. }
   eapply Control.skip_call_total;[exact KC|exact FREE|].
   apply END.
   + constructor;intros.
     * apply ACCESS;[eapply NLOCAL;eapply access_valid;exact H|eapply outside_access;[exact(lv_frame LM)|exact H]].
     * rewrite(LOAD ch b z(NLOCAL b(access_valid _ _ _ _ _ H0))).
       eapply outside_load;[exact(lv_frame LM)|exact H|exact H0].
   + constructor;[exact(lv_bound LM)|].
     intros i I;destruct(lv_done LM i ltac:(unfold completed;destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];cbn;try lia;auto 15))as[x LD];exists x.
     rewrite(LOAD Mfloat32 ob(offset op i)(NLOCAL ob(lv_old LM)));exact LD.
   + intros i I;apply ACCESS;[exact(NLOCAL ob(lv_old LM))|exact(lv_write LM i I)].
Qed.
Print Assumptions comp_total.
