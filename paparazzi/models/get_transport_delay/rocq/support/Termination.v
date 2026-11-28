From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Values Memory Events Ctypes Csyntax Csem Cexec Cstrategy Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress AtomicDenotation.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified ExpressionRank.
From FivePaparazziGetTransportDelay Require Import Source.
From FivePaparazziGetTransportDelaySupport Require Import Inputs Expressions.
Lemma stuck_acc : terminates ge Stuckstate.
Proof. constructor;intros next[t[ES|SS]];inversion ES||inversion SS. Qed.
Lemma return_acc : forall v m,terminates ge(Returnstate v Kstop m).
Proof. intros;apply total_accessible;constructor. Qed.
Lemma atomic_acc : forall f a k e m,
 atomic_expr a=true ->
 (forall v ty mf,terminates ge(ExprState f(Eval v ty)k e mf)) ->
 terminates ge(ExprState f a k e m).
Proof.
 intros f;apply(well_founded_induction(well_founded_ltof _ expression_rank)
 (fun a=>forall k e m,atomic_expr a=true ->
 (forall v ty mf,terminates ge(ExprState f(Eval v ty)k e mf)) ->terminates ge(ExprState f a k e m))).
 intros a IH k e m AT POST;destruct(literal RV a)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[v[ty EQ]];subst a;apply POST.
 - constructor;intros next[t[ES|SS]].
   + destruct(atomic_estep ge f a k e m t next AT ES)as[->|[a'[mf[EQ[TT[AT' DEN]]]]]].
     * apply stuck_acc.
     * subst next;eapply IH;[unfold ltof;eapply expression_local_step_rank;exact ES|exact AT'|exact POST].
   + inversion SS;subst;cbn[literal]in LIT;discriminate.
Qed.
Lemma return_expr_acc : forall f a e m,
 atomic_expr a=true ->terminates ge(State f(Sreturn(Some a))Kstop e m).
Proof.
 intros f a e m AT;constructor;intros next[t[ES|SS]];[inversion ES|].
 inversion SS;subst;eapply atomic_acc;[exact AT|].
 intros v ty mf;constructor;intros next[t[ES|SS]].
 - exfalso;eapply value_no_estep;exact ES.
 - inversion SS;subst;apply return_acc.
Qed.
Lemma skip_return_acc : forall f e m,
 terminates ge(State f Sskip(Kseq(Sreturn(Some Return))Kstop)e m).
Proof.
 intros;constructor;intros next[t[ES|SS]];[inversion ES|];inversion SS;subst;
 cbn[is_call_cont]in *;try contradiction;repeat match goal with H:_ \/ _|-_=>destruct H end;try discriminate;
 apply return_expr_acc;reflexivity.
Qed.
Lemma body_acc : forall e m,
 terminates ge(State Source.f_get_transport_delay(fn_body Source.f_get_transport_delay)Kstop e m).
Proof.
 intros e m;rewrite source_body;constructor;intros next[t[ES|SS]];[inversion ES|];inversion SS;subst.
 constructor;intros next[t[ES|SS]];[inversion ES|];inversion SS;subst.
 eapply atomic_acc;[reflexivity|].
 intros v ty mf;constructor;intros next[t[ES|SS]].
 - exfalso;eapply value_no_estep;exact ES.
 - inversion SS;subst;apply skip_return_acc.
Qed.
Theorem all_args_termination : forall args m,terminates ge(entry args m).
Proof.
 intros;constructor;intros next[t[ES|SS]];[inversion ES|];unfold entry in SS;inversion SS;subst;apply body_acc.
Qed.
Theorem initialized_termination : forall args m,initialized_precondition args m ->terminates ge(entry args m).
Proof. intros;apply all_args_termination. Qed.
Print Assumptions initialized_termination.
