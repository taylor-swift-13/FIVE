
from pathlib import Path
p=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Body.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveQuatIntegrateProof Require Import Memory Rates Locals Live Init Expressions.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveQuatIntegrate.Source.
Module QE:=FiveQuatIntegrate.Execution.
Definition delta_id(i:nat):ident:=match i with 0=>QS._dp|1=>QS._dq|_=>QS._dr end.
Definition half:=Eval(Vfloat(Float.of_bits(Int64.repr 4602678819172646912)))tdouble.
Definition delta_rhs i:=Ebinop Omul(Ebinop Omul half(read_local QS._dt)tdouble)(Evalof(rate_field i)tfloat)tdouble.
Definition mul a b:=Ebinop Omul a b tfloat.
Definition add a b:=Ebinop Oadd a b tfloat.
Definition sub a b:=Ebinop Osub a b tfloat.
Definition output_rhs(i:nat):=
 let qi:=read_local QS._qi in let qx:=read_local QS._qx in
 let qy:=read_local QS._qy in let qz:=read_local QS._qz in
 let dp:=read_local QS._dp in let dq:=read_local QS._dq in let dr:=read_local QS._dr in
 match i with
 |0=>sub(sub(sub qi(mul dp qx))(mul dq qy))(mul dr qz)
 |1=>sub(add(add(mul dp qi)qx)(mul dr qy))(mul dq qz)
 |2=>add(add(sub(mul dq qi)(mul dr qx))qy)(mul dp qz)
 |_=>add(sub(add(mul dr qi)(mul dq qx))(mul dp qy))qz
 end.
Definition output_stmt i:=Sdo(Eassign(field i)(output_rhs i)tfloat).
Definition outputs:=Ssequence(output_stmt 0)(Ssequence(output_stmt 1)(Ssequence(output_stmt 2)(output_stmt 3))).
Definition cache_stmt i:=Sdo(Eassign(Evar(field_id i)tfloat)(Evalof(field i)tfloat)tfloat).
Definition delta_stmt i:=Sdo(Eassign(Evar(delta_id i)tfloat)(delta_rhs i)tfloat).
Definition body:=
 Ssequence(cache_stmt 0)(Ssequence(cache_stmt 1)(Ssequence(cache_stmt 2)(Ssequence(cache_stmt 3)
 (Ssequence(delta_stmt 0)(Ssequence(delta_stmt 1)(Ssequence(delta_stmt 2)outputs)))))).
Lemma body_shape:fn_body QS.f_float_quat_integrate_fi=body.
Proof. reflexivity. Qed.
Lemma cache_total:forall original e sq sw qb qp wb wp m ready i Q k,
 Live original e sq sw qb qp wb wp m ready->Frame original m->(i<4)%nat->
 (forall mf,Live original e sq sw qb qp wb wp mf(field_id i::ready)->Frame original mf->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi(cache_stmt i)k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready i Q k L FR I END.
 destruct(q_read _ _ _ (lv_qm L)i I)as[x LD].
 unfold cache_stmt;eapply local_assignment_total with(v:=Vsingle x)(x:=x).
 - exact L.
 - exact FR.
 - destruct i as[|[|[|[|i]]]];try lia;cbn[field_id scalars In];auto 20.
 - unfold field,qread;reflexivity.
 - eapply field_read;[exact(lv_qlook L)|exact(lv_qptr L)|exact I|exact(q_bound _ _ _ (lv_qm L))|exact LD].
 - reflexivity.
 - exact END.
Qed.
Lemma delta_total:forall original e sq sw qb qp wb wp m ready i Q k,
 Live original e sq sw qb qp wb wp m ready->Frame original m->RMemory original wb wp->
 In QS._dt ready->(i<3)%nat->
 (forall mf,Live original e sq sw qb qp wb wp mf(delta_id i::ready)->Frame original mf->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_integrate_fi(delta_stmt i)k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready i Q k L FR RM DT I END.
 pose proof(r_after_frame _ _ _ _ FR RM)as CUR.
 destruct(r_read _ _ _ CUR i I)as[x LD].
 destruct(lv_ready L QS._dt DT)as[sd[d[LOOK DLOAD]]].
 assert(D:pure_rval QE.ge e m(read_local QS._dt)=Some(Vsingle d)).
 { unfold read_local;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto. }
 assert(R:pure_rval QE.ge e m(Evalof(rate_field i)tfloat)=Some(Vsingle x)).
 { eapply rates_read;[exact(lv_wlook L)|exact(lv_wptr L)|exact I|exact(r_bound _ _ _ CUR)|exact LD]. }
 set(value:=Float.mul(Float.mul(Float.of_bits(Int64.repr 4602678819172646912))(Float.of_single d))(Float.of_single x)).
 assert(RV:pure_rval QE.ge e m(delta_rhs i)=Some(Vfloat value)).
 { unfold delta_rhs,value;eapply mixed_mul;try reflexivity.
   - eapply mixed_mul;try reflexivity;exact D.
   - exact R. }
 unfold delta_stmt;eapply local_assignment_total with(v:=Vfloat value)(x:=Float.to_single value).
 - exact L.
 - exact FR.
 - destruct i as[|[|[|i]]];try lia;cbn[delta_id scalars In];auto 20.
 - unfold delta_rhs,half,read_local,rate_field,wread;reflexivity.
 - exact RV.
 - reflexivity.
 - exact END.
Qed.
Lemma output_formula:forall i,(i<4)%nat->Formula scalars(output_rhs i).
Proof.
 intros i I;destruct i as[|[|[|[|i]]]];try lia;unfold output_rhs,mul,add,sub;
 repeat first[eapply form_bin;[cbn;tauto| |]|apply form_local;cbn[scalars In];auto 20].
Qed.
Lemma outputs_total:forall original e sq sw qb qp wb wp m,
 Live original e sq sw qb qp wb wp m scalars->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_integrate_fi outputs Kstop e m).
Proof.
 intros original e sq sw qb qp wb wp m L.
 assert(FIN:forall mf,Live original e sq sw qb qp wb wp mf scalars->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_integrate_fi Sskip Kstop e mf)).
 { intros mf LF;destruct(free_locals _ _ _ _ (lv_locals LF))as[fin FREE].
   eapply Control.skip_call_total;[exact I|exact FREE|constructor;exact I]. }
 unfold outputs,output_stmt;apply Control.sequence_total.
 eapply output_assignment_total;[exact L|lia|apply output_formula;lia|].
 intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply output_assignment_total;[exact L1|lia|apply output_formula;lia|].
 intros m2 L2;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply output_assignment_total;[exact L2|lia|apply output_formula;lia|].
 intros m3 L3;apply Control.skip_sequence_total.
 eapply output_assignment_total;[exact L3|lia|apply output_formula;lia|exact FIN].
Qed.
Lemma body_total:forall original e sq sw qb qp wb wp m,
 Live original e sq sw qb qp wb wp m[QS._dt]->Frame original m->RMemory original wb wp->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_integrate_fi body Kstop e m).
Proof.
 intros original e sq sw qb qp wb wp m L F R.
 unfold body;apply Control.sequence_total.
 eapply cache_total;[exact L|exact F|lia|];intros m1 L1 F1;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply cache_total;[exact L1|exact F1|lia|];intros m2 L2 F2;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply cache_total;[exact L2|exact F2|lia|];intros m3 L3 F3;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply cache_total;[exact L3|exact F3|lia|];intros m4 L4 F4;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply delta_total;[exact L4|exact F4|exact R|cbn;auto|lia|];intros m5 L5 F5;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply delta_total;[exact L5|exact F5|exact R|cbn;auto|lia|];intros m6 L6 F6;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply delta_total;[exact L6|exact F6|exact R|cbn;auto|lia|];intros m7 L7 F7;apply Control.skip_sequence_total.
 eapply outputs_total;eapply live_weaken;[exact L7|].
 unfold incl;intros id IN;cbn[scalars field_id delta_id In]in *;tauto.
Qed.
Theorem entry_total:forall original qb qp wb wp dt,
 QMemory original qb qp->RMemory original wb wp->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr qb qp;Vptr wb wp;Vsingle dt]original).
Proof.
 intros original qb qp wb wp dt Q R.
 destruct(initialize original qb qp wb wp dt Q R)as[e[ma[m[sq[sw[AL[BIND[L F]]]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;eapply body_total;[exact L|exact F|exact R].
Qed.
Print Assumptions entry_total.
""")
