From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveQuatLagrangeProof Require Import QuatMemory Rates Allocation Live Init Fields Pending Norm Expressions.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveQuatLagrange.Source.
Module QE:=FiveQuatLagrange.Execution.
Definition k_init:statement:=(Sdo (Eassign (Evar QS._K_LAGRANGE tfloat) (Eval (Vfloat (Float.of_bits (Int64.repr 4607182418800017408))) tdouble) tfloat)).
Definition c_init:statement:=(Sdo (Eassign (Evar QS._c tfloat) (Ebinop Odiv (Ebinop Omul (Evalof (Evar QS._K_LAGRANGE tfloat) tfloat) (Ebinop Osub (Eval (Vint (Int.repr 1)) tint) (Ecall (Evalof (Evar QS._float_quat_norm (Tfunction ((tptr (Tstruct QS._FloatQuat noattr)) :: nil) tfloat cc_default)) (Tfunction ((tptr (Tstruct QS._FloatQuat noattr)) :: nil) tfloat cc_default)) (Econs (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) Enil) tfloat) tfloat) tfloat) (Eunop Oneg (Eval (Vfloat (Float.of_bits (Int64.repr 4602678819172646912))) tdouble) tdouble) tdouble) tfloat)).
Definition norm_call:expr:=(Ecall (Evalof (Evar QS._float_quat_norm (Tfunction ((tptr (Tstruct QS._FloatQuat noattr)) :: nil) tfloat cc_default)) (Tfunction ((tptr (Tstruct QS._FloatQuat noattr)) :: nil) tfloat cc_default)) (Econs (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) Enil) tfloat).
Definition output_rhs(i:nat):expr:=match i with
|0%nat=>(Ebinop Oadd (Ebinop Oadd (Ebinop Oadd (Ebinop Omul (Evalof (Evar QS._c tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qi tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._p tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qx tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._q tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qy tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._r tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qz tfloat) tfloat) tfloat) tfloat)
|1%nat=>(Ebinop Oadd (Ebinop Osub (Ebinop Oadd (Ebinop Omul (Eunop Oneg (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._p tfloat) tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qi tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Evar QS._c tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qx tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._r tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qy tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._q tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qz tfloat) tfloat) tfloat) tfloat)
|2%nat=>(Ebinop Osub (Ebinop Oadd (Ebinop Oadd (Ebinop Omul (Eunop Oneg (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._q tfloat) tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qi tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._r tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qx tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Evar QS._c tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qy tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._p tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qz tfloat) tfloat) tfloat) tfloat)
|_=>(Ebinop Oadd (Ebinop Oadd (Ebinop Osub (Ebinop Omul (Eunop Oneg (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._r tfloat) tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qi tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._q tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qx tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._r (tptr (Tstruct QS._FloatRates noattr))) (tptr (Tstruct QS._FloatRates noattr))) (Tstruct QS._FloatRates noattr)) (Tstruct QS._FloatRates noattr)) QS._p tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qy tfloat) tfloat) tfloat) tfloat) (Ebinop Omul (Evalof (Evar QS._c tfloat) tfloat) (Evalof (Efield (Evalof (Ederef (Evalof (Evar QS._q (tptr (Tstruct QS._FloatQuat noattr))) (tptr (Tstruct QS._FloatQuat noattr))) (Tstruct QS._FloatQuat noattr)) (Tstruct QS._FloatQuat noattr)) QS._qz tfloat) tfloat) tfloat) tfloat)
end.
Definition output_stmt i:=Sdo(Eassign(at_field QS._qd i)(scaled(output_rhs i))tfloat).
Definition outputs:=Ssequence(output_stmt 0)(Ssequence(output_stmt 1)(Ssequence(output_stmt 2)(output_stmt 3))).
Definition body:=Ssequence k_init(Ssequence c_init outputs).
Lemma body_shape:fn_body QS.f_float_quat_derivative_lagrange=body.
Proof. reflexivity. Qed.
Lemma output_formula:forall i,(i<4)%nat->Formula(output_rhs i).
Proof.
 intros i I;destruct i as[|[|[|[|i]]]];try lia;unfold output_rhs;
 repeat first[
 apply form_local|
 apply(form_quat 0 ltac:(lia))|
 apply(form_quat 1 ltac:(lia))|
 apply(form_quat 2 ltac:(lia))|
 apply(form_quat 3 ltac:(lia))|
 apply(form_rate 0 ltac:(lia))|
 apply(form_rate 1 ltac:(lia))|
 apply(form_rate 2 ltac:(lia))|
 apply form_neg|
 eapply form_bin;[cbn;tauto| |]].
Qed.
Lemma norm_pure_call:forall original e so sr sq ob op rb rp qb qp m ready,
 Live original e so sr sq ob op rb rp qb qp m ready->
 CallPrefix.pure_call QE.ge e m norm_call(Internal QS.f_float_quat_norm)[Vptr qb qp]tfloat.
Proof.
 intros original e so sr sq ob op rb rp qb qp m ready L.
 assert(NONE:e!QS._float_quat_norm=None).
 { apply(Allocation.loc_none _ _ _ _ (lv_locals L));vm_compute;intuition discriminate. }
 unfold norm_call.
 eexists;eexists;exists(Vptr 58%positive Ptrofs.zero),(Econs(Eval(Vptr qb qp)qptr)Enil).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split.
 - cbn[pure_rval pure_lval];rewrite NONE;reflexivity.
 - split.
   + change((match pure_rval QE.ge e m qread with
      |Some v=>Some(Econs(Eval v qptr)Enil)|None=>None end)=Some(Econs(Eval(Vptr qb qp)qptr)Enil)).
     rewrite(QuatMemory.pointer_read _ _ _ _ _ (lv_qlook L)(lv_qptr L));reflexivity.
   + eapply red_call with(tyargs:=[qptr])(tyres:=tfloat)(cconv:=cc_default);try reflexivity.
     constructor;[reflexivity|constructor].
Qed.
Lemma coefficient_total:forall original e so sr sq ob op rb rp qb qp m ready Q k,
 Live original e so sr sq ob op rb rp qb qp m ready->Frame original m->In QS._K_LAGRANGE ready->
 (forall mf,Live original e so sr sq ob op rb rp qb qp mf(QS._c::ready)->Frame original mf->
 Total.total QE.ge Q(State QS.f_float_quat_derivative_lagrange Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_derivative_lagrange c_init k e m).
Proof.
 intros original e so sr sq ob op rb rp qb qp m ready Q k L FR IN END.
 destruct(lv_ready L QS._K_LAGRANGE IN)as[kb[kval[KLOOK KLOAD]]].
 destruct(lv_has L QS._c ltac:(cbn[scalars In];auto))as[cb CLOOK].
 destruct(Norm.norm_total m qb qp(lv_qm L))as[res CALL].
 unfold c_init;apply Control.do_total.
 eapply Pending.assignment_prefix_total with(kb:=kb)(kval:=kval)(cb:=cb)
 (fd:=Internal QS.f_float_quat_norm)(args:=[Vptr qb qp])(res:=res).
 - exact KLOOK.
 - exact KLOAD.
 - exact CLOOK.
 - eexists;eexists;eexists;split;[reflexivity|];split;[constructor|].
   apply w_div;[apply w_mul;[constructor|apply w_sub;apply w_call;apply norm_pure_call with(original:=original)(so:=so)(sr:=sr)(sq:=sq)(ob:=ob)(op:=op)(rb:=rb)(rp:=rp)(qb:=qb)(qp:=qp)(ready:=ready);exact L]|constructor].
 - exact(CALL Q).
 - intros mf x FM.
   pose proof(live_frame _ _ _ _ _ _ _ _ _ _ _ _ _ _ L FM)as LF.
   destruct(Mem.valid_access_store mf Mfloat32 cb 0(Vsingle x)
   (local_access original e mf QS._c cb tfloat Mfloat32(lv_locals LF)CLOOK eq_refl))as[ms ST].
   exists ms;split;[exact ST|].
   destruct(live_local_store original e so sr sq ob op rb rp qb qp mf ms ready QS._c cb x LF (frame_trans _ _ _ FR FM)ltac:(cbn[scalars In];auto)CLOOK ST)as[NEW FF].
   apply END;assumption.
Qed.
Lemma outputs_total:forall original e so sr sq ob op rb rp qb qp m ready,
 Live original e so sr sq ob op rb rp qb qp m ready->In QS._c ready->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_derivative_lagrange outputs Kstop e m).
Proof.
 intros original e so sr sq ob op rb rp qb qp m ready L IN.
 assert(FIN:forall mf,Live original e so sr sq ob op rb rp qb qp mf ready->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_derivative_lagrange Sskip Kstop e mf)).
 { intros mf LF;destruct(Allocation.free_locals _ _ _ _ (lv_locals LF))as[fin FREE].
   eapply Control.skip_call_total;[exact I|exact FREE|constructor;exact I]. }
 unfold outputs,output_stmt;apply Control.sequence_total.
 eapply output_assignment_total;[exact L|exact IN|lia|apply output_formula;lia|].
 intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply output_assignment_total;[exact L1|exact IN|lia|apply output_formula;lia|].
 intros m2 L2;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply output_assignment_total;[exact L2|exact IN|lia|apply output_formula;lia|].
 intros m3 L3;apply Control.skip_sequence_total.
 eapply output_assignment_total;[exact L3|exact IN|lia|apply output_formula;lia|exact FIN].
Qed.
Theorem entry_total:forall original ob op rb rp qb qp,
 QMemory original ob op->RMemory original rb rp->QMemory original qb qp->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr ob op;Vptr rb rp;Vptr qb qp]original).
Proof.
 intros original ob op rb rp qb qp O R Q.
 destruct(initialize original ob op rb rp qb qp O R Q)as[e[ma[m[so[sr[sq[AL[BIND[L F]]]]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;unfold body;apply Control.sequence_total.
   unfold k_init;eapply local_assignment_total with
   (v:=Vfloat(Float.of_bits(Int64.repr 4607182418800017408)))
   (x:=Float32.of_double(Float.of_bits(Int64.repr 4607182418800017408))).
   + exact L.
   + exact F.
   + cbn[scalars In];auto.
   + reflexivity.
   + reflexivity.
   + reflexivity.
   + intros m1 L1 F1;apply Control.skip_sequence_total;apply Control.sequence_total.
     eapply coefficient_total;[exact L1|exact F1|cbn;auto|].
     intros m2 L2 F2;apply Control.skip_sequence_total;eapply outputs_total;[exact L2|cbn;auto].
Qed.
Print Assumptions entry_total.
