From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Locals Live Expressions Slots CallAssign SoftwareSqrt.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition sqrt_ty:=Tfunction[tfloat]tfloat cc_default.
Definition sqrt_rf:=Evalof(Evar QS._five_sqrtf sqrt_ty)sqrt_ty.
Definition sqrt_call a:=Ecall sqrt_rf(Econs a Enil)tfloat.
Lemma sqrt_pure_call:forall original e sq sw qb qp wb wp m ready a ty,
 Live original e sq sw qb qp wb wp m ready->RHS ready a ty->
 exists x,CallPrefix.pure_call QE.ge e m(sqrt_call a)(Internal QS.f_five_sqrtf)[Vsingle x]tfloat.
Proof.
 intros original e sq sw qb qp wb wp m ready a ty L R.
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ L R)as[v[SV RV]].
 destruct(scalar_cast _ _ SV)as[x CAST];exists x.
 assert(NONE:e!QS._five_sqrtf=None).
 { apply(loc_none _ _ _ _ (lv_locals L));vm_compute;intuition discriminate. }
 exists sqrt_rf,(Econs a Enil),(Vptr 57%positive Ptrofs.zero),(Econs(Eval v ty)Enil).
 split;[reflexivity|];split;[reflexivity|];split.
 - cbn[CallPrefix.simple_args];rewrite(rhs_simple _ _ _ R);reflexivity.
 - split.
   + unfold sqrt_rf;cbn[pure_rval pure_lval];rewrite NONE;reflexivity.
   + split.
     * cbn[CallPrefix.pure_args];rewrite RV,(rhs_type _ _ _ R);reflexivity.
     * eapply red_call with(tyargs:=[tfloat])(tyres:=tfloat)(cconv:=cc_default);try reflexivity.
       constructor;[apply CAST|constructor].
Qed.
Theorem sqrt_assignment_total:forall original e sq sw qb qp wb wp m ready id a ty Q k,
 Live original e sq sw qb qp wb wp m ready->In id scalars->RHS ready a ty->
 (forall mf,Live original e sq sw qb qp wb wp mf(id::ready)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat(Sdo(Eassign(Evar id tfloat)(sqrt_call a)tfloat))k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready id a ty Q k L IN R END.
 destruct(lv_has L id IN)as[bn LOOK].
 destruct(sqrt_pure_call _ _ _ _ _ _ _ _ _ _ _ _ L R)as[x PC].
 apply Control.do_total.
 eapply CallAssign.assignment_call_prefix_total with(Slot:=local_slot id bn)(b:=bn)(p:=Ptrofs.zero)
 (fd:=Internal QS.f_five_sqrtf)(args:=[Vsingle x])(res:=SoftwareSqrt.Result x).
 - eapply local_slot_data;eauto.
 - intros;eapply local_slot_lred;eauto.
 - intros;eapply local_slot_rred;eauto.
 - exists(Evar id tfloat),(sqrt_call a);split;[reflexivity|];split;[left;reflexivity|exact PC].
 - rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
 - intros base BASE NEXT;apply SoftwareSqrt.helper_total;[exact BASE|].
   intros mf ACCESS LOADS BYTES;apply NEXT;constructor;[exact ACCESS|].
   intros ch b ofs VA;apply LOADS;eapply access_valid;exact VA.
 - intros mf FR;pose proof(live_frame _ _ _ _ _ _ _ _ _ _ _ L FR)as LF.
   destruct(Mem.valid_access_store mf Mfloat32 bn 0(Vsingle(SoftwareSqrt.Result x))
   (local_access original e mf ds id bn tfloat Mfloat32(lv_locals LF)LOOK eq_refl))as[ms ST].
   exists ms;split;[rewrite Ptrofs.unsigned_zero;exact ST|].
   apply END;eapply live_local_store;eauto.
Qed.
Print Assumptions sqrt_assignment_total.
