From Stdlib Require Import List ZArith Lia Bool String FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Determinism Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter AttitudeRotate AttitudeEntry.
From StabWarmSupport Require Import WarmMemory WarmFrame WarmGetter WarmState WarmCosPreparation RotationCalls RotationTotal EntryControl EntryTotal CallPrefix CallComma.
Import ListNotations.
Open Scope Z_scope.
Local Open Scope string_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

(** This new certificate records active source control at every original Csem
    state.  It is additional evidence; closed endpoint proofs are not changed. *)
Definition ordinary_warm_functions:list function:=
 [S.f_stab_sp_rotate_i;S.f_stateGetNedToBodyEulers_i;S.f_pprz_itrig_cos].
Definition warm_functions:list function:=
 S.f_stab_sp_to_eulers_i::S.f_orientationGetEulers_i::S.f_pprz_itrig_sin::ordinary_warm_functions.
Definition entry_else1:statement:=match fn_body S.f_stab_sp_to_eulers_i with Sifthenelse _ _ n=>n|_=>Sskip end.
Definition entry_else2:statement:=match entry_else1 with Sifthenelse _ _ n=>n|_=>Sskip end.
Definition entry_format:statement:=match entry_else2 with Sifthenelse _ y _=>y|_=>Sskip end.
Definition entry_selected_first:statement:=match ltp_selected with Ssequence a _=>a|_=>Sskip end.
Definition entry_selected_tail:statement:=match ltp_selected with Ssequence _ b=>b|_=>Sskip end.
Definition entry_selected_copy:statement:=match entry_selected_tail with Ssequence a _=>a|_=>Sskip end.
Definition warm_entry_statements:list statement:=
 [fn_body S.f_stab_sp_to_eulers_i;entry_else1;entry_else2;entry_format;ltp_selected;
 entry_selected_first;entry_selected_tail;entry_selected_copy;Sreturn None;Sskip].
Definition orientation_first:statement:=match fn_body S.f_orientationGetEulers_i with Ssequence a _=>a|_=>Sskip end.
Definition orientation_return:statement:=match fn_body S.f_orientationGetEulers_i with Ssequence _ b=>b|_=>Sskip end.
Definition warm_orientation_statements:list statement:=
 [fn_body S.f_orientationGetEulers_i;orientation_first;orientation_return;Sskip].
Definition warm_sine_statements:list statement:=[PlainBody.body;norm;upper_loop;lower_loop;Ssequence fold_stmt return_stmt;fold_stmt;fold_no;return_stmt;return_positive;Sskip].
Definition not_goto(st:statement):Prop:=match st with Sgoto _=>False|_=>True end.
Definition allowed_statement(f:function)(st:statement):Prop:=
 (In f ordinary_warm_functions /\not_goto st) \/
 (f=S.f_stab_sp_to_eulers_i /\In st warm_entry_statements) \/
 (f=S.f_orientationGetEulers_i /\In st warm_orientation_statements) \/
 (f=S.f_pprz_itrig_sin /\In st warm_sine_statements).
Definition SourceControl(s:Csem.state):Prop:=
 match s with
 |State f st _ _ _=>allowed_statement f st
 |ExprState f a _ _ _=>In f warm_functions /\no_builtin a=true
 |Callstate(Internal f)_ _ _=>In f warm_functions
 |Callstate(External _ _ _ _)_ _ _=>False
 |Returnstate _ _ _=>True
 |Stuckstate=>False end.
Class WarmFunction(f:function):Prop:={warm_function:In f warm_functions}.
Class WarmStatement(f:function)(st:statement):Prop:={warm_statement:allowed_statement f st}.
Class Nonbuiltin(a:expr):Prop:={nonbuiltin:no_builtin a=true}.
Class Controlled(s:Csem.state):Prop:={controlled:SourceControl s}.
Lemma simple_no_builtin a:simple a=true->no_builtin a=true.
Proof. induction a;cbn[simple no_builtin];intros H;core_unpack;try discriminate;core_build;eauto. Qed.
#[export] Hint Extern 3 (Nonbuiltin _) => constructor;first[reflexivity|eapply simple_no_builtin;eassumption|apply quiet_no_builtin;eassumption|apply core_expr_no_builtin;eassumption] : typeclass_instances.

#[export] Hint Extern 3 (WarmFunction _) => constructor;unfold warm_functions,ordinary_warm_functions;cbn;auto 10 : typeclass_instances.
#[export] Hint Extern 4 (WarmStatement _ _) => constructor;unfold allowed_statement,ordinary_warm_functions,warm_entry_statements,warm_orientation_statements,warm_sine_statements;cbn;first[solve[left;split;[auto 12|exact I]]|solve[right;left;split;[reflexivity|auto 12]]|solve[right;right;left;split;[reflexivity|auto 8]]|solve[right;right;right;split;[reflexivity|auto 12]]] : typeclass_instances.
#[export] Instance expr_controlled f a k e m `{WarmFunction f} `{Nonbuiltin a}:Controlled(ExprState f a k e m).
Proof. constructor;split;[exact warm_function|exact nonbuiltin]. Qed.
#[export] Instance call_controlled f args k m `{WarmFunction f}:Controlled(Callstate(Internal f)args k m).
Proof. constructor;exact warm_function. Qed.
#[export] Instance state_controlled f st k e m `{WarmStatement f st}:Controlled(State f st k e m).
Proof. constructor;exact warm_statement. Qed.
#[export] Instance return_controlled v k m:Controlled(Returnstate v k m).
Proof. constructor;exact I. Qed.

Inductive source_total(ge:Csem.genv)(Q:val->mem->Prop):Csem.state->Prop:=
| source_total_final:forall v m,Q v m->source_total ge Q(Returnstate v Kstop m)
| source_total_next:forall s,SourceControl s->(exists t n,Csem.step ge s t n)->
 (forall t n,Csem.step ge s t n->source_total ge Q n)->source_total ge Q s.
Lemma source_total_every_prefix ge Q s t n:
 source_total ge Q s->star Csem.step ge s t n->SourceControl n.
Proof.
 intros TOTAL PATH;revert TOTAL;induction PATH;intros TOTAL.
 - inversion TOTAL;subst;[exact I|assumption].
 - apply IHPATH;inversion TOTAL;subst;[exfalso;eapply Total.final_nostep;eauto|eauto].
Qed.
Lemma source_total_forget ge Q s:source_total ge Q s->Total.total ge Q s.
Proof. intro T;induction T;[constructor;assumption|apply Total.total_next;assumption]. Qed.

Definition total:=source_total.
Lemma singleton_total : forall ge Q s next rule, forall {CURRENT:Controlled s},
 callback_free_state s->silent_state ge s->
 Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet s=[TR rule E0 next]->
 total ge Q next->total ge Q s.
Proof.
 intros ge Q s next rule CURRENT CB SIL DS END;apply source_total_next;[exact(@controlled s CURRENT)| |].
 - exists E0,next;apply(proj1(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet s E0 next CB SIL));exists rule;rewrite DS;cbn;auto.
 - intros t n STEP;destruct(proj2(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet s t n CB SIL)STEP)as[r IN].
   rewrite DS in IN;cbn in IN;destruct IN as[EQ|NO];[inversion EQ;subst;exact END|contradiction].
Qed.

Lemma total_next ge Q s `{Controlled s}:
 (exists t n,Csem.step ge s t n)->
 (forall t n,Csem.step ge s t n->total ge Q n)->total ge Q s.
Proof. intros;apply source_total_next;[exact controlled|assumption|assumption]. Qed.

Theorem pure_prefix_total : forall ge Q f e m k a v, forall {CF:WarmFunction f},
 simple a=true -> pure_rval ge e m a=Some v ->
 total ge Q (ExprState f (Eval v (typeof a)) k e m) ->
 total ge Q (ExprState f a k e m).
Proof.
 intros ge Q f e m k.
 apply (well_founded_induction (well_founded_ltof _ expr_rank)
   (fun a=>forall v, forall {CF:WarmFunction f}, simple a=true -> pure_rval ge e m a=Some v ->
    total ge Q (ExprState f (Eval v (typeof a)) k e m) ->
    total ge Q (ExprState f a k e m))).
 intros a IH v CF SA PV END.
 destruct a eqn:EA;try discriminate SA;try discriminate PV.
 all: try (simpl in PV;inversion PV;subst;exact END).
 all: apply total_next.
 all:try match goal with |- Controlled _=>typeclasses eauto end.
 all: try (eapply simple_nonvalue_progress;eauto;intros;discriminate).
 all: intros t next STEP;destruct STEP as [ES|SS].
 all: try (inversion SS;subst;discriminate).
 all: destruct(simple_estep _ _ _ _ _ _ _ _ SA ES) as [BAD|[a'[EQ[TY[SA' PV']]]]].
 all: try (exfalso;eapply(simple_estep_not_stuck _ _ _ _ _ _ _ _ _ SA PV ES);exact BAD).
 all: subst next;apply IH with(v:=v);auto.
 all: try (unfold ltof;eapply simple_estep_rank;eauto).
 all: try (rewrite <- PV';exact PV).
 all: try (rewrite TY;exact END).
Qed.

Theorem flat_prefix_total : forall ge Q f e k a m v mf, forall {CF:WarmFunction f},
 flat_expr a=true -> core_expr a=true -> flat_eval ge e m a=Some(v,mf) ->
 total ge Q (ExprState f (Eval v (typeof a)) k e mf) ->
 total ge Q (ExprState f a k e m).
Proof.
 intros ge Q f e k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>forall m v mf, forall {CF:WarmFunction f},flat_expr a=true -> core_expr a=true ->
   flat_eval ge e m a=Some(v,mf) ->
   total ge Q (ExprState f (Eval v (typeof a)) k e mf) -> total ge Q (ExprState f a k e m))).
 intros a IH m v mf CF FL CO EV END.
 destruct a eqn:EA;try discriminate FL.
 all: try (simpl in EV;inversion EV;subst;exact END).
 all: apply total_next.
 all:try match goal with |- Controlled _=>typeclasses eauto end.
 all: try (eapply flat_nonvalue_progress;eauto;intros;discriminate).
 all: intros t next STEP;destruct STEP as[ES|SS].
 all: try(inversion SS;subst;discriminate).
 all: destruct(flat_estep _ _ _ _ _ _ _ _ FL CO ES) as[BAD|[a'[m'[EQ[TY[FL'[CO' EV']]]]]]].
 all: try(exfalso;eapply(flat_estep_not_stuck _ _ _ _ _ _ _ _ _ _ FL EV ES);exact BAD).
 all: subst next;apply IH with(v:=v)(mf:=mf);auto.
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

Lemma quiet_singleton_total : forall ge Q f a k e m next rule, forall {CF:WarmFunction f},
  quiet_expr a=true ->
  Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet
    (ExprState f a k e m) = [TR rule E0 next] ->
  total ge Q next -> total ge Q (ExprState f a k e m).
Proof.
  intros ge Q f a k e m next rule CF QUIET DS END.
  eapply singleton_total;try typeclasses eauto; eauto using quiet_expression_silent.
  apply quiet_no_builtin; exact QUIET.
Qed.

Lemma quiet_successors_total : forall ge Q f a k e m, forall {CF:WarmFunction f},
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
  intros ge Q f a k e m CF QUIET [rule [t [next IN]]] ALL.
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

Lemma simple_args_no_builtin args:simple_args args=true->no_builtin_list args=true.
Proof. induction args;cbn[simple_args no_builtin_list];intros H;core_unpack;core_build;eauto using simple_no_builtin. Qed.
Lemma pure_call_no_builtin ge e m a fd vs ty:pure_call ge e m a fd vs ty->no_builtin a=true.
Proof.
 intros[rf[args[vf[vals[EQ[SR[SA REST]]]]]]];subst a;cbn[no_builtin].
 rewrite(simple_no_builtin rf SR),(simple_args_no_builtin args SA);reflexivity.
Qed.
#[export] Hint Extern 2 (Nonbuiltin _) => constructor;eapply pure_call_no_builtin;eassumption : typeclass_instances.
#[export] Instance comma_nonbuiltin a b ty `{Nonbuiltin a} `{Nonbuiltin b}:Nonbuiltin(Ecomma a b ty).
Proof. constructor;cbn[no_builtin];rewrite(@nonbuiltin a H),(@nonbuiltin b H0);reflexivity. Qed.
#[export] Instance seqor_nonbuiltin a b ty `{Nonbuiltin a} `{Nonbuiltin b}:Nonbuiltin(Eseqor a b ty).
Proof. constructor;cbn[no_builtin];rewrite(@nonbuiltin a H),(@nonbuiltin b H0);reflexivity. Qed.
#[export] Instance paren_nonbuiltin a ct ty `{Nonbuiltin a}:Nonbuiltin(Eparen a ct ty).
Proof. constructor;exact(@nonbuiltin a H). Qed.

Theorem pure_call_prefix_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k a fd vs ty,
 pure_call ge e m a fd vs ty ->
 total ge Q(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->
 total ge Q(ExprState f a k e m).
Proof.
 intros ge Q f CF e m k.
 apply(well_founded_induction(well_founded_ltof _ call_rank)
  (fun a=>forall fd vs ty,pure_call ge e m a fd vs ty ->
  total ge Q(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->total ge Q(ExprState f a k e m))).
 intros a IH fd vs ty PC END.
 apply total_next.
 - typeclasses eauto.
 - pose proof(call_immediate _ _ _ _ _ _ _ PC)as IM.
   inversion IM;subst.
   + destruct PC as[rf[args[vf[vals[EQ _]]]]];discriminate.
   + eexists;eexists;left;eapply step_lred;eauto.
   + eexists;eexists;left;eapply step_rred;eauto.
   + inversion H;subst;exists E0,(Callstate fd0 args(Kcall f e C ty0 k)m);left;eapply Csem.step_call with(C:=C);eauto.
 - intros t next[ES|SS];[|destruct PC as[rf[args[vf[vals[EQ _]]]]];subst a;inversion SS].
   inversion ES;subst.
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
 total ge Q(Callstate fd vs(Kcall f e(fun x=>Ecomma x b ty)ret k)m) ->
 total ge Q(ExprState f(Ecomma a b ty)k e m).
Proof.
 intros ge Q f CF e m k b NB.
 apply(well_founded_induction(well_founded_ltof _ call_rank)
  (fun a=>forall ty fd vs ret,pure_call ge e m a fd vs ret ->
   total ge Q(Callstate fd vs(Kcall f e(fun x=>Ecomma x b ty)ret k)m) ->
   total ge Q(ExprState f(Ecomma a b ty)k e m))).
 intros a IH ty fd vs ret PC END.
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
   inversion ES;subst.
   + destruct(comma_context_split LV C a0 a b ty H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
     rewrite SUB in PC.
     destruct(call_lred ge e m LV D a0 a' m' fd vs ret DC eq_refl H6 PC)as[MM[PC' RK]].
     subst m';rewrite(COMP a');eapply IH;[unfold ltof;rewrite SUB;exact RK|exact PC'|exact END].
   + destruct(comma_context_split RV C a0 a b ty H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6;subst;destruct PC as[rf[args[vf[vals[SH _]]]]];discriminate.
     * rewrite SUB in PC.
       destruct(call_rred ge e m D a0 a' m' t fd vs ret DC H6 PC)as[MM[PC' RK]].
       subst m';rewrite(COMP a');eapply IH;[unfold ltof;rewrite SUB;exact RK|exact PC'|exact END].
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
 eapply quiet_successors_total with(CF:=CF);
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
 eapply quiet_successors_total with(CF:=CF);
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
 quiet_expr b=true ->
 total ge Q(ExprState f(Eparen b type_bool tint)k e m) ->
 total ge Q(ExprState f(Eseqor a b tint)k e m).
Proof.
 intros ge Q f CF e m k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>forall b,simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
  quiet_expr b=true ->total ge Q(ExprState f(Eparen b type_bool tint)k e m) ->
  total ge Q(ExprState f(Eseqor a b tint)k e m))).
 intros a IH b SA EV TY QB END.
 destruct(literal RV a)eqn:NL.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst v;cbn[typeof]in TY;subst t.
   eapply quiet_singleton_total with(CF:=CF)(rule:="red_seqor_false").
   + cbn[quiet_expr];rewrite QB;reflexivity.
   + reflexivity.
   + exact END.
 - apply total_next;[typeclasses eauto| |].
   + assert(OUT:imm_safe ge e RV(Eseqor a b tint)m).
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqor x b tint);[constructor;constructor|exact NL|].
       apply simple_immediate;[exact SA|rewrite EV;discriminate]. }
     inversion OUT;subst.
     * eexists;eexists;left;eapply step_lred;eauto.
     * eexists;eexists;left;eapply step_rred;eauto.
     * inversion H;subst;exists E0,(Callstate fd args(Kcall f e C ty k)m);left;eapply Csem.step_call with(C:=C);eauto.
   + intros t next[ES|SS];[|inversion SS].
     inversion ES;subst.
     * destruct(seqor_context_split LV C a0 a b tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_lred;eauto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
       inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
       -- unfold ltof;eapply simple_estep_rank;eauto.
       -- exact SS.
       -- rewrite <-PP;exact EV.
       -- rewrite TT;exact TY.
       -- exact QB.
       -- exact END.
     * destruct(seqor_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6;subst;discriminate NL.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
          { rewrite SUB;eapply step_rred;eauto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
          inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
          ++ unfold ltof;eapply simple_estep_rank;eauto.
          ++ exact SS.
          ++ rewrite <-PP;exact EV.
          ++ rewrite TT;exact TY.
          ++ exact QB.
          ++ exact END.
     * destruct(seqor_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA]).
          inversion H6;subst;discriminate.
     * exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end.
       eapply(seqor_pure_not_stuck ge e m a b tint(Vint Int.zero)SA EV NL);[exact H6|symmetry;exact H0].
Qed.

Theorem pure_paren_zero_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k a,
 simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
 total ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m) ->
 total ge Q(ExprState f(Eparen a type_bool tint)k e m).
Proof.
 intros ge Q f CF e m k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
  total ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m) ->
  total ge Q(ExprState f(Eparen a type_bool tint)k e m))).
 intros a IH SA EV TY END.
 destruct(literal RV a)eqn:NL.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst v;cbn[typeof]in TY;subst t.
   eapply quiet_singleton_total with(CF:=CF)(rule:="red_paren").
   + reflexivity.
   + reflexivity.
   + exact END.
 - apply total_next;[typeclasses eauto| |].
   + assert(OUT:imm_safe ge e RV(Eparen a type_bool tint)m).
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eparen x type_bool tint);[constructor;constructor|exact NL|].
       apply simple_immediate;[exact SA|rewrite EV;discriminate]. }
     inversion OUT;subst.
     * eexists;eexists;left;eapply step_lred;eauto.
     * eexists;eexists;left;eapply step_rred;eauto.
     * inversion H;subst;exists E0,(Callstate fd args(Kcall f e C ty k)m);left;eapply Csem.step_call with(C:=C);eauto.
   + intros t next[ES|SS];[|inversion SS].
     inversion ES;subst.
     * destruct(paren_context_split LV C a0 a type_bool tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_lred;eauto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
       inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
       -- unfold ltof;eapply simple_estep_rank;eauto.
       -- exact SS.
       -- rewrite <-PP;exact EV.
       -- rewrite TT;exact TY.
       -- exact END.
     * destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6;subst;discriminate NL.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
          { rewrite SUB;eapply step_rred;eauto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
          inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
          ++ unfold ltof;eapply simple_estep_rank;eauto.
          ++ exact SS.
          ++ rewrite <-PP;exact EV.
          ++ rewrite TT;exact TY.
          ++ exact END.
     * destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA]).
          inversion H6;subst;discriminate.
     * exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end.
       eapply(paren_pure_not_stuck ge e m a type_bool tint(Vint Int.zero)SA EV NL);[exact H6|symmetry;exact H0].
Qed.

Ltac control_auto:=try match goal with
 | |- WarmFunction _=>typeclasses eauto
 | |- WarmStatement _ _=>typeclasses eauto
 | |- Controlled _=>typeclasses eauto
 | |- Nonbuiltin _=>typeclasses eauto end.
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
