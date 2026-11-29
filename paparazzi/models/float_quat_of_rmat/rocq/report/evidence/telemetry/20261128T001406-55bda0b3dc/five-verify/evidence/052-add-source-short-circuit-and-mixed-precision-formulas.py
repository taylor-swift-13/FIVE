
from pathlib import Path
d=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
old=Path('paparazzi/models/stab_sp_to_eulers_i/rocq/support/EntryControl.v').read_text()
first=old[:old.index('Lemma paren_context_split')]
true=first.replace('seqor','seqand').replace('false','true').replace('Int.zero','Int.one')
true=true.replace('From PprzTrigInitSupport Require Import Control SideEffects.','From PprzTrigInitSupport Require Import Control SideEffects.\nFrom FiveStabEulerSupport Require Import EntryControl.')
a=first.index('Theorem pure_seqor_false_total');false=first[a:].replace('seqor','seqand')
false=false.replace('ExprState f(Eparen b type_bool tint)k e m','ExprState f(Eval(Vint Int.zero)tint)k e m')
paren=old[old.index('Theorem pure_paren_zero_total'):].replace('pure_paren_zero_total','pure_paren_one_total').replace('Int.zero','Int.one')
(d/'ShortCircuit.v').write_text(true+'\n'+false+'\n'+paren)
(d/'Expressions.v').write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Locals Live Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Definition read_local(id:ident):=Evalof(Evar id tfloat)tfloat.
Lemma pure_binary:forall e m op a b ty va vb,
 pure_rval QE.ge e m a=Some va->pure_rval QE.ge e m b=Some vb->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op va(typeof a)vb(typeof b)m.
Proof. intros;cbn[pure_rval];fold(pure_rval QE.ge e m);rewrite H,H0;reflexivity. Qed.
Lemma float_bin:forall e m op a b x y ty,typeof a=tfloat->typeof b=tfloat->
 pure_rval QE.ge e m a=Some(Vsingle x)->pure_rval QE.ge e m b=Some(Vsingle y)->
 pure_rval QE.ge e m(Ebinop op a b ty)=sem_binary_operation QE.ge op(Vsingle x)tfloat(Vsingle y)tfloat m.
Proof. intros;rewrite pure_binary with(va:=Vsingle x)(vb:=Vsingle y);[rewrite H,H0;reflexivity|assumption|assumption]. Qed.
Inductive Formula(ready:list ident):expr->Prop:=
| form_local:forall id,In id ready->Formula ready(read_local id)
| form_matrix:forall i,(i<9)%nat->Formula ready(Evalof(cell i)tfloat)
| form_bin:forall op a b,In op[Oadd;Osub;Omul;Odiv]->Formula ready a->Formula ready b->Formula ready(Ebinop op a b tfloat)
| form_add_one:forall a,Formula ready a->Formula ready(Ebinop Oadd a(Eval(Vint(Int.repr 1))tint)tfloat).
Lemma formula_type:forall ready a,Formula ready a->typeof a=tfloat.
Proof. intros ready a F;destruct F;reflexivity. Qed.
Lemma formula_simple:forall ready a,Formula ready a->simple a=true.
Proof. intros ready a F;induction F;try reflexivity;cbn[simple];rewrite ?IHF,?IHF1,?IHF2;reflexivity. Qed.
Lemma formula_eval:forall original e sq sw qb qp wb wp m ready a,
 Live original e sq sw qb qp wb wp m ready->Formula ready a->
 exists x,pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros original e sq sw qb qp wb wp m ready a L F;induction F.
 - destruct(lv_ready L id H)as[b[x[LOOK LOAD]]];exists x;unfold read_local;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto.
 - destruct(m_read _ _ _ (lv_mm L)i H)as[x LD];exists x;eapply matrix_read;eauto using lv_wlook,lv_wptr,m_bound,lv_mm.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst op.
   all:eexists;rewrite float_bin with(x:=x)(y:=y);try solve[eapply formula_type;eassumption];try eassumption;reflexivity.
 - destruct IHF as[x X];exists(Float32.add x(Float32.of_int(Int.repr 1))).
   rewrite pure_binary with(va:=Vsingle x)(vb:=Vint(Int.repr 1));try reflexivity;[rewrite(formula_type _ _ F);reflexivity|exact X].
Qed.
Inductive RHS(ready:list ident):expr->type->Prop:=
| rhs_float:forall a,Formula ready a->RHS ready a tfloat
| rhs_mixed:forall bits op a,In op[Oadd;Omul]->Formula ready a->
 RHS ready(Ebinop op(Eval(Vfloat(Float.of_bits(Int64.repr bits)))tdouble)a tdouble)tdouble.
Inductive ScalarValue:type->val->Prop:=
| scalar_single:forall x,ScalarValue tfloat(Vsingle x)
| scalar_double:forall x,ScalarValue tdouble(Vfloat x).
Lemma rhs_type:forall ready a ty,RHS ready a ty->typeof a=ty.
Proof. intros ready a ty R;destruct R;[apply formula_type;assumption|reflexivity]. Qed.
Lemma rhs_simple:forall ready a ty,RHS ready a ty->simple a=true.
Proof. intros ready a ty R;destruct R;[apply formula_simple;assumption|cbn[simple];rewrite(formula_simple _ _ H0);reflexivity]. Qed.
Lemma rhs_eval:forall original e sq sw qb qp wb wp m ready a ty,
 Live original e sq sw qb qp wb wp m ready->RHS ready a ty->
 exists v,ScalarValue ty v/\pure_rval QE.ge e m a=Some v.
Proof.
 intros original e sq sw qb qp wb wp m ready a ty L R;destruct R.
 - destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ L H)as[x X];exists(Vsingle x);split;[constructor|exact X].
 - destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ L H0)as[x X].
   destruct H as[EQ|[EQ|BAD]];try contradiction;subst op.
   all:eexists;split;[constructor|];rewrite pure_binary with(va:=Vfloat(Float.of_bits(Int64.repr bits)))(vb:=Vsingle x);try reflexivity;[rewrite(formula_type _ _ H0);reflexivity|exact X].
Qed.
Lemma scalar_cast:forall ty v,ScalarValue ty v->exists x,forall m,sem_cast v ty tfloat m=Some(Vsingle x).
Proof. intros ty v V;destruct V;[exists x|exists(Float32.of_double x)];reflexivity. Qed.
Theorem local_assignment_total:forall original e sq sw qb qp wb wp m ready id rhs ty Q k,
 Live original e sq sw qb qp wb wp m ready->In id scalars->RHS ready rhs ty->
 (forall mf,Live original e sq sw qb qp wb wp mf(id::ready)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat(Sdo(Eassign(Evar id tfloat)rhs tfloat))k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready id rhs ty Q k L IN R END.
 destruct(lv_has L id IN)as[b LOOK].
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ L R)as[v[SV RV]].
 destruct(scalar_cast _ _ SV)as[x CAST].
 destruct(Mem.valid_access_store m Mfloat32 b 0(Vsingle x)(local_access original e m ds id b tfloat Mfloat32(lv_locals L)LOOK eq_refl))as[mf ST].
 assert(LV:PureDenotation.pure_lval QE.ge e m(Evar id tfloat)=Some(b,Ptrofs.zero,Full)).
 { cbn[PureDenotation.pure_lval];rewrite LOOK,dec_eq_true;reflexivity. }
 change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite(rhs_simple _ _ _ R);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true,LV,RV.
   unfold commit;rewrite(rhs_type _ _ _ R),CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite ST;reflexivity.
 - apply END;eapply live_local_store;eauto.
Qed.
Theorem output_assignment_total:forall original e sq sw qb qp wb wp m ready i rhs ty Q k,
 Live original e sq sw qb qp wb wp m ready->(i<4)%nat->RHS ready rhs ty->
 (forall mf,Live original e sq sw qb qp wb wp mf ready->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat(Sdo(Eassign(field i)rhs tfloat))k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready i rhs ty Q k L I R END.
 destruct(rhs_eval _ _ _ _ _ _ _ _ _ _ _ _ L R)as[v[SV RV]].
 destruct(scalar_cast _ _ SV)as[x CAST].
 pose proof(field_location _ _ _ _ _ _ (lv_qlook L)(lv_qptr L)I)as LV.
 destruct(Mem.valid_access_store m Mfloat32 qb(offset qp i)(Vsingle x)(q_write _ _ _ (lv_qm L)i I))as[mf ST].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite(rhs_simple _ _ _ R);reflexivity.
 - cbn[atomic_eval typeof];rewrite dec_eq_true.
   change(PureDenotation.pure_lval QE.ge e m(field i)=Some(qb,Ptrofs.add qp(Ptrofs.repr(4*Z.of_nat i)),Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
   rewrite LV,RV;unfold commit;rewrite(rhs_type _ _ _ R),CAST.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite address_unsigned by(eauto using q_bound,lv_qm).
   rewrite zle_true;[rewrite ST;reflexivity|].
   cbn[size_chunk];unfold offset;pose proof(q_bound _ _ _ (lv_qm L));lia.
 - apply END;eapply live_output_store;eauto.
Qed.
""")
