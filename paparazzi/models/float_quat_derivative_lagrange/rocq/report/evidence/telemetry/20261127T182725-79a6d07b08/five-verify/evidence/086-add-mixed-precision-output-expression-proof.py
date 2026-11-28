
from pathlib import Path
d=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support')
head=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Expressions.v').read_text().split('Inductive Formula')[0]
head=head.replace('FiveQuatIntegrate','FiveQuatLagrange').replace('Memory Rates Locals Live Atomic','QuatMemory Rates Allocation Live Atomic Fields Pending')
body=r"""Inductive Formula:expr->Prop:=
 | form_local:Formula(read_local QS._c)
 | form_quat:forall i,(i<4)%nat->Formula(Evalof(QuatMemory.field i)tfloat)
 | form_rate:forall i,(i<3)%nat->Formula(Evalof(rate_field i)tfloat)
 | form_neg:forall a,Formula a->Formula(Eunop Oneg a tfloat)
 | form_bin:forall op a b,In op[Oadd;Osub;Omul]->Formula a->Formula b->Formula(Ebinop op a b tfloat).
Lemma formula_type:forall a,Formula a->typeof a=tfloat.
Proof. intros a F;destruct F;reflexivity. Qed.
Lemma formula_simple:forall a,Formula a->simple a=true.
Proof. intros a F;induction F;try reflexivity;cbn[simple];rewrite ?IHF,?IHF1,?IHF2;reflexivity. Qed.
Lemma formula_eval:forall original e so sr sq ob op rb rp qb qp m ready a,
 Live original e so sr sq ob op rb rp qb qp m ready->In QS._c ready->Formula a->
 exists x,pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros original e so sr sq ob op rb rp qb qp m ready a L IN F;induction F.
 - destruct(lv_ready L QS._c IN)as[b[x[LOOK LOAD]]];exists x;unfold read_local;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto.
 - destruct(q_read _ _ _ (lv_qm L)i H)as[x LD];exists x;eapply QuatMemory.field_read;eauto using lv_qlook,lv_qptr,q_bound,lv_qm.
 - destruct(r_read _ _ _ (lv_rm L)i H)as[x LD];exists x;eapply rates_read;eauto using lv_rlook,lv_rptr,r_bound,lv_rm.
 - destruct IHF as[x X];exists(Float32.neg x);cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite X,(formula_type _ F);reflexivity.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst op.
   all:eexists;rewrite float_bin with(x:=x)(y:=y);try solve[eapply formula_type;eassumption];try eassumption;reflexivity.
Qed.
Definition scaled a:=Ebinop Omul halfneg a tdouble.
Theorem output_assignment_total:forall original e so sr sq ob op rb rp qb qp m ready i rhs Q k,
 Live original e so sr sq ob op rb rp qb qp m ready->In QS._c ready->(i<4)%nat->Formula rhs->
 (forall mf,Live original e so sr sq ob op rb rp qb qp mf ready->
 Total.total QE.ge Q(State QS.f_float_quat_derivative_lagrange Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_derivative_lagrange
 (Sdo(Eassign(at_field QS._qd i)(scaled rhs)tfloat))k e m).
Proof.
 intros original e so sr sq ob op rb rp qb qp m ready i rhs Q k L IN I F END.
 destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ _ _ _ L IN F)as[x RV].
 pose proof(Fields.location _ _ _ _ _ _ _ (lv_olook L)(lv_optr L)I)as LV.
 assert(ER:pure_rval QE.ge e m(scaled rhs)=Some(Vfloat(Float.mul(Float.neg half)(Float.of_single x)))).
 { unfold scaled;apply mixed_mul;try reflexivity;[reflexivity|exact RV]. }
 destruct(Mem.valid_access_store m Mfloat32 ob(offset op i)
 (Vsingle(Float32.of_double(Float.mul(Float.neg half)(Float.of_single x))))
 (q_write _ _ _ (lv_om L)i I))as[mf ST].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle(Float32.of_double(Float.mul(Float.neg half)(Float.of_single x))))(mf:=mf).
 - cbn[atomic_expr simple scaled halfneg];rewrite(formula_simple _ F);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(at_field QS._qd i)=Some(ob,Ptrofs.add op(Ptrofs.repr(4*Z.of_nat i)),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m(scaled rhs)=Some(Vfloat(Float.mul(Float.neg half)(Float.of_single x)))))in ER.
   rewrite LV,ER;cbn[commit typeof scaled at_field].
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite address_unsigned by(eauto using q_bound,lv_om).
   rewrite zle_true;[rewrite ST;reflexivity|].
   cbn[size_chunk];unfold offset;pose proof(q_bound _ _ _ (lv_om L));lia.
 - apply END;eapply live_output_store;eauto.
Qed.
Theorem local_assignment_total:forall original e so sr sq ob op rb rp qb qp m ready id rhs v x Q k,
 Live original e so sr sq ob op rb rp qb qp m ready->Frame original m->
 In id scalars->simple rhs=true->pure_rval QE.ge e m rhs=Some v->
 sem_cast v(typeof rhs)tfloat m=Some(Vsingle x)->
 (forall mf,Live original e so sr sq ob op rb rp qb qp mf(id::ready)->Frame original mf->
 Total.total QE.ge Q(State QS.f_float_quat_derivative_lagrange Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_derivative_lagrange(Sdo(Eassign(Evar id tfloat)rhs tfloat))k e m).
Proof.
 intros original e so sr sq ob op rb rp qb qp m ready id rhs v x Q k L F IN SI RV CAST END.
 destruct(lv_has L id IN)as[b LOOK].
 destruct(Mem.valid_access_store m Mfloat32 b 0(Vsingle x)(local_access original e m id b tfloat Mfloat32 (lv_locals L)LOOK eq_refl))as[mf ST].
 assert(LV:PureDenotation.pure_lval QE.ge e m(Evar id tfloat)=Some(b,Ptrofs.zero,Full)).
 { cbn[PureDenotation.pure_lval];rewrite LOOK,dec_eq_true;reflexivity. }
 change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite SI;reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true,LV,RV.
   unfold commit;rewrite CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite ST;reflexivity.
 - destruct(live_local_store _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ L F IN LOOK ST)as[NEW FM];apply END;assumption.
Qed.
"""
body=body.replace('Float.of_single x)))))in ER','Float.of_single x))))in ER')
(d/'Expressions.v').write_text(head+body)
