From Stdlib Require Import List ZArith Lia Bool String FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Floats Values Memory Memdata Events Globalenvs Determinism Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry BranchPure.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter AttitudeRotate AttitudeEntry.
From StabWarmSupport Require Import WarmMemory WarmFrame RotationCalls RotationTotal EntryControl EntryTotal CallPrefix CallComma.
From StabCbmcAttempt001 Require Import SourceControlFoundation FullObservations FullMathGuards FullPureContext FullPurePrefixes FullSineMath CallPassive RecheckArithmetic.
From StabCbmcAttempt001 Require Import StackPermissions SourceGuardCoverage.
Import ListNotations.
Open Scope Z_scope.
Local Open Scope string_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

Definition full_math_state(ge:Csem.genv)(s:Csem.state):Prop:=
 match s with ExprState _ a _ e m=>full_math_guarded ge e m a|_=>True end.
Class Mathed(ge:Csem.genv)(s:Csem.state):Prop:={mathed:full_math_state ge s}.
Class Checked(ge:Csem.genv)(s:Csem.state):Prop:={checked:SourceControlFoundation.SourceControl s /\full_math_state ge s}.
Ltac math_auto:=first[assumption|solve[
 cbn[full_math_guarded full_math_guarded_list];repeat split;intros;
 repeat match goal with
 | H:branch_rval _ _ _ (Eval _ _)=_ |- _=>cbn[branch_rval]in H
 | H:Some _=Some _|-_=>inversion H;subst;clear H end;
 cbn[full_binary_math_guard full_unary_math_guard];
 repeat match goal with |-context[match ?v with _=>_ end]=>
   let T:=type of v in unify T val;destruct v end;
 cbn[full_binary_math_guard full_unary_math_guard];try exact I;
 first[change(0<=1<32);lia|change(0<=14<32);lia|lia]]].

#[export] Hint Extern 2 (Mathed _ _) => constructor;first[exact I|math_auto] : typeclass_instances.
#[export] Instance checked_intro ge s `{SourceControlFoundation.Controlled s} `{Mathed ge s}:Checked ge s.
Proof. constructor;split;[exact(@SourceControlFoundation.controlled s H)|exact(@mathed ge s H0)]. Qed.

Inductive source_total(ge:Csem.genv)(Q:val->mem->Prop):Csem.state->Prop:=
| source_total_final:forall v m,Q v m->source_total ge Q(Returnstate v Kstop m)
| source_total_next:forall s,administrative_safe s->full_math_state ge s->
 (exists t n,Csem.step ge s t n)->
 (forall t n,Csem.step ge s t n->source_total ge Q n)->source_total ge Q s.
Lemma source_total_every_prefix ge Q s t n:
 source_total ge Q s->star Csem.step ge s t n->administrative_safe n /\full_math_state ge n.
Proof.
 intros TOTAL PATH;revert TOTAL;induction PATH;intros TOTAL.
 - inversion TOTAL;subst;[split;exact I|auto].
 - apply IHPATH;inversion TOTAL;subst;[exfalso;eapply Total.final_nostep;eauto|eauto].
Qed.
Definition total:=source_total.
Lemma singleton_total : forall ge Q s next rule,forall {CURRENT:Checked ge s},
 callback_free_state s->silent_state ge s->
 Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet s=[TR rule E0 next]->
 total ge Q next->total ge Q s.
Proof.
 intros ge Q s next rule CURRENT CB SIL DS END;apply source_total_next.
 - apply SourceGuardCoverage.source_control_administrative;exact(proj1(@checked ge s CURRENT)).
 - exact(proj2(@checked ge s CURRENT)).
 - exists E0,next;apply(proj1(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet s E0 next CB SIL));exists rule;rewrite DS;cbn;auto.
 - intros t n STEP;destruct(proj2(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet s t n CB SIL)STEP)as[r IN].
   rewrite DS in IN;cbn in IN;destruct IN as[EQ|NO];[inversion EQ;subst;exact END|contradiction].
Qed.
Lemma total_next ge Q s `{Checked ge s}:
 (exists t n,Csem.step ge s t n)->
 (forall t n,Csem.step ge s t n->total ge Q n)->total ge Q s.
Proof. intros;apply source_total_next;[apply SourceGuardCoverage.source_control_administrative;exact(proj1 checked)|exact(proj2 checked)|assumption|assumption]. Qed.
Ltac control_auto:=try match goal with
 | |- WarmFunction _=>typeclasses eauto
 | |- WarmStatement _ _=>typeclasses eauto
 | |- SourceControlFoundation.Controlled _=>typeclasses eauto
 | |- Nonbuiltin _=>typeclasses eauto
 | |- Checked _ _=>typeclasses eauto
 | |- Mathed _ _=>typeclasses eauto
 | |- full_math_guarded _ _ _ _=>math_auto end.

Lemma simple_core_call_passive a:simple a=true->core_expr a=true->call_passive a=true.
Proof. induction a;cbn[simple core_expr call_passive];intros SA CO;core_unpack;try discriminate;core_build;eauto. Qed.
Lemma flat_core_call_passive a:flat_expr a=true->core_expr a=true->flat_call_passive a=true.
Proof.
 intros FL CO;destruct(flat_split a FL)as[SA|[l[r[ty[EQ[SL SR]]]]]].
 - apply flat_call_passive_of_passive;eapply simple_core_call_passive;eauto.
 - subst a;cbn[core_expr]in CO;core_unpack;cbn[flat_call_passive];core_build;eauto using simple_core_call_passive.
Qed.

Lemma quiet_math_successor ge f a k e m rule t next:
 flat_call_passive a=true->quiet_expr a=true->full_math_guarded ge e m a->
 In(TR rule t next)(Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet(ExprState f a k e m))->
 full_math_state ge next.
Proof.
 intros PASS QUIET MATH IN.
 assert(CB:callback_free_state(ExprState f a k e m))by(apply quiet_no_builtin;exact QUIET).
 assert(SIL:silent_state ge(ExprState f a k e m))by(apply quiet_expression_silent;exact QUIET).
 assert(STEP:Csem.step ge(ExprState f a k e m)t next).
 { apply(proj1(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL));exists rule;exact IN. }
 destruct next;try exact I.
 destruct STEP as[EX|ST].
 - assert(FID:f=f0)by(inversion EX;reflexivity);subst f0.
   eapply full_math_non_nested_store_estep;eauto.
 - inversion ST;subst;try discriminate.
Qed.

Theorem pure_prefix_total : forall ge Q f e m k a v, forall {CF:WarmFunction f},
 simple a=true -> pure_rval ge e m a=Some v ->
 full_math_guarded ge e m a ->
 total ge Q (ExprState f (Eval v (typeof a)) k e m) ->
 total ge Q (ExprState f a k e m).
Proof.
 intros ge Q f e m k.
 apply (well_founded_induction (well_founded_ltof _ expr_rank)
   (fun a=>forall v, forall {CF:WarmFunction f}, simple a=true -> pure_rval ge e m a=Some v ->
    full_math_guarded ge e m a ->
    total ge Q (ExprState f (Eval v (typeof a)) k e m) ->
    total ge Q (ExprState f a k e m))).
 intros a IH v CF SA PV MF END.
 destruct a eqn:EA;try discriminate SA;try discriminate PV.
 all: try (simpl in PV;inversion PV;subst;exact END).
 all: apply total_next.
 all:try match goal with |- Checked _ _=>typeclasses eauto end.
 all: try (eapply simple_nonvalue_progress;eauto;intros;discriminate).
 all: intros t next STEP;destruct STEP as [ES|SS].
 all: try (inversion SS;subst;discriminate).
 all: destruct(simple_estep _ _ _ _ _ _ _ _ SA ES) as [BAD|[a'[EQ[TY[SA' PV']]]]].
 all: try (exfalso;eapply(simple_estep_not_stuck _ _ _ _ _ _ _ _ _ SA PV ES);exact BAD).
 all: assert(MFN:full_math_state ge next)by(
 match goal with ES:Csem.estep ?GG(ExprState ?FF ?AA ?KK ?EE ?MM)?TT ?NX|-_=>
 destruct(full_math_simple_estep GG FF AA KK EE MM TT NX SA MF ES)as[BAD|[bb[EEQ[SS MMG]]]];
 [rewrite BAD;exact I|rewrite EEQ;exact MMG]end).
 all: subst next;cbn[full_math_state]in MFN.
 all: apply IH with(v:=v);auto.
 all: try (unfold ltof;eapply simple_estep_rank;eauto).
 all: try (rewrite <- PV';exact PV).
 all: try (rewrite TY;exact END).
Qed.

Theorem flat_prefix_total : forall ge Q f e k a m v mf, forall {CF:WarmFunction f},
 flat_expr a=true -> core_expr a=true -> flat_eval ge e m a=Some(v,mf) ->
 full_math_guarded ge e m a ->
 total ge Q (ExprState f (Eval v (typeof a)) k e mf) ->
 total ge Q (ExprState f a k e m).
Proof.
 intros ge Q f e k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>forall m v mf, forall {CF:WarmFunction f},flat_expr a=true -> core_expr a=true ->
   flat_eval ge e m a=Some(v,mf) ->
   full_math_guarded ge e m a ->
   total ge Q (ExprState f (Eval v (typeof a)) k e mf) -> total ge Q (ExprState f a k e m))).
 intros a IH m v mf CF FL CO EV MF END.
 destruct a eqn:EA;try discriminate FL.
 all: try (simpl in EV;inversion EV;subst;exact END).
 all: apply total_next.
 all:try match goal with |- Checked _ _=>typeclasses eauto end.
 all: try (eapply flat_nonvalue_progress;eauto;intros;discriminate).
 all: intros t next STEP;destruct STEP as[ES|SS].
 all: try(inversion SS;subst;discriminate).
 all: destruct(flat_estep _ _ _ _ _ _ _ _ FL CO ES) as[BAD|[a'[m'[EQ[TY[FL'[CO' EV']]]]]]].
 all: try(exfalso;eapply(flat_estep_not_stuck _ _ _ _ _ _ _ _ _ _ FL EV ES);exact BAD).
 all: assert(MFN:full_math_state ge next)by(
 rewrite EQ;cbn[full_math_state];rewrite EQ in ES;
 eapply full_math_non_nested_store_estep;
 [eapply flat_core_call_passive;[exact FL|exact CO]|exact MF|exact ES]).
 all: subst next;cbn[full_math_state]in MFN.
 all: apply IH with(v:=v)(mf:=mf);auto.
 all: try(unfold ltof;eapply flat_estep_rank;eauto).
 all: try(rewrite <-EV';exact EV).
 all: rewrite TY;exact END.
Qed.

Lemma sequence_total : forall ge Q f a b k e m, forall {CF:WarmFunction f} {CS:WarmStatement f (Ssequence a b)},
  total ge Q (State f a (Kseq b k) e m) ->
  total ge Q (State f (Ssequence a b) k e m).
Proof.
  intros; eapply singleton_total with (rule:="step_seq");try typeclasses eauto;
    eauto using statement_silent; reflexivity.
Qed.

Lemma skip_sequence_total : forall ge Q f s k e m, forall {CF:WarmFunction f} {CS:WarmStatement f (Sskip)},
  total ge Q (State f s k e m) ->
  total ge Q (State f Sskip (Kseq s k) e m).
Proof.
  intros; eapply singleton_total with (rule:="step_skip_seq");try typeclasses eauto;
    eauto using statement_silent; reflexivity.
Qed.

Lemma do_total : forall ge Q f a k e m, forall {CF:WarmFunction f} {CS:WarmStatement f (Sdo a)},
  total ge Q (ExprState f a (Kdo k) e m) ->
  total ge Q (State f (Sdo a) k e m).
Proof.
  intros; eapply singleton_total with (rule:="step_do_1");try typeclasses eauto;
    eauto using statement_silent; reflexivity.
Qed.

Lemma do_value_total : forall ge Q f v ty k e m, forall {CF:WarmFunction f},
  total ge Q (State f Sskip k e m) ->
  total ge Q (ExprState f (Eval v ty) (Kdo k) e m).
Proof.
  intros; eapply singleton_total with (rule:="step_do_2");try typeclasses eauto;
    eauto using literal_silent; reflexivity.
Qed.

Lemma if_start_total : forall ge Q f a yes no k e m, forall {CF:WarmFunction f} {CS:WarmStatement f (Sifthenelse a yes no)},
  total ge Q (ExprState f a (Kifthenelse yes no k) e m) ->
  total ge Q (State f (Sifthenelse a yes no) k e m).
Proof.
  intros; eapply singleton_total with (rule:="step_ifthenelse_1");try typeclasses eauto;
    eauto using statement_silent; reflexivity.
Qed.

Lemma if_value_total : forall ge Q f v ty yes no k e m choice, forall {CF:WarmFunction f},
  bool_val v ty m = Some choice ->
  total ge Q (State f (if choice then yes else no) k e m) ->
  total ge Q (ExprState f (Eval v ty) (Kifthenelse yes no k) e m).
Proof.
  intros; eapply singleton_total with (rule:="step_ifthenelse_2");try typeclasses eauto;
    eauto using literal_silent; try reflexivity.
  unfold Cexec.do_step; cbn -[bool_val]; rewrite H; reflexivity.
Qed.

Lemma if_pure_total : forall ge Q f a yes no k e m v choice, forall {CF:WarmFunction f} {CS:WarmStatement f (Sifthenelse a yes no)},
  simple a = true -> pure_rval ge e m a = Some v ->
  bool_val v (typeof a) m = Some choice ->
  full_math_guarded ge e m a ->
  total ge Q (State f (if choice then yes else no) k e m) ->
  total ge Q (State f (Sifthenelse a yes no) k e m).
Proof.
  intros; apply if_start_total;try typeclasses eauto; eapply pure_prefix_total; eauto.
  eapply if_value_total; eauto.
Qed.

Lemma while_start_total : forall ge Q f a body k e m, forall {CF:WarmFunction f} {CS:WarmStatement f (Swhile a body)},
  total ge Q (ExprState f a (Kwhile1 a body k) e m) ->
  total ge Q (State f (Swhile a body) k e m).
Proof.
  intros; eapply singleton_total with (rule:="step_while");try typeclasses eauto;
    eauto using statement_silent; reflexivity.
Qed.

Lemma while_false_value_total : forall ge Q f a body v ty k e m, forall {CF:WarmFunction f},
  bool_val v ty m = Some false ->
  total ge Q (State f Sskip k e m) ->
  total ge Q (ExprState f (Eval v ty) (Kwhile1 a body k) e m).
Proof.
  intros; eapply singleton_total with (rule:="step_while_false");try typeclasses eauto;
    eauto using literal_silent; try reflexivity.
  unfold Cexec.do_step; cbn -[bool_val]; rewrite H; reflexivity.
Qed.

Lemma while_false_pure_total : forall ge Q f a body k e m v, forall {CF:WarmFunction f} {CS:WarmStatement f (Swhile a body)},
  simple a = true -> pure_rval ge e m a = Some v ->
  bool_val v (typeof a) m = Some false ->
  full_math_guarded ge e m a ->
  total ge Q (State f Sskip k e m) ->
  total ge Q (State f (Swhile a body) k e m).
Proof.
  intros; apply while_start_total;try typeclasses eauto; eapply pure_prefix_total; eauto.
  eapply while_false_value_total; eauto.
Qed.

Lemma return_start_total : forall ge Q f a k e m, forall {CF:WarmFunction f} {CS:WarmStatement f (Sreturn (Some a))},
  total ge Q (ExprState f a (Kreturn k) e m) ->
  total ge Q (State f (Sreturn (Some a)) k e m).
Proof.
  intros; eapply singleton_total with (rule:="step_return_1");try typeclasses eauto;
    eauto using statement_silent; reflexivity.
Qed.

Lemma return_value_total : forall ge Q f v ty k e m res mf, forall {CF:WarmFunction f},
  sem_cast v ty (fn_return f) m = Some res ->
  Mem.free_list m (blocks_of_env ge e) = Some mf ->
  total ge Q (Returnstate res (call_cont k) mf) ->
  total ge Q (ExprState f (Eval v ty) (Kreturn k) e m).
Proof.
  intros; eapply singleton_total with (rule:="step_return_2");try typeclasses eauto;
    eauto using literal_silent; try reflexivity.
  unfold Cexec.do_step; cbn -[sem_cast Mem.free_list]; rewrite H,H0; reflexivity.
Qed.

Lemma return_pure_total : forall ge Q f a k e m v res mf, forall {CF:WarmFunction f} {CS:WarmStatement f (Sreturn (Some a))},
  simple a = true -> pure_rval ge e m a = Some v ->
  sem_cast v (typeof a) (fn_return f) m = Some res ->
  Mem.free_list m (blocks_of_env ge e) = Some mf ->
  full_math_guarded ge e m a ->
  total ge Q (Returnstate res (call_cont k) mf) ->
  total ge Q (State f (Sreturn (Some a)) k e m).
Proof.
  intros; apply return_start_total;try typeclasses eauto; eapply pure_prefix_total; eauto.
  eapply return_value_total; eauto.
Qed.

Lemma internal_function_total : forall ge Q f args k m e m1 m2, forall {CF:WarmFunction f},
  list_norepet (var_names (fn_params f) ++ var_names (fn_vars f)) ->
  do_alloc_variables ge empty_env m (fn_params f ++ fn_vars f) = (e,m1) ->
  sem_bind_parameters ge quiet e m1 (fn_params f) args = Some m2 ->
  total ge Q (State f (fn_body f) k e m2) ->
  total ge Q (Callstate (Internal f) args k m).
Proof.
  intros ge Q f args k m e m1 m2 CF NR AV BP END.
  eapply singleton_total with (rule:="step_internal_function").
  - typeclasses eauto.
  - exact I.
  - apply internal_silent.
  - cbn [Cexec.do_step].
    destruct (list_norepet_dec ident_eq
      (var_names (fn_params f) ++ var_names (fn_vars f))) as [YES|NO].
    + rewrite AV,BP; reflexivity.
    + contradiction.
  - exact END.
Qed.

Lemma return_to_caller_total : forall ge Q v f e C ty k m, forall {CF:WarmFunction f},
  total ge Q (ExprState f (C (Eval v ty)) k e m) ->
  total ge Q (Returnstate v (Kcall f e C ty k) m).
Proof.
  intros; eapply singleton_total with (rule:="step_returnstate");try typeclasses eauto;
    eauto using return_silent; reflexivity.
Qed.

Lemma return_none_total : forall ge Q f k e m mf, forall {CF:WarmFunction f} {CS:WarmStatement f (Sreturn None)},
  Mem.free_list m (blocks_of_env ge e) = Some mf ->
  total ge Q (Returnstate Vundef (call_cont k) mf) ->
  total ge Q (State f (Sreturn None) k e m).
Proof.
  intros ge Q f k e m mf CF CS FREE END.
  eapply singleton_total with (rule:="step_return_0").
  - typeclasses eauto.
  - exact I.
  - apply statement_silent.
  - cbn [Cexec.do_step]; rewrite FREE; reflexivity.
  - exact END.
Qed.

Lemma skip_call_total : forall ge Q f k e m mf, forall {CF:WarmFunction f} {CS:WarmStatement f (Sskip)},
  is_call_cont k ->
  Mem.free_list m (blocks_of_env ge e) = Some mf ->
  total ge Q (Returnstate Vundef k mf) ->
  total ge Q (State f Sskip k e m).
Proof.
  intros ge Q f k e m mf CF CS CALL FREE END.
  eapply singleton_total with (rule:="step_skip_call").
  - typeclasses eauto.
  - exact I.
  - apply statement_silent.
  - destruct k; simpl in CALL; try contradiction;
      cbn [Cexec.do_step]; rewrite FREE; reflexivity.
  - exact END.
Qed.

Lemma quiet_singleton_total : forall ge Q f a k e m next rule, forall {CF:WarmFunction f} {MC:Mathed ge(ExprState f a k e m)},
  quiet_expr a=true ->
  Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet
    (ExprState f a k e m) = [TR rule E0 next] ->
  total ge Q next -> total ge Q (ExprState f a k e m).
Proof.
  intros ge Q f a k e m next rule CF MC QUIET DS END.
  eapply singleton_total;try typeclasses eauto; eauto using quiet_expression_silent.
  apply quiet_no_builtin; exact QUIET.
Qed.

Lemma quiet_successors_total : forall ge Q f a k e m, forall {CF:WarmFunction f} {MC:Mathed ge(ExprState f a k e m)},
  quiet_expr a=true ->
  (exists rule t next,
    In (TR rule t next)
      (Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet
        (ExprState f a k e m))) ->
  (forall rule t next,
    In (TR rule t next)
      (Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet
        (ExprState f a k e m)) -> total ge Q next) ->
  total ge Q (ExprState f a k e m).
Proof.
  intros ge Q f a k e m CF MC QUIET [rule [t [next IN]]] ALL.
  assert (CB: callback_free_state (ExprState f a k e m)).
  { apply quiet_no_builtin; exact QUIET. }
  assert (SIL: silent_state ge (ExprState f a k e m))
    by (apply quiet_expression_silent; exact QUIET).
  apply total_next.
  - typeclasses eauto.
  - exists t,next.
    apply (proj1 (pure_do_step_exact ge Control.none_callback Control.none_callback
      Control.quiet _ _ _ CB SIL)); exists rule; exact IN.
  - intros u s STEP.
    destruct (proj2 (pure_do_step_exact ge Control.none_callback Control.none_callback
      Control.quiet _ _ _ CB SIL) STEP) as [r R].
    eapply ALL; exact R.
Qed.


Definition active_rred_simple(ge:Csem.genv)(e:env)(m:mem)(a:expr):Prop:=
 forall C sub t sub' m',Csem.context RV RV C->a=C sub->
 rred ge sub m t sub' m'->simple sub=true.
Lemma full_active_estep ge f a k e m t next:
 full_math_guarded ge e m a->active_rred_simple ge e m a->
 Csem.estep ge(ExprState f a k e m)t next->full_math_state ge next.
Proof.
 intros MATH PURE STEP;inversion STEP;subst;cbn[full_math_state];try exact I.
 - match goal with LR:lred ge e ?A m ?A' ?M',CT:Csem.context LV RV ?C|-_=>
   destruct(full_math_lred_context ge e m A A' M' RV C CT MATH LR)as[EQ MG];subst M';exact MG end.
 - match goal with RR:rred ge ?A m t ?A' ?M',CT:Csem.context RV RV ?C|-_=>
   assert(SA:simple A=true)by(eapply PURE;[exact CT|reflexivity|exact RR]);
   destruct(full_math_simple_rred_context ge e m A A' M' t RV C CT SA MATH RR)as[EQ[TE MG]];subst M';exact MG end.
Qed.

Lemma call_active_rred_simple ge e m a fd vs ty:
 pure_call ge e m a fd vs ty->active_rred_simple ge e m a.
Proof.
 intros PC C sub t sub' m' CT EQ RR;subst a.
 inversion CT;subst;destruct PC as[rf[args[vf[vals[EC[SR[SA[RF[AR CALL]]]]]]]]];cbn in EC;try discriminate.
 - subst sub;inversion RR.
 - inversion EC;subst;eapply simple_context_hole;eauto.
 - inversion EC;subst;eapply simple_args_hole;eauto.
Qed.
Lemma comma_active_rred_simple ge e m a b ty fd vs ret:
 pure_call ge e m a fd vs ret->active_rred_simple ge e m(Ecomma a b ty).
Proof.
 intros PC C sub t sub' m' CT EQ RR.
 destruct(comma_context_split RV C sub a b ty CT(eq_sym EQ))as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
 - subst sub;inversion RR;subst;destruct PC as[rf[args[vf[vals[SH REST]]]]];discriminate.
 - eapply call_active_rred_simple;[exact PC|exact DC|exact SUB|exact RR].
Qed.
Lemma seqor_active_rred_simple ge e m a b ty:
 simple a=true->literal RV a=false->active_rred_simple ge e m(Eseqor a b ty).
Proof.
 intros SA NL C sub t sub' m' CT EQ RR.
 destruct(seqor_context_split RV C sub a b ty CT(eq_sym EQ))as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
 - subst sub;inversion RR;subst;discriminate NL.
 - eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA].
Qed.
Lemma paren_active_rred_simple ge e m a castty ty:
 simple a=true->literal RV a=false->active_rred_simple ge e m(Eparen a castty ty).
Proof.
 intros SA NL C sub t sub' m' CT EQ RR.
 destruct(paren_context_split RV C sub a castty ty CT(eq_sym EQ))as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
 - subst sub;inversion RR;subst;discriminate NL.
 - eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA].
Qed.

Theorem pure_call_prefix_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k a fd vs ty,
 pure_call ge e m a fd vs ty ->
 full_math_guarded ge e m a ->
 total ge Q(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->
 total ge Q(ExprState f a k e m).
Proof.
 intros ge Q f CF e m k.
 apply(well_founded_induction(well_founded_ltof _ call_rank)
  (fun a=>forall fd vs ty,pure_call ge e m a fd vs ty ->
 full_math_guarded ge e m a ->
  total ge Q(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->total ge Q(ExprState f a k e m))).
 intros a IH fd vs ty PC MF END.
 apply total_next.
 - typeclasses eauto.
 - pose proof(call_immediate _ _ _ _ _ _ _ PC)as IM.
   inversion IM;subst.
   + destruct PC as[rf[args[vf[vals[EQ _]]]]];discriminate.
   + eexists;eexists;left;eapply step_lred;eauto.
   + eexists;eexists;left;eapply step_rred;eauto.
   + inversion H;subst;exists E0,(Callstate fd0 args(Kcall f e C ty0 k)m);left;eapply Csem.step_call with(C:=C);eauto.
 - intros t next[ES|SS];[|destruct PC as[rf[args[vf[vals[EQ _]]]]];subst a;inversion SS].
   pose proof(full_active_estep ge f a k e m t next MF (call_active_rred_simple ge e m a fd vs ty PC)ES)as MGNEXT.
   inversion ES;subst;cbn[full_math_state]in MGNEXT.
   + destruct(call_lred _ _ _ _ _ _ _ _ _ _ _ H7 eq_refl H6 PC)as[MM[PC' RK]];subst m'.
     eapply IH;eauto.
   + destruct(call_rred _ _ _ _ _ _ _ _ _ _ _ H7 H6 PC)as[MM[PC' RK]];subst m'.
     eapply IH;eauto.
   + destruct(call_callred _ _ _ _ _ _ _ _ _ _ _ H7 H6 PC)as[FD[VS[TY CT]]];subst.
     assert(C=(fun x=>x))by(apply functional_extensionality;exact CT);subst C;exact END.
   + exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N;eapply pure_call_not_stuck;eauto end.
Qed.

Theorem pure_call_comma_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k b, forall {NB:Nonbuiltin b}, forall a ty fd vs ret,
 pure_call ge e m a fd vs ret ->
 full_math_guarded ge e m(Ecomma a b ty) ->
 total ge Q(Callstate fd vs(Kcall f e(fun x=>Ecomma x b ty)ret k)m) ->
 total ge Q(ExprState f(Ecomma a b ty)k e m).
Proof.
 intros ge Q f CF e m k b NB.
 apply(well_founded_induction(well_founded_ltof _ call_rank)
  (fun a=>forall ty fd vs ret,pure_call ge e m a fd vs ret ->
 full_math_guarded ge e m(Ecomma a b ty) ->
   total ge Q(Callstate fd vs(Kcall f e(fun x=>Ecomma x b ty)ret k)m) ->
   total ge Q(ExprState f(Ecomma a b ty)k e m))).
 intros a IH ty fd vs ret PC MF END.
 apply total_next.
 - typeclasses eauto.
 - assert(OUT:imm_safe ge e RV(Ecomma a b ty)m).
   { eapply lift_immediate with(from:=RV)(C:=fun x=>Ecomma x b ty);[constructor;constructor| |apply(call_immediate _ _ _ _ _ _ _ PC)].
     destruct PC as[rf[args[vf[vals[SH _]]]]];subst a;reflexivity. }
   inversion OUT;subst.
   + eexists;eexists;left;eapply step_lred;eauto.
   + eexists;eexists;left;eapply step_rred;eauto.
   + inversion H;subst;exists E0,(Callstate fd0 args(Kcall f e C ty0 k)m);left;eapply Csem.step_call with(C:=C);eauto.
 - intros t next[ES|SS];[|inversion SS].
   pose proof(full_active_estep ge f(Ecomma a b ty)k e m t next MF (comma_active_rred_simple ge e m a b ty fd vs ret PC)ES)as MGNEXT.
   inversion ES;subst;cbn[full_math_state]in MGNEXT.
   + destruct(comma_context_split LV C a0 a b ty H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
     rewrite SUB in PC.
     destruct(call_lred ge e m LV D a0 a' m' fd vs ret DC eq_refl H6 PC)as[MM[PC' RK]].
     subst m';rewrite(COMP a')in MGNEXT|-*;eapply IH;[unfold ltof;rewrite SUB;exact RK|exact PC'|exact MGNEXT|exact END].
   + destruct(comma_context_split RV C a0 a b ty H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6;subst;destruct PC as[rf[args[vf[vals[SH _]]]]];discriminate.
     * rewrite SUB in PC.
       destruct(call_rred ge e m D a0 a' m' t fd vs ret DC H6 PC)as[MM[PC' RK]].
       subst m';rewrite(COMP a')in MGNEXT|-*;eapply IH;[unfold ltof;rewrite SUB;exact RK|exact PC'|exact MGNEXT|exact END].
   + destruct(comma_context_split RV C a0 a b ty H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6.
     * rewrite SUB in PC.
       destruct(call_callred ge e m D a0 _ _ _ fd vs ret DC H6 PC)as[FD[VS[TY ID]]];subst.
       assert(C=(fun x=>Ecomma x b ty)).
       { apply functional_extensionality;intro x;rewrite(COMP x),(ID x);reflexivity. }
       subst C;exact END.
   + exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N;eapply comma_call_not_stuck;eauto end.
Qed.

Theorem int_call_assignment_prefix_total : forall (ge:Csem.genv)Q f, forall {CF:WarmFunction f}, forall e m k lid lb fnid fb argid ab fd a,
 e!lid=Some(lb,tint) ->e!fnid=None ->e!argid=Some(ab,tint) ->
 Genv.find_symbol ge fnid=Some fb ->Genv.find_funct ge(Vptr fb Ptrofs.zero)=Some(Internal fd) ->
 type_of_fundef(Internal fd)=int_funty ->
 Cexec.do_deref_loc ge Control.quiet tint m ab Ptrofs.zero Full=Some(Control.quiet,E0,Vint a) ->
 (forall l,l=Evar lid tint \/ l=Eloc lb Ptrofs.zero Full tint ->
  total ge Q(Callstate(Internal fd)[Vint a](Kcall f e(fun x=>Eassign l x tint)tint k)m)) ->
 total ge Q(ExprState f(Eassign(Evar lid tint)(int_call fnid argid)tint)k e m).
Proof.
 intros ge Q f CF e m k lid lb fnid fb argid ab fd a EL EF EA SYM FUN TY ARG END.
 assert(CAST:sem_cast(Vint a)tint tint m=Some(Vint a))by reflexivity.
 assert(FADDR:Cexec.do_deref_loc ge Control.quiet int_funty m fb Ptrofs.zero Full=
 Some(Control.quiet,E0,Vptr fb Ptrofs.zero))by reflexivity.
 let rec dag := cbv beta iota zeta delta[fst snd];
 first[solve[apply END;left;reflexivity]|solve[apply END;right;reflexivity]|
 eapply quiet_successors_total with(CF:=CF);control_auto;
 [reflexivity|
 repeat(progress(cbn[int_call int_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof];rewrite ?EL,?EF,?EA,?SYM,?FUN,?TY,?ARG,?FADDR,?CAST,?dec_eq_true));
 repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 intros rule trace next IN;
 repeat(progress(cbn[int_call int_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof]in IN;rewrite ?EL,?EF,?EA,?SYM,?FUN,?TY,?ARG,?FADDR,?CAST,?dec_eq_true in IN));
 cbn in IN;repeat match goal with H:_ \/ _|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Theorem getter_assignment_prefix_total : forall (ge:Csem.genv)Q f, forall {CF:WarmFunction f}, forall e m k lid lb fnid fb fd euty psi,
 nv euty=true ->e!lid=Some(lb,tint) ->e!fnid=None ->
 Genv.find_symbol ge fnid=Some fb ->Genv.find_funct ge(Vptr fb Ptrofs.zero)=Some(Internal fd) ->
 type_of_fundef(Internal fd)=getter_funty euty ->
 (forall l,l=Evar lid tint \/ l=Eloc lb Ptrofs.zero Full tint ->
 total ge Q(Callstate(Internal fd)[](Kcall f e(fun x=>Eassign l(getter_wrap euty psi x)tint)(tptr euty)k)m)) ->
 total ge Q(ExprState f(Eassign(Evar lid tint)(getter_call euty fnid psi)tint)k e m).
Proof.
 intros ge Q f CF e m k lid lb fnid fb fd euty psi NV EL EF SYM FUN TY END.
 assert(NVT:type_is_volatile euty=false)by(apply negb_true_iff;exact NV).
 assert(FADDR:Cexec.do_deref_loc ge Control.quiet(getter_funty euty)m fb Ptrofs.zero Full=
 Some(Control.quiet,E0,Vptr fb Ptrofs.zero))by reflexivity.
 let rec dag := cbv beta iota zeta delta[fst snd];
 first[solve[apply END;left;reflexivity]|solve[apply END;right;reflexivity]|
 eapply quiet_successors_total with(CF:=CF);control_auto;
 [cbn[getter_call getter_wrap getter_funty quiet_expr quiet_exprlist];unfold PlainCore.nv;cbn[tptr tint type_is_volatile noattr];
  rewrite ?NVT;reflexivity|
 repeat(progress(cbn[getter_call getter_wrap getter_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof];rewrite ?EL,?EF,?SYM,?FUN,?TY,?FADDR,?dec_eq_true));
 repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 intros rule trace next IN;
 repeat(progress(cbn[getter_call getter_wrap getter_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof]in IN;rewrite ?EL,?EF,?SYM,?FUN,?TY,?FADDR,?dec_eq_true in IN));
 cbn in IN;repeat match goal with H:_ \/ _|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Theorem pure_seqor_false_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k a b,
 simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
 quiet_expr b=true ->full_math_guarded ge e m(Eseqor a b tint) ->
 total ge Q(ExprState f(Eparen b type_bool tint)k e m) ->
 total ge Q(ExprState f(Eseqor a b tint)k e m).
Proof.
 intros ge Q f CF e m k. all: control_auto.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>forall b,simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
  quiet_expr b=true ->full_math_guarded ge e m(Eseqor a b tint) ->total ge Q(ExprState f(Eparen b type_bool tint)k e m) ->
  total ge Q(ExprState f(Eseqor a b tint)k e m))). all: control_auto.
 intros a IH b SA EV TY QB MF END. all: control_auto.
 destruct(literal RV a)eqn:NL. all: control_auto.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];control_auto;subst a. all: control_auto.
   cbn[pure_rval]in EV;control_auto;inversion EV;control_auto;subst v;control_auto;cbn[typeof]in TY;control_auto;subst t. all: control_auto.
   eapply quiet_singleton_total with(CF:=CF)(rule:="red_seqor_false"). all: control_auto.
   + cbn[quiet_expr];control_auto;rewrite QB;control_auto;reflexivity. all: control_auto.
   + reflexivity. all: control_auto.
   + exact END. all: control_auto.
 - apply total_next;[typeclasses eauto| |]. all: control_auto.
   + assert(OUT:imm_safe ge e RV(Eseqor a b tint)m). all: control_auto.
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqor x b tint);control_auto;[constructor;control_auto;constructor|exact NL|]. all: control_auto.
       apply simple_immediate;control_auto;[exact SA|rewrite EV;control_auto;discriminate]. all: control_auto. }
     inversion OUT;control_auto;subst. all: control_auto.
     * eexists;control_auto;eexists;control_auto;left;control_auto;eapply step_lred;control_auto;eauto. all: control_auto.
     * eexists;control_auto;eexists;control_auto;left;control_auto;eapply step_rred;control_auto;eauto. all: control_auto.
     * inversion H;control_auto;subst;control_auto;exists E0,(Callstate fd args(Kcall f e C ty k)m);control_auto;left;control_auto;eapply Csem.step_call with(C:=C);control_auto;eauto. all: control_auto.
   + intros t next[ES|SS];control_auto;[|inversion SS]. all: control_auto.
     pose proof(full_active_estep ge f(Eseqor a b tint)k e m t next MF (seqor_active_rred_simple ge e m a b tint SA NL)ES)as MGNEXT. all: control_auto.
     inversion ES;control_auto;subst;control_auto;cbn[full_math_state]in MGNEXT. all: control_auto.
     * destruct(seqor_context_split LV C a0 a b tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];control_auto;[discriminate|]. all: control_auto.
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')). all: control_auto.
       { rewrite SUB;control_auto;eapply step_lred;control_auto;eauto. all: control_auto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];control_auto;[discriminate|]. all: control_auto.
       inversion STATE;control_auto;subst aa m';control_auto;rewrite(COMP a')in MGNEXT|-*;control_auto;eapply IH. all: control_auto.
       -- unfold ltof;control_auto;eapply simple_estep_rank;control_auto;eauto. all: control_auto.
       -- exact SS. all: control_auto.
       -- rewrite <-PP;control_auto;exact EV. all: control_auto.
       -- rewrite TT;control_auto;exact TY. all: control_auto.
       -- exact QB. all: control_auto.

       -- exact END. all: control_auto.
     * destruct(seqor_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]]. all: control_auto.
       -- subst a0;control_auto;inversion H6;control_auto;subst;control_auto;discriminate NL. all: control_auto.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')). all: control_auto.
          { rewrite SUB;control_auto;eapply step_rred;control_auto;eauto. all: control_auto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];control_auto;[discriminate|]. all: control_auto.
          inversion STATE;control_auto;subst aa m';control_auto;rewrite(COMP a')in MGNEXT|-*;control_auto;eapply IH. all: control_auto.
          ++ unfold ltof;control_auto;eapply simple_estep_rank;control_auto;eauto. all: control_auto.
          ++ exact SS. all: control_auto.
          ++ rewrite <-PP;control_auto;exact EV. all: control_auto.
          ++ rewrite TT;control_auto;exact TY. all: control_auto.
          ++ exact QB. all: control_auto.

          ++ exact END. all: control_auto.
     * destruct(seqor_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]]. all: control_auto.
       -- subst a0;control_auto;inversion H6. all: control_auto.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;control_auto;[exact DC|rewrite <-SUB;control_auto;exact SA]). all: control_auto.
          inversion H6;control_auto;subst;control_auto;discriminate. all: control_auto.
     * exfalso;control_auto;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end. all: control_auto.
       eapply(seqor_pure_not_stuck ge e m a b tint(Vint Int.zero)SA EV NL);control_auto;[exact H6|symmetry;control_auto;exact H0]. all: control_auto.
Qed.

Theorem pure_paren_zero_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k a,
 simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->full_math_guarded ge e m(Eparen a type_bool tint) ->
 total ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m) ->
 total ge Q(ExprState f(Eparen a type_bool tint)k e m).
Proof.
 intros ge Q f CF e m k. all: control_auto.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->full_math_guarded ge e m(Eparen a type_bool tint) ->
  total ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m) ->
  total ge Q(ExprState f(Eparen a type_bool tint)k e m))). all: control_auto.
 intros a IH SA EV TY MF END. all: control_auto.
 destruct(literal RV a)eqn:NL. all: control_auto.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];control_auto;subst a. all: control_auto.
   cbn[pure_rval]in EV;control_auto;inversion EV;control_auto;subst v;control_auto;cbn[typeof]in TY;control_auto;subst t. all: control_auto.
   eapply quiet_singleton_total with(CF:=CF)(rule:="red_paren"). all: control_auto.
   + reflexivity. all: control_auto.
   + reflexivity. all: control_auto.
   + exact END. all: control_auto.
 - apply total_next;[typeclasses eauto| |]. all: control_auto.
   + assert(OUT:imm_safe ge e RV(Eparen a type_bool tint)m). all: control_auto.
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eparen x type_bool tint);control_auto;[constructor;control_auto;constructor|exact NL|]. all: control_auto.
       apply simple_immediate;control_auto;[exact SA|rewrite EV;control_auto;discriminate]. all: control_auto. }
     inversion OUT;control_auto;subst. all: control_auto.
     * eexists;control_auto;eexists;control_auto;left;control_auto;eapply step_lred;control_auto;eauto. all: control_auto.
     * eexists;control_auto;eexists;control_auto;left;control_auto;eapply step_rred;control_auto;eauto. all: control_auto.
     * inversion H;control_auto;subst;control_auto;exists E0,(Callstate fd args(Kcall f e C ty k)m);control_auto;left;control_auto;eapply Csem.step_call with(C:=C);control_auto;eauto. all: control_auto.
   + intros t next[ES|SS];control_auto;[|inversion SS]. all: control_auto.
     pose proof(full_active_estep ge f(Eparen a type_bool tint)k e m t next MF (paren_active_rred_simple ge e m a type_bool tint SA NL)ES)as MGNEXT. all: control_auto.
     inversion ES;control_auto;subst;control_auto;cbn[full_math_state]in MGNEXT. all: control_auto.
     * destruct(paren_context_split LV C a0 a type_bool tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];control_auto;[discriminate|]. all: control_auto.
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')). all: control_auto.
       { rewrite SUB;control_auto;eapply step_lred;control_auto;eauto. all: control_auto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];control_auto;[discriminate|]. all: control_auto.
       inversion STATE;control_auto;subst aa m';control_auto;rewrite(COMP a')in MGNEXT|-*;control_auto;eapply IH. all: control_auto.
       -- unfold ltof;control_auto;eapply simple_estep_rank;control_auto;eauto. all: control_auto.
       -- exact SS. all: control_auto.
       -- rewrite <-PP;control_auto;exact EV. all: control_auto.
       -- rewrite TT;control_auto;exact TY. all: control_auto.

       -- exact END. all: control_auto.
     * destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]]. all: control_auto.
       -- subst a0;control_auto;inversion H6;control_auto;subst;control_auto;discriminate NL. all: control_auto.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')). all: control_auto.
          { rewrite SUB;control_auto;eapply step_rred;control_auto;eauto. all: control_auto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];control_auto;[discriminate|]. all: control_auto.
          inversion STATE;control_auto;subst aa m';control_auto;rewrite(COMP a')in MGNEXT|-*;control_auto;eapply IH. all: control_auto.
          ++ unfold ltof;control_auto;eapply simple_estep_rank;control_auto;eauto. all: control_auto.
          ++ exact SS. all: control_auto.
          ++ rewrite <-PP;control_auto;exact EV. all: control_auto.
          ++ rewrite TT;control_auto;exact TY. all: control_auto.

          ++ exact END. all: control_auto.
     * destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]]. all: control_auto.
       -- subst a0;control_auto;inversion H6. all: control_auto.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;control_auto;[exact DC|rewrite <-SUB;control_auto;exact SA]). all: control_auto.
          inversion H6;control_auto;subst;control_auto;discriminate. all: control_auto.
     * exfalso;control_auto;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end. all: control_auto.
       eapply(paren_pure_not_stuck ge e m a type_bool tint(Vint Int.zero)SA EV NL);control_auto;[exact H6|symmetry;control_auto;exact H0]. all: control_auto.
Qed.

Local Transparent Archi.ptr64.

Theorem orientation_getter_total_cont : forall Q k m sb,
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 (forall mf,Mem.unchanged_on(getter_old_blocks m)m mf ->
 total E.ge Q(Returnstate(Vptr sb(Ptrofs.repr 456))(call_cont k)mf)) ->
 total E.ge Q(Callstate(Internal S.f_orientationGetEulers_i)[Vptr sb(Ptrofs.repr 436)]k m).
Proof.
 intros Q k m sb STATUS END. all: control_auto.
 assert(SVALID:Mem.valid_block m sb)by(eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;[eapply Mem.load_valid_access;control_auto;exact STATUS|constructor]). all: control_auto.
 destruct(Mem.alloc m 0 8)as[m1 local]eqn:ALLOC. all: control_auto.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;control_auto;exact ALLOC). all: control_auto.
 assert(NE:sb<>local)by(congruence). all: control_auto.
 assert(VAF:Mem.valid_access m1 Mint64 local 0 Freeable). all: control_auto.
 { eapply Mem.valid_access_alloc_same;control_auto;[exact ALLOC|lia|cbn;control_auto;lia|exists 0;control_auto;reflexivity]. all: control_auto. }
 assert(VAW:Mem.valid_access m1 Mint64 local 0 Writable)by(eapply Mem.valid_access_freeable_any;control_auto;exact VAF). all: control_auto.
 destruct(Mem.valid_access_store _ _ _ _(Vptr sb(Ptrofs.repr 436))VAW)as[m2 STORE]. all: control_auto.
 assert(LOAD:Mem.load Mint64 m2 local 0=Some(Vptr sb(Ptrofs.repr 436)))by exact(Mem.load_store_same _ _ _ _ _ _ STORE). all: control_auto.
 assert(STATUS2:Mem.load Mint8unsigned m2 sb 436=Some(Vint(Int.repr 2))). all: control_auto.
 { rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint8unsigned sb 436)by auto. all: control_auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint8unsigned sb 436)by exact SVALID;control_auto;exact STATUS. all: control_auto. }
 assert(PERM:Mem.range_perm m2 local 0 8 Cur Freeable). all: control_auto.
 { intros ofs RANGE;control_auto;eapply Mem.perm_store_1;control_auto;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. all: control_auto. }
 destruct(Mem.range_perm_free _ _ _ _ PERM)as[mf FREE]. all: control_auto.
 assert(FL:Mem.free_list m2(blocks_of_env E.ge(ori_env local))=Some mf). all: control_auto.
 { change(Mem.free_list m2[(local,0,8)]=Some mf);control_auto;cbn[Mem.free_list];control_auto;rewrite FREE;control_auto;reflexivity. all: control_auto. }
 assert(ORIMATH:full_math_guarded E.ge(ori_env local)m2 ori_guard).
 { rewrite ori_guard_shape;unfold ori_guard_expr,ori_status,ori_struct,read_ori;cbn[full_math_guarded full_math_guarded_list];repeat split;intros;try exact I.
   - cbn[branch_rval]in H0;inversion H0;subst w;destruct v;cbn[full_binary_math_guard];try exact I;change(0<=1<32);lia.
   - destruct v,w;exact I. }
 eapply internal_function_total with(e:=ori_env local)(m1:=m1)(m2:=m2). all: control_auto.
 - cbn[fn_params fn_vars var_names];control_auto;repeat constructor;control_auto;cbn;control_auto;auto. all: control_auto.
 - change(Cexec.do_alloc_variables E.ge empty_env m[(S._orientation,tptr ori_type)]=(ori_env local,m1)). all: control_auto.
   cbn[Cexec.do_alloc_variables]. all: control_auto.
   change(match Mem.alloc m 0 8 with |(mm,b)=>(PTree.set S._orientation(b,tptr ori_type)empty_env,mm)end=(ori_env local,m1)). all: control_auto.
   rewrite ALLOC;control_auto;reflexivity. all: control_auto.
 - change(Cexec.sem_bind_parameters E.ge Control.quiet(ori_env local)m1[(S._orientation,tptr ori_type)][Vptr sb(Ptrofs.repr 436)]=Some m2). all: control_auto.
   cbn[Cexec.sem_bind_parameters]. all: control_auto. unfold ori_env at 1;control_auto;rewrite PTree.gss. all: control_auto.
   cbn[sem_cast classify_cast Cexec.do_assign_loc access_mode type_is_volatile attr_of_type attr_volatile tptr noattr Mptr Archi.ptr64 Mem.storev]. all: control_auto.
   rewrite Ptrofs.unsigned_zero,STORE;control_auto;reflexivity. all: control_auto.
 - rewrite orientation_body_shape;control_auto;apply sequence_total. all: control_auto.
   eapply if_pure_total with(v:=Vint Int.zero)(choice:=false). all: control_auto.
   + reflexivity. all: control_auto.
   + exact(ori_guard_warm _ _ _ LOAD STATUS2). all: control_auto.
   + reflexivity. all: control_auto.
   + apply skip_sequence_total. all: control_auto.
     eapply return_pure_total with(v:=Vptr sb(Ptrofs.repr 456))(res:=Vptr sb(Ptrofs.repr 456))(mf:=mf). all: control_auto.
     * reflexivity. all: control_auto.
     * exact(ori_return_value _ _ _ LOAD). all: control_auto.
     * reflexivity. all: control_auto.
     * exact FL. all: control_auto.
     * apply END. all: control_auto.
       eapply Mem.unchanged_on_trans with(m2:=m1);control_auto;[eapply Mem.alloc_unchanged_on;control_auto;exact ALLOC|]. all: control_auto.
       eapply Mem.unchanged_on_trans with(m2:=m2). all: control_auto.
       -- eapply Mem.store_unchanged_on;control_auto;[exact STORE|intros;control_auto;exact FRESH]. all: control_auto.
       -- eapply Mem.free_unchanged_on;control_auto;[exact FREE|intros;control_auto;exact FRESH]. all: control_auto.
Qed.

Theorem state_getter_total_cont : forall Q k m sb,
 Genv.find_symbol E.ge S._state=Some sb ->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 (forall mf,Mem.unchanged_on(getter_old_blocks m)m mf ->
 total E.ge Q(Returnstate(Vptr sb(Ptrofs.repr 456))(call_cont k)mf)) ->
 total E.ge Q(Callstate(Internal S.f_stateGetNedToBodyEulers_i)[]k m).
Proof.
 intros Q k m sb SYMBOL STATUS END. all: control_auto.
 destruct actual_orientation_target as(bori&ORISYM&ORIDEF). all: control_auto.
 eapply internal_function_total with(e:=empty_env)(m1:=m)(m2:=m). all: control_auto.
 - constructor. all: control_auto.
 - reflexivity. all: control_auto.
 - reflexivity. all: control_auto.
 - rewrite state_getter_shape;control_auto;apply return_start_total. all: control_auto.
   eapply pure_call_prefix_total with(fd:=Internal S.f_orientationGetEulers_i)(vs:=[Vptr sb(Ptrofs.repr 436)])(ty:=tptr euler_type). all: control_auto.
   + exists state_rf,(Econs state_arg Enil),(Vptr bori Ptrofs.zero),(Econs(Eval(Vptr sb(Ptrofs.repr 436))(tptr ori_type))Enil). all: control_auto.
     split;control_auto;[reflexivity|]. all: control_auto. split;control_auto;[reflexivity|]. all: control_auto. split;control_auto;[reflexivity|]. all: control_auto.
     split;control_auto;[apply state_rf_value;control_auto;exact ORISYM|]. all: control_auto.
     split;control_auto;[cbn[pure_args];control_auto;rewrite(state_arg_value _ _ SYMBOL);control_auto;reflexivity|]. all: control_auto.
     eapply red_call with(tyargs:=[tptr ori_type])(tyres:=tptr euler_type)(cconv:=cc_default);control_auto;[exact ORIDEF| |reflexivity|reflexivity]. all: control_auto.
     econstructor;control_auto;[reflexivity|constructor]. all: control_auto.
   + eapply orientation_getter_total_cont;control_auto;[exact STATUS|]. all: control_auto.
     intros mf FRAME;control_auto;cbn[call_cont]. all: control_auto. apply return_to_caller_total. all: control_auto.
     eapply return_value_total with(res:=Vptr sb(Ptrofs.repr 456))(mf:=mf). all: control_auto.
     * reflexivity. all: control_auto.
     * reflexivity. all: control_auto.
     * apply END;control_auto;exact FRAME. all: control_auto.
Qed.

Lemma small_sine_body_total_cont : forall (ge:Csem.genv) Q k local m table a lookup mf,
 0<=Int.signed a<=6433 ->Mem.load Mint32 m local 0=Some(Vint a) ->
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 Mem.free_list m(blocks_of_env ge(angle_env local))=Some mf ->
 total ge Q(Returnstate(Vint(lookup(Int.signed a)))(call_cont k)mf) ->
 total ge Q(State PlainBody.fun_sin PlainBody.body k(angle_env local)m).
Proof.
 intros ge Q k local m table a lookup mf B LOAD SYMBOL TABLE FREE END.
 assert(G:Int.cmp Cgt a(Int.repr 6433)=false).
 { destruct(Int.cmp Cgt a(Int.repr 6433))eqn:G;auto;apply cmp_gt_6433 in G;lia. }
 assert(N:Int.cmp Clt a(Int.repr(-6433))=false).
 { destruct(Int.cmp Clt a(Int.repr(-6433)))eqn:N;auto;apply cmp_lt_neg6433 in N;lia. }
 assert(P:Int.cmp Cge a Int.zero=true)by(apply cmp_nonneg;lia).
 pose proof(full_sine_front_math_guards ge local m a ltac:(lia) LOAD)as[UP[LOW[FG[NG[PR NR]]]]].
 pose proof(full_lookup_math_positive ge local m table a SYMBOL LOAD)as LOOKMATH.
 assert(RGMATH:full_math_guarded ge(angle_env local)m return_guard).
 { change(full_math_guarded ge(angle_env local)m(Ebinop Oge read_angle(Eval(Vint Int.zero)tint)tint));cbn[read_angle full_math_guarded];repeat split;intros;try exact I;destruct v,w;exact I. }
 rewrite body_shape;apply sequence_total.
 - control_auto.
 - control_auto.
 - apply sequence_total;control_auto.
   eapply while_false_pure_total with(v:=Vint Int.zero);control_auto.
   + apply upper_guard_simple.
   + apply upper_guard_false with(a:=a);auto;lia.
   + reflexivity.
   + apply skip_sequence_total;control_auto.
     eapply while_false_pure_total with(v:=Vint Int.zero);control_auto.
     * apply lower_guard_simple.
     * apply lower_guard_false with(a:=a);auto;lia.
     * reflexivity.
     * apply skip_sequence_total;control_auto.
       apply sequence_total;control_auto.
       change(total ge Q(State fun_sin(Sifthenelse fold_guard fold_yes fold_no)(Kseq return_stmt k)(angle_env local)m)).
       eapply if_pure_total with(v:=Vint Int.zero)(choice:=false);control_auto.
       -- reflexivity.
       -- rewrite(fold_guard_value _ _ _ _ LOAD),G;reflexivity.
       -- reflexivity.
       -- change(total ge Q(State fun_sin(Sifthenelse fold_negative_guard fold_negative_yes Sskip)(Kseq return_stmt k)(angle_env local)m)).
          eapply if_pure_total with(v:=Vint Int.zero)(choice:=false);control_auto.
          ++ reflexivity.
          ++ rewrite(fold_negative_guard_value _ _ _ _ LOAD),N;reflexivity.
          ++ reflexivity.
          ++ apply skip_sequence_total;control_auto.
             change(total ge Q(State fun_sin(Sifthenelse return_guard return_positive return_negative)k(angle_env local)m)).
             eapply if_pure_total with(v:=Vint Int.one)(choice:=true);control_auto.
             ** reflexivity.
             ** rewrite(return_guard_value _ _ _ _ LOAD),P;reflexivity.
             ** reflexivity.
             ** eapply return_pure_total with(v:=Vint(lookup(Int.signed a)))(res:=Vint(lookup(Int.signed a)))(mf:=mf);control_auto.
                --- reflexivity.
                --- apply lookup_value with(table:=table)(a:=a);auto;[lia|apply TABLE;lia].
                --- reflexivity.
                --- exact FREE.
                --- exact END.
Qed.

Theorem sin_entry_total_cont : forall (ge:Csem.genv)Q k m table a lookup,
 0<=Int.signed a<=6433 ->Genv.find_symbol ge S._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf ->
 total ge Q(Returnstate(Vint(lookup(Int.signed a)))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_sin)[Vint a]k m).
Proof.
 intros ge Q k m table a lookup B SYMBOL TABLE END.
 rewrite actual_sin_body.
 destruct(Mem.alloc m 0 4)as[m1 local]eqn:ALLOC.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;exact ALLOC).
 assert(TVALID:Mem.valid_block m table)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;apply(TABLE 0);lia|constructor]).
 assert(NE:table<>local)by(congruence).
 assert(VAF:Mem.valid_access m1 Mint32 local 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn;lia|exists 0;reflexivity]. }
 assert(VAW:Mem.valid_access m1 Mint32 local 0 Writable)by(eapply Mem.valid_access_freeable_any;exact VAF).
 destruct(Mem.valid_access_store _ _ _ _(Vint a)VAW)as[m2 STORE].
 assert(PERM:Mem.range_perm m2 local 0 4 Cur Freeable).
 { intros ofs RANGE;eapply Mem.perm_store_1;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. }
 destruct(Mem.range_perm_free _ _ _ _ PERM)as[mf FREE].
 eapply internal_function_total with(e:=angle_env local)(m1:=m1)(m2:=m2);control_auto.
 - cbn[PlainBody.fun_sin fn_params fn_vars var_names];repeat constructor;cbn;auto.
 - change(Cexec.do_alloc_variables ge empty_env m[(S._angle,tint)]=(angle_env local,m1)).
   cbn[Cexec.do_alloc_variables];change(match Mem.alloc m 0 4 with|(mm,bb)=>(PTree.set S._angle(bb,tint)empty_env,mm)end=(angle_env local,m1));rewrite ALLOC;reflexivity.
 - apply bind_angle;exact STORE.
 - eapply small_sine_body_total_cont with(table:=table)(a:=a)(lookup:=lookup)(mf:=mf);control_auto;auto.
   + exact(Mem.load_store_same _ _ _ _ _ _ STORE).
   + intros n NB;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto.
     rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID;apply TABLE;exact NB.
   + rewrite angle_env_blocks;cbn[Mem.free_list];rewrite FREE;reflexivity.
   + apply END;eapply Mem.unchanged_on_trans with(m2:=m1);[eapply Mem.alloc_unchanged_on;exact ALLOC|].
     eapply Mem.unchanged_on_trans with(m2:=m2).
     * eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
     * eapply Mem.free_unchanged_on;[exact FREE|intros;exact FRESH].
Qed.

Print Assumptions sin_entry_total_cont.
