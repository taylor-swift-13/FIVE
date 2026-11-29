
from pathlib import Path
d=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
(d/'Calls.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells State Expressions Slots CallAssign Renorm.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Definition rf_ty:=Tfunction[tfloat]tfloat cc_default.
Definition rf:=Evalof(Evar QS._renorm_factor rf_ty)rf_ty.
Definition renorm_call a:=Ecall rf(Econs a Enil)tfloat.
Definition skey:Key:=(QS._s,0%nat).
Lemma renorm_pure_call:forall original e bp mb mp m ready a,
 Live original e bp mb mp m ready->Formula ready a->
 exists x,pure_call QE.ge e m(renorm_call a)(Internal QS.f_renorm_factor)[Vsingle x]tfloat.
Proof.
 intros original e bp mb mp m ready a L F;destruct(formula_eval _ _ _ _ _ _ _ _ L F)as[x X];exists x.
 assert(NONE:e!QS._renorm_factor=None)by(apply(loc_none _ _ _ _ (lv_locals L));vm_compute;intuition discriminate).
 exists rf,(Econs a Enil),(Vptr 58%positive Ptrofs.zero),(Econs(Eval(Vsingle x)tfloat)Enil).
 split;[reflexivity|];split;[reflexivity|];split.
 - cbn[simple_args];rewrite(formula_simple _ _ F);reflexivity.
 - split.
   + unfold rf;cbn[pure_rval pure_lval];rewrite NONE;reflexivity.
   + split.
     * cbn[pure_args];rewrite X,(formula_type _ _ F);reflexivity.
     * eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cconv:=cc_default);try reflexivity;constructor;[reflexivity|constructor].
Qed.
Theorem renorm_assignment_total:forall original e bp mb mp m ready a Q cont,
 Live original e bp mb mp m ready->Formula ready a->
 (forall mf,Live original e bp mb mp mf(skey::ready)->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize Sskip cont e mf))->
 Total.total QE.ge Q(State QS.f_float_rmat_reorthogonalize(Sdo(Eassign(Evar QS._s tfloat)(renorm_call a)tfloat))cont e m).
Proof.
 intros original e bp mb mp m ready a Q cont L F END.
 assert(VK:Valid skey)by(vm_compute;auto).
 destruct(lv_has L skey VK)as[bn LOOK].
 assert(SLOOK:e!QS._s=Some(bn,tfloat))by exact LOOK.
 destruct(renorm_pure_call _ _ _ _ _ _ _ _ L F)as[x PC].
 destruct(Renorm.renorm_total m x)as[res CALL].
 apply Control.do_total.
 eapply CallAssign.assignment_call_prefix_total with(Slot:=local_slot QS._s bn)(b:=bn)(p:=Ptrofs.zero)
 (fd:=Internal QS.f_renorm_factor)(args:=[Vsingle x])(res:=res).
 - eapply local_slot_data;eauto.
 - intros;eapply local_slot_lred;eauto.
 - intros;eapply local_slot_rred;eauto.
 - exists(Evar QS._s tfloat),(renorm_call a);split;[reflexivity|];split;[left;reflexivity|exact PC].
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - exact(CALL Q).
 - intros mf FR;pose proof(live_frame _ _ _ _ _ _ _ L FR)as LF.
   destruct(Mem.valid_access_store mf Mfloat32 bn(key_offset skey)(Vsingle res)(key_access original e mf ds skey bn(lv_locals LF)LOOK VK))as[ms ST].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact ST|].
   apply END;eapply live_local_store;eauto.
Qed.
""")
(d/'Plans.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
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
""")
