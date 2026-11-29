From Stdlib Require Import List ZArith Lia.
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
 - intros mf FR;pose proof(live_frame original e bp mb mp m mf ready L FR)as LF.
   destruct(Mem.valid_access_store mf Mfloat32 bn(key_offset skey)(Vsingle res)(key_access original e mf ds skey bn(lv_locals LF)LOOK VK))as[ms ST].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact ST|].
   apply END;eapply live_local_store;eauto.
Qed.
