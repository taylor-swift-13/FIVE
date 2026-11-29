From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells State Expressions Calls.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Inductive Plan:list Key->statement->list Key->Prop:=
| pl_skip:forall r,Plan r Sskip r
| pl_local:forall r k rhs ty,Valid k->RHS r rhs ty->Plan r(Sdo(Eassign(slot k)rhs tfloat))(k::r)
| pl_matrix:forall r i rhs ty,i<9->RHS r rhs ty->Plan r(Sdo(Eassign(cell i)rhs tfloat))r
| pl_call:forall r a,Formula r a->Plan r(Sdo(Eassign(Evar QS._s tfloat)(renorm_call a)tfloat))(skey::r)
| pl_seq:forall r mid out a b,Plan r a mid->Plan mid b out->Plan r(Ssequence a b)out.
Theorem plan_total:forall r s out,Plan r s out->forall original e bp mb mp m Q k,
 Live original e bp mb mp m r->
 (forall mf,Live original e bp mb mp mf out->Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize s k e m).
Proof.
 intros r s out P;induction P as[r|r key rhs ty V R|r i rhs ty I R|r a F|r mid out a b P1 IH1 P2 IH2];intros original e bp mb mp m Q k L END.
 - apply END;exact L.
 - eapply local_assignment_total;eauto.
 - eapply matrix_assignment_total;eauto.
 - eapply renorm_assignment_total;eauto.
 - apply Control.sequence_total;eapply IH1;[exact L|].
   intros mf LF;apply Control.skip_sequence_total;eapply IH2;[exact LF|exact END].
Qed.
Inductive Program:list Key->statement->Prop:=
| pr_return:forall r k,Valid k->In k r->Program r(Sreturn(Some(Cells.read k)))
| pr_seq:forall r mid a b,Plan r a mid->Program mid b->Program r(Ssequence a b).
Theorem program_total:forall r s,Program r s->forall original e bp mb mp m,
 Live original e bp mb mp m r->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_rmat_reorthogonalize s Kstop e m).
Proof.
 intros r s P;induction P as[r key V IN|r mid a b PL PR IH];intros original e bp mb mp m L.
 - destruct(lv_ready L key IN)as[bb[x[LOOK LOAD]]].
   pose proof(key_read e m key bb x LOOK V LOAD)as RV.
   destruct(free_locals _ _ _ _ (lv_locals L))as[mf FREE].
   eapply Control.return_pure_total with(v:=Vsingle x)(res:=Vsingle x)(mf:=mf).
   + unfold Cells.read;cbn[simple];rewrite slot_simple,slot_type;reflexivity.
   + exact RV.
   + reflexivity.
   + exact FREE.
   + constructor;exact I.
 - apply Control.sequence_total;eapply plan_total;[exact PL|exact L|].
   intros mf LF;apply Control.skip_sequence_total;eapply IH;exact LF.
Qed.
