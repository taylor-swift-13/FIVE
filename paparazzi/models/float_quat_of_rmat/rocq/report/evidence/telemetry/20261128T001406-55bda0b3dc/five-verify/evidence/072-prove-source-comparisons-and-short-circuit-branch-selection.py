
from pathlib import Path
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support/Conditions.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveStabEulerSupport Require Import EntryControl.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Live Expressions ShortCircuit Syntax.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Inductive Compare(ready:list ident):expr->Prop:=
| cmp_fields:forall a b,Formula ready a->Formula ready b->Compare ready(Ebinop Ogt a b tint)
| cmp_zero:forall a,Formula ready a->Compare ready(Ebinop Ogt a(Eval(Vint(Int.repr 0))tint)tint).
Lemma compare_eval:forall original e sq sw qb qp wb wp m ready cond,
 Live original e sq sw qb qp wb wp m ready->Compare ready cond->
 exists choice,simple cond=true/\typeof cond=tint/\pure_rval QE.ge e m cond=Some(Val.of_bool choice).
Proof.
 intros original e sq sw qb qp wb wp m ready cond L C;destruct C.
 - destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ L H)as[x X].
   destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ L H0)as[y Y].
   exists(Float32.cmp Cgt x y);split.
   + cbn[simple];rewrite(formula_simple _ _ H),(formula_simple _ _ H0);reflexivity.
   + split;[reflexivity|];rewrite float_bin with(x:=x)(y:=y);try reflexivity;try eapply formula_type;eauto.
 - destruct(formula_eval _ _ _ _ _ _ _ _ _ _ _ L H)as[x X].
   exists(Float32.cmp Cgt x(Float32.of_int(Int.repr 0)));split.
   + cbn[simple];rewrite(formula_simple _ _ H);reflexivity.
   + split;[reflexivity|];rewrite pure_binary with(va:=Vsingle x)(vb:=Vint(Int.repr 0));try reflexivity;[rewrite(formula_type _ _ H);reflexivity|exact X].
Qed.
Lemma simple_if_total:forall original e sq sw qb qp wb wp m ready cond yes no Q k,
 Live original e sq sw qb qp wb wp m ready->Compare ready cond->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat yes k e m)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat no k e m)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat(Sifthenelse cond yes no)k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready cond yes no Q k L C YES NO.
 destruct(compare_eval _ _ _ _ _ _ _ _ _ _ _ L C)as[choice[SI[TY EV]]].
 eapply Control.if_pure_total with(v:=Val.of_bool choice)(choice:=choice).
 - exact SI.
 - exact EV.
 - rewrite TY;destruct choice;reflexivity.
 - destruct choice;assumption.
Qed.
Lemma and_if_total:forall original e sq sw qb qp wb wp m ready a b yes no Q k,
 Live original e sq sw qb qp wb wp m ready->Compare ready a->Compare ready b->quiet_expr b=true->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat yes k e m)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat no k e m)->
 Total.total QE.ge Q(State QS.f_float_quat_of_rmat(Sifthenelse(Eseqand a b tint)yes no)k e m).
Proof.
 intros original e sq sw qb qp wb wp m ready a b yes no Q k L A B QB YES NO.
 destruct(compare_eval _ _ _ _ _ _ _ _ _ _ _ L A)as[ca[SA[TA EA]]].
 destruct(compare_eval _ _ _ _ _ _ _ _ _ _ _ L B)as[cb[SB[TB EB]]].
 apply Control.if_start_total;destruct ca,cb.
 - eapply pure_seqand_true_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply pure_paren_one_total;[exact SB|exact EB|exact TB|].
   eapply Control.if_value_total with(choice:=true);[reflexivity|exact YES].
 - eapply pure_seqand_true_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply pure_paren_zero_total;[exact SB|exact EB|exact TB|].
   eapply Control.if_value_total with(choice:=false);[reflexivity|exact NO].
 - eapply pure_seqand_false_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply Control.if_value_total with(choice:=false);[reflexivity|exact NO].
 - eapply pure_seqand_false_total;[exact SA|exact EA|exact TA|exact QB|].
   eapply Control.if_value_total with(choice:=false);[reflexivity|exact NO].
Qed.
Lemma cond0_compare:Compare[QS._tr]cond0.
Proof. unfold cond0;apply cmp_zero;apply form_local;cbn;auto. Qed.
Lemma cond2_compare:Compare[QS._tr]cond2.
Proof. unfold cond2;apply cmp_fields;[apply(form_matrix 4 ltac:(lia))|apply(form_matrix 8 ltac:(lia))]. Qed.
""")
