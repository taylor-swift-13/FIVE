From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation.
From FiveGuidanceEntry Require Import StackCleanup.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified ControlRules.
From PaparazziMeanI Require Import Source Execution.
From MeanISupport Require Import MeanCore.
Import ListNotations.
Local Open Scope Z_scope.

Lemma total_if_certificate : forall ge0 f e a yes no k m v branch,
 value_certificate ge0 f e a m v m -> bool_val v(typeof a)m=Some branch ->
 total ge0(State f(if branch then yes else no)k e m) ->
 total ge0(State f(Sifthenelse a yes no)k e m).
Proof.
 intros ge0 f e a yes no k m v branch VC BV DONE.
 eapply total_unique;[right;apply step_ifthenelse_1|only_statement_step|].
 apply VC;eapply total_unique;[right;eapply step_ifthenelse_2;exact BV| |exact DONE].
 intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|].
 inversion SS;subst.
 match goal with BS:bool_val _ _ _=Some ?bb|-_=>rewrite BV in BS;injection BS as BE;subst bb end.
 reflexivity.
Qed.

Lemma return_total : forall old e m bp bn bs bi a v k,
 Frame old e m bp bn bs bi ->
 value_certificate ge F e a m v m ->
 sem_cast v(typeof a)(fn_return F)m=Some v -> call_cont k=Kstop ->
 total ge(State F(Sreturn(Some a))k e m).
Proof.
 intros old e m bp bn bs bi a v k FR VC CAST STOP.
 destruct(free_environment ge e m(fsep _ _ _ _ _ _ _ FR)(ffree _ _ _ _ _ _ _ FR))as[mf[FREE _]].
 eapply total_unique;[right;apply step_return_1|only_statement_step|].
 apply VC;eapply total_unique.
 - right;eapply step_return_2;[exact CAST|exact FREE].
 - intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|].
   inversion SS;subst.
   match goal with CS:sem_cast _ _ _ _=Some ?vv|-_=>rewrite CAST in CS;injection CS as VE;subst vv end.
   match goal with FF:Mem.free_list _ _=Some ?mm|-_=>rewrite FREE in FF;injection FF as ME;subst mm end.
   reflexivity.
 - rewrite STOP;apply total_return.
Qed.

Lemma zero_test_eval : forall e m bn,
 e!Source._n_elements=Some(bn,tuint) ->
 Mem.load Mint32 m bn 0=Some(Vint(Int.repr 0)) ->
 pure_rval ge e m ZeroTest=Some(Val.of_bool true).
Proof.
 intros e m bn EN LD.
 assert(RN:pure_rval ge e m N=Some(Vint(Int.repr 0)))by(unfold N;eapply local_read;eauto;reflexivity).
 unfold ZeroTest;cbn[pure_rval];rewrite RN;reflexivity.
Qed.
Lemma zero_test_bool : forall m,bool_val(Val.of_bool true)(typeof ZeroTest)m=Some true.
Proof. reflexivity. Qed.

Theorem empty_body_total : forall old e m bp bn bs bi,
 Frame old e m bp bn bs bi ->
 Mem.load Mint32 m bn 0=Some(Vint(Int.repr 0)) ->
 total ge(State F(fn_body F)Kstop e m).
Proof.
 intros old e m bp bn bs bi FR LD;rewrite body_shape;apply total_sequence.
 eapply total_if_certificate with(v:=Val.of_bool true)(branch:=true).
 - eapply pure_value_certificate;[reflexivity|eapply zero_test_eval;eauto using fn].
 - apply zero_test_bool.
 - eapply return_total;[exact FR| |reflexivity|reflexivity].
   eapply pure_value_certificate;reflexivity.
Qed.
Print Assumptions return_total.
Print Assumptions empty_body_total.
