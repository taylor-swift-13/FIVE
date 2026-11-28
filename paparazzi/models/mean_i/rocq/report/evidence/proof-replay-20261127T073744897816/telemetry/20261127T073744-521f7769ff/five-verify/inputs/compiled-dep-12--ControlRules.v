From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Values Memory Events Ctypes Cop Csyntax Csem Cstrategy Smallstep.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified.

Ltac only_statement_step :=
 intros t other[ES|SS];[inversion ES|inversion SS;subst;cbn[is_call_cont]in *;
 try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;
 try discriminate;try congruence;reflexivity].

Lemma total_for_value : forall ge f e test inc body k m v b,
 bool_val v(typeof test)m=Some b ->
 total ge(if b then State f body(Kfor3 test inc body k)e m else State f Sskip k e m) ->
 total ge(ExprState f(Eval v(typeof test))(Kfor2 test inc body k)e m).
Proof.
 intros ge f e test inc body k m v b BV NEXT;destruct b.
 - eapply total_unique.
   + right;eapply step_for_true;exact BV.
   + intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|inversion SS;subst;congruence].
   + exact NEXT.
 - eapply total_unique.
   + right;eapply step_for_false;exact BV.
   + intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|inversion SS;subst;congruence].
   + exact NEXT.
Qed.
Lemma total_for_enter : forall ge f e test inc body k m,
 total ge(ExprState f test(Kfor2 test inc body k)e m) ->
 total ge(State f(Sfor Sskip test inc body)k e m).
Proof. intros;eapply total_unique;[right;apply step_for|only_statement_step|exact H]. Qed.
Lemma total_for_increment : forall ge f e test inc body k m,
 total ge(State f inc(Kfor4 test inc body k)e m) ->
 total ge(State f Sskip(Kfor3 test inc body k)e m).
Proof. intros;eapply total_unique;[right;eapply step_skip_or_continue_for3;left;reflexivity|only_statement_step|exact H]. Qed.
Lemma total_for_repeat : forall ge f e test inc body k m,
 total ge(State f(Sfor Sskip test inc body)k e m) ->
 total ge(State f Sskip(Kfor4 test inc body k)e m).
Proof. intros;eapply total_unique;[right;apply step_skip_for4|only_statement_step|exact H]. Qed.

(** The body may contain its own loops. M keeps the facts needed by the
    increment. The variant decreases before the next condition test. *)
Theorem statement_for_skip : forall ge f e test inc body P B M Q variant,
 (forall m,P m -> exists v b,
   value_certificate ge f e test m v m /\ bool_val v(typeof test)m=Some b /\
   (b=true -> B m) /\ (b=false -> Q m)) ->
 (forall n,statement_total ge f e body
    (fun m=>P m /\ B m /\ variant m=n)(M n)) ->
 (forall n,statement_total ge f e inc(M n)
    (fun mf=>P mf /\ variant mf<n)) ->
 statement_total ge f e(Sfor Sskip test inc body)P Q.
Proof.
 intros ge f e test inc body P B M Q variant TEST BODY INC k m PRE POST.
 revert m PRE.
 apply(well_founded_induction(well_founded_ltof _ variant)
  (fun m=>P m -> total ge(State f(Sfor Sskip test inc body)k e m))).
 intros m IH PRE;destruct(TEST m PRE)as[v[b[VC[BV[TRUE FALSE]]]]].
 apply total_for_enter;apply VC;eapply total_for_value;[exact BV|].
 destruct b.
 - eapply BODY;[repeat split;eauto|].
   intros mb MID;apply total_for_increment;eapply INC;[exact MID|].
   intros mf[INV DEC];apply total_for_repeat;apply IH;auto.
 - apply POST;apply FALSE;reflexivity.
Qed.
Theorem statement_for_start : forall ge f e init test inc body P I Q,
 init<>Sskip -> statement_total ge f e init P I ->
 statement_total ge f e(Sfor Sskip test inc body)I Q ->
 statement_total ge f e(Sfor init test inc body)P Q.
Proof.
 unfold statement_total;intros ge f e init test inc body P I Q NE INIT LOOP k m PRE POST.
 eapply total_unique;[right;apply step_for_start;exact NE|only_statement_step|].
 eapply INIT;[exact PRE|intros mf INV;apply total_skip_seq;eapply LOOP;eauto].
Qed.
Print Assumptions statement_for_skip.
Print Assumptions statement_for_start.
