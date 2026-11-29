From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Values Memory Events Ctypes Cop Csyntax Csem Cstrategy Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress AtomicDenotation AtomicProgress.
From FivePaparazziUpdateMedianFilterFSupport Require Import ExpressionRank.

(** A finite proof tree for original Csem, with a constructor for EVERY
    successor. Existence of a successor is separate, so stuck states cannot
    acquire a certificate by a vacuous universal premise. This predicate is
    a proof device only; it never occurs in the caller precondition. *)
Inductive total (ge:genv) : Csem.state -> Prop :=
| total_return : forall v m, total ge(Returnstate v Kstop m)
| total_advance : forall s,
    (exists t next,Csem.step ge s t next) ->
    (forall t next,Csem.step ge s t next -> total ge next) -> total ge s.

Lemma return_nostep : forall ge v m t next,
 ~Csem.step ge(Returnstate v Kstop m)t next.
Proof. intros ge v m t next[ES|SS];inversion ES||inversion SS. Qed.
Lemma total_successor : forall ge s t next,
 total ge s -> Csem.step ge s t next -> total ge next.
Proof. intros ge s t next CERT STEP;inversion CERT;subst;eauto;exfalso;eapply return_nostep;eauto. Qed.
Theorem total_accessible : forall ge s,total ge s -> terminates ge s.
Proof.
 intros ge s CERT;induction CERT;unfold terminates in *;constructor;intros next[t STEP].
 - exfalso;eapply return_nostep;eauto.
 - eauto.
Qed.
Lemma total_progress : forall ge s,total ge s -> normal_return s \/ exists t next,Csem.step ge s t next.
Proof. intros ge s C;inversion C;subst;[left;unfold normal_return;eauto|auto]. Qed.
Theorem total_no_error : forall ge s,total ge s -> no_error ge s.
Proof.
 intros ge s C t reached PATH;assert(CR:total ge reached).
 { revert C;induction PATH;intros;auto;apply IHPATH;eapply total_successor;eauto. }
 intros[NR STOP];destruct(total_progress ge reached CR)as[DONE|[tr[next STEP]]];[contradiction|exact(STOP tr next STEP)].
Qed.
Theorem total_safe_termination : forall ge s,total ge s -> safe_termination ge s.
Proof. intros;split;eauto using total_no_error,total_accessible. Qed.

(** A compositional rule for flat assignments and pure expressions. The
    existing all-order denotation theorem preserves its result along every
    reduction order, and the syntax rank makes that reduction well founded. *)
Theorem atomic_total : forall ge f a k e m v mf,
 atomic_expr a=true -> atomic_eval ge e m a=Some(v,mf) ->
 total ge(ExprState f(Eval v(typeof a))k e mf) ->
 total ge(ExprState f a k e m).
Proof.
 intros ge f.
 apply(well_founded_induction(well_founded_ltof _ expression_rank)
   (fun a=>forall k e m v mf,atomic_expr a=true ->
    atomic_eval ge e m a=Some(v,mf) ->
    total ge(ExprState f(Eval v(typeof a))k e mf) ->
    total ge(ExprState f a k e m))).
 intros a IH k e m v mf AT EV DONE.
 destruct(literal RV a)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[v0[ty EQ]];subst a.
   cbn[atomic_eval pure_rval]in EV;inversion EV;subst;exact DONE.
 - apply total_advance.
   + pose proof(atomic_not_stuck ge e m a v mf AT EV)as NS.
     specialize(NS RV(fun x=>x)a(ctx_top RV)eq_refl).
     inversion NS;subst;try discriminate;
     eexists;eexists;left;eauto using step_lred,step_rred,Csem.step_call.
   + intros t next[ES|SS].
     * destruct(atomic_defined_estep ge f a k e m t next v mf AT EV ES)
       as[a'[m'[EQ[TT[AT' EV']]]]];subst next.
       refine(IH a' _ k e m' v mf AT' EV' _).
       -- unfold ltof;eapply expression_local_step_rank;exact ES.
       -- rewrite(expression_local_step_type _ _ _ _ _ _ _ _ _ _ _ _ ES);exact DONE.
     * inversion SS;subst;simpl in LIT;discriminate.
Qed.
Print Assumptions total_safe_termination.
Print Assumptions atomic_total.

Lemma total_unique : forall ge s next,
 Csem.step ge s E0 next ->
 (forall t other,Csem.step ge s t other -> other=next) ->
 total ge next -> total ge s.
Proof. intros;apply total_advance;[eauto|intros t other ST;rewrite(H0 t other ST);exact H1]. Qed.

Lemma value_context : forall from C,
 context from RV C -> forall a v ty,C a=Eval v ty ->
 from=RV /\ a=Eval v ty /\ forall z,C z=z.
Proof. intros from C CT a v ty EQ;inversion CT;subst;simpl in EQ;try discriminate;repeat split;auto. Qed.
Lemma value_no_estep : forall ge f v ty k e m t next,
 ~Csem.estep ge(ExprState f(Eval v ty)k e m)t next.
Proof.
 intros ge f v ty k e m t next ES;inversion ES;subst;
 match goal with CT:Csem.context ?from RV ?C,EQ:?C ?a=Eval v ty |- _=>
 destruct(value_context from C CT a v ty EQ)as[KIND[AE TOP]];
 try discriminate;subst a;subst end.
 - match goal with RR:rred _ _ _ _ _ _ |- _=>inversion RR end.
 - match goal with CR:callred _ _ _ _ _ _ |- _=>inversion CR end.
 - match goal with N:~imm_safe _ _ _ _ _ |- _=>apply N;constructor end.
Qed.

Definition value_certificate ge f e a m v mf : Prop :=
 forall k,total ge(ExprState f(Eval v(typeof a))k e mf) ->
 total ge(ExprState f a k e m).
Lemma atomic_value_certificate : forall ge f e a m v mf,
 atomic_expr a=true -> atomic_eval ge e m a=Some(v,mf) ->
 value_certificate ge f e a m v mf.
Proof. intros;unfold value_certificate;intros;eapply atomic_total;eauto. Qed.
Lemma pure_value_certificate : forall ge f e a m v,
 simple a=true -> pure_rval ge e m a=Some v ->
 value_certificate ge f e a m v m.
Proof. intros;eapply atomic_value_certificate;[apply atomic_simple;assumption|rewrite atomic_eval_simple by assumption;rewrite H0;reflexivity]. Qed.

Definition statement_total ge f e s (P Q:mem->Prop) : Prop :=
 forall k m,P m ->
 (forall mf,Q mf -> total ge(State f Sskip k e mf)) ->
 total ge(State f s k e m).

Lemma total_skip_seq : forall ge f s k e m,
 total ge(State f s k e m) -> total ge(State f Sskip(Kseq s k)e m).
Proof. intros;eapply total_unique;[right;apply step_skip_seq| |exact H]. intros t other[ES|SS];[inversion ES|inversion SS;subst;cbn[is_call_cont]in *;try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;try discriminate;reflexivity]. Qed.
Lemma total_sequence : forall ge f e s1 s2 k m,
 total ge(State f s1(Kseq s2 k)e m) -> total ge(State f(Ssequence s1 s2)k e m).
Proof. intros;eapply total_unique;[right;apply step_seq| |exact H]. intros t other[ES|SS];[inversion ES|inversion SS;subst;cbn[is_call_cont]in *;try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;try discriminate;reflexivity]. Qed.
Lemma statement_skip : forall ge f e P,statement_total ge f e Sskip P P.
Proof. unfold statement_total;auto. Qed.
Lemma statement_sequence : forall ge f e s1 s2 P M Q,
 statement_total ge f e s1 P M -> statement_total ge f e s2 M Q ->
 statement_total ge f e(Ssequence s1 s2)P Q.
Proof.
 unfold statement_total;intros ge f e s1 s2 P M Q W1 W2 k m PRE POST.
 apply total_sequence;apply W1;[exact PRE|intros mf MID;apply total_skip_seq;apply W2;auto].
Qed.
Lemma statement_do : forall ge f e a P Q,
 (forall m,P m -> exists v mf,value_certificate ge f e a m v mf /\ Q mf) ->
 statement_total ge f e(Sdo a)P Q.
Proof.
 unfold statement_total;intros ge f e a P Q EVAL k m PRE POST.
 destruct(EVAL m PRE)as[v[mf[EV OUT]]].
 eapply total_unique;[right;apply step_do_1| |].
 { intros t other[ES|SS];[inversion ES|inversion SS;subst;cbn[is_call_cont]in *;try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;try discriminate;reflexivity]. }
 apply EV;eapply total_unique;[right;apply step_do_2| |apply POST;exact OUT].
 intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|inversion SS;subst;cbn[is_call_cont]in *;try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;try discriminate;reflexivity].
Qed.
Lemma statement_weaken : forall ge f e s P P' Q Q',
 statement_total ge f e s P' Q' ->
 (forall m,P m -> P' m) -> (forall m,Q' m -> Q m) ->
 statement_total ge f e s P Q.
Proof. unfold statement_total;intros;eapply H;eauto. Qed.

Lemma total_while_value : forall ge f e test body k m v b,
 bool_val v(typeof test)m=Some b ->
 total ge(if b then State f body(Kwhile2 test body k)e m else State f Sskip k e m) ->
 total ge(ExprState f(Eval v(typeof test))(Kwhile1 test body k)e m).
Proof.
 intros ge f e test body k m v b BV NEXT;destruct b.
 - eapply total_unique.
   + right;eapply step_while_true;exact BV.
   + intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|inversion SS;subst;congruence].
   + exact NEXT.
 - eapply total_unique.
   + right;eapply step_while_false;exact BV.
   + intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|inversion SS;subst;congruence].
   + exact NEXT.
Qed.
Lemma total_while_enter : forall ge f e test body k m,
 total ge(ExprState f test(Kwhile1 test body k)e m) ->
 total ge(State f(Swhile test body)k e m).
Proof. intros;eapply total_unique;[right;apply step_while| |exact H]. intros t other[ES|SS];[inversion ES|inversion SS;subst;cbn[is_call_cont]in *;try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;try discriminate;reflexivity]. Qed.
Lemma total_while_repeat : forall ge f e test body k m,
 total ge(State f(Swhile test body)k e m) ->
 total ge(State f Sskip(Kwhile2 test body k)e m).
Proof. intros;eapply total_unique;[right;eapply step_skip_or_continue_while;left;reflexivity| |exact H]. intros t other[ES|SS];[inversion ES|inversion SS;subst;cbn[is_call_cont]in *;try contradiction;repeat match goal with HH:_ \/ _ |- _=>destruct HH end;try discriminate;reflexivity]. Qed.

(** B is the true branch's ordinary memory assertion. The body preserves
    P and decreases a natural-number variant; no step or result is assumed
    in the caller's P. *)
Theorem statement_while : forall ge f e test body P B Q variant,
 (forall m,P m -> exists v b,
   value_certificate ge f e test m v m /\ bool_val v(typeof test)m=Some b /\
   (b=true -> B m) /\ (b=false -> Q m)) ->
 (forall n,statement_total ge f e body
    (fun m=>P m /\ B m /\ variant m=n)
    (fun mf=>P mf /\ variant mf<n)) ->
 statement_total ge f e(Swhile test body)P Q.
Proof.
 intros ge f e test body P B Q variant TEST BODY k m PRE POST.
 revert m PRE.
 apply(well_founded_induction(well_founded_ltof _ variant)
  (fun m=>P m -> total ge(State f(Swhile test body)k e m))).
 intros m IH PRE;destruct(TEST m PRE)as[v[b[VC[BV[TRUE FALSE]]]]].
 apply total_while_enter;apply VC;eapply total_while_value;[exact BV|].
 destruct b.
 - eapply BODY;[repeat split;eauto|].
   intros mf[INV DEC];apply total_while_repeat;apply IH;auto.
 - apply POST;apply FALSE;reflexivity.
Qed.
Print Assumptions statement_while.
