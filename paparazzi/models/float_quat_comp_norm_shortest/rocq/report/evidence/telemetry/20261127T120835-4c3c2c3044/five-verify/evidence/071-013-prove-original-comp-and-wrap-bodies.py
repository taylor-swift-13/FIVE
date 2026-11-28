
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Algebra.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveQuatCompProof Require Import QuatMemory Locals Frame Pointers Fields.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatComp.Source.
Module QE:=FiveQuatComp.Execution.
Definition sequence4(a:nat->expr):=
 Ssequence(Sdo(a 0))(Ssequence(Sdo(a 1))(Ssequence(Sdo(a 2))(Sdo(a 3)))).
Lemma sequence4_total:forall original e m xs target id p rhs Q f k,
 Context original e m xs target->In(id,(target,p))xs->
 (forall i,(i<4)%nat->Formula xs(rhs i))->
 (forall mf,Context original e mf xs target->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(sequence4(fun i=>Eassign(at_field id i)(rhs i)tfloat))k e m).
Proof.
 intros original e m xs target id p rhs Q f k C IN FORM END.
 unfold sequence4;apply Control.sequence_total.
 eapply assignment_total;[exact C|exact IN|lia|apply FORM;lia|].
 intros m1 C1;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply assignment_total;[exact C1|exact IN|lia|apply FORM;lia|].
 intros m2 C2;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply assignment_total;[exact C2|exact IN|lia|apply FORM;lia|].
 intros m3 C3;apply Control.skip_sequence_total.
 eapply assignment_total;[exact C3|exact IN|lia|apply FORM;lia|exact END].
Qed.
Lemma finish_context:forall original e m xs target Q f base,
 Context original e m xs target->is_call_cont base->
 (forall mf,Except original target mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(State f Sskip base e m).
Proof.
 intros original e m xs target Q f base C BASE END.
 destruct(free_except original target e m(vars xs)(ctx_locals _ _ _ _ _ C)(ctx_frame _ _ _ _ _ C))as[mf[FREE FR]].
 eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;exact FR].
Qed.
Definition comp_inputs bo po ba pa bb pb:Inputs:=
 [(QS._a2c,(bo,po));(QS._a2b,(ba,pa));(QS._b2c,(bb,pb))].
Definition av i:=Evalof(at_field QS._a2b i)tfloat.
Definition bv i:=Evalof(at_field QS._b2c i)tfloat.
Definition mul a b:=Ebinop Omul a b tfloat.
Definition add a b:=Ebinop Oadd a b tfloat.
Definition sub a b:=Ebinop Osub a b tfloat.
Definition comp_rhs(i:nat):=
 match i with
 |0%nat=>sub(sub(sub(mul(av 0)(bv 0))(mul(av 1)(bv 1)))(mul(av 2)(bv 2)))(mul(av 3)(bv 3))
 |1%nat=>sub(add(add(mul(av 0)(bv 1))(mul(av 1)(bv 0)))(mul(av 2)(bv 3)))(mul(av 3)(bv 2))
 |2%nat=>add(add(sub(mul(av 0)(bv 2))(mul(av 1)(bv 3)))(mul(av 2)(bv 0)))(mul(av 3)(bv 1))
 |_=>add(sub(add(mul(av 0)(bv 3))(mul(av 1)(bv 2)))(mul(av 2)(bv 1)))(mul(av 3)(bv 0))
 end.
Lemma comp_body:fn_body QS.f_float_quat_comp=
 sequence4(fun i=>Eassign(at_field QS._a2c i)(comp_rhs i)tfloat).
Proof. reflexivity. Qed.
Ltac solve_formula:=
 repeat first[
 apply form_neg |
 eapply form_bin;[cbn;tauto| |] |
 eapply form_field;[cbn;auto|lia]
 ].
Lemma comp_formula:forall bo po ba pa bb pb i,(i<4)%nat->
 Formula(comp_inputs bo po ba pa bb pb)(comp_rhs i).
Proof.
 intros;destruct i as[|[|[|[|i]]]];try lia;
 unfold comp_rhs,av,bv,mul,add,sub,comp_inputs;solve_formula.
Qed.
Theorem comp_total:forall original bo po ba pa bb pb,
 QMemory original bo po->QMemory original ba pa->QMemory original bb pb->
 forall Q base,is_call_cont base->
 (forall mf,Except original bo mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_comp)[Vptr bo po;Vptr ba pa;Vptr bb pb]base original).
Proof.
 intros original bo po ba pa bb pb O A B Q base BASE END.
 assert(OB:Objects original(comp_inputs bo po ba pa bb pb)).
 { intros id b p[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;assumption. }
 destruct(initial_context original(comp_inputs bo po ba pa bb pb)bo OB(q_valid _ _ _ O)
 ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[m[AL[BIND C]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite comp_body;eapply sequence4_total.
   + exact C.
   + left;reflexivity.
   + apply comp_formula.
   + intros mf CF;eapply finish_context;[exact CF|exact BASE|exact END].
Qed.
Definition wrap_inputs b p:Inputs:=[(QS._q,(b,p))].
Definition qv i:=Evalof(at_field QS._q i)tfloat.
Definition wrap_rhs i:=Eunop Oneg(qv i)tfloat.
Definition wrap_test:=Ebinop Olt(qv 0)(Eval(Vfloat(Float.of_bits(Int64.repr 0)))tdouble)tint.
Definition wrap_yes:=sequence4(fun i=>Eassign(at_field QS._q i)(wrap_rhs i)tfloat).
Lemma wrap_body:fn_body QS.f_float_quat_wrap_shortest=Sifthenelse wrap_test wrap_yes Sskip.
Proof. reflexivity. Qed.
Lemma pure_binary:forall e m op a b ty va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Lemma wrap_test_eval:forall original e m b p,Context original e m(wrap_inputs b p)b->
 exists choice,pure_rval QE.ge e m wrap_test=Some(Val.of_bool choice).
Proof.
 intros original e m b p C.
 destruct(ctx_rep _ _ _ _ _ C QS._q b p ltac:(left;reflexivity))as[bp[LOOK PTR]].
 pose proof(ctx_objects _ _ _ _ _ C QS._q b p ltac:(left;reflexivity))as QM.
 destruct(q_read _ _ _ QM 0 ltac:(lia))as[x LD].
 assert(R:pure_rval QE.ge e m(qv 0)=Some(Vsingle x)).
 { unfold qv;eapply Fields.read;eauto using q_bound;lia. }
 exists(Float.cmp Clt(Float.of_single x)(Float.of_bits(Int64.repr 0))).
 unfold wrap_test;rewrite pure_binary with(va:=Vsingle x)(vb:=Vfloat(Float.of_bits(Int64.repr 0)));try reflexivity;exact R.
Qed.
Theorem wrap_total:forall original b p,QMemory original b p->
 forall Q base,is_call_cont base->
 (forall mf,Except original b mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_wrap_shortest)[Vptr b p]base original).
Proof.
 intros original b p QM Q base BASE END.
 assert(OB:Objects original(wrap_inputs b p)).
 { intros id bb pp[EQ|BAD];try contradiction;inversion EQ;subst;exact QM. }
 destruct(initial_context original(wrap_inputs b p)b OB(q_valid _ _ _ QM)
 ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[m[AL[BIND C]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite wrap_body;destruct(wrap_test_eval _ _ _ _ _ C)as[choice TEST].
   eapply Control.if_pure_total with(v:=Val.of_bool choice)(choice:=choice).
   + reflexivity.
   + exact TEST.
   + destruct choice;reflexivity.
   + destruct choice.
     * unfold wrap_yes;eapply sequence4_total.
       -- exact C.
       -- left;reflexivity.
       -- intros i I;unfold wrap_rhs,qv;apply form_neg;eapply form_field;[left;reflexivity|exact I].
       -- intros mf CF;eapply finish_context;[exact CF|exact BASE|exact END].
     * eapply finish_context;[exact C|exact BASE|exact END].
Qed.
Print Assumptions comp_total.
Print Assumptions wrap_total.
""")
