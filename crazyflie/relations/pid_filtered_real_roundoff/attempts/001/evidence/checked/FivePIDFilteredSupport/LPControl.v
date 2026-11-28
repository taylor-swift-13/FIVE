From Stdlib Require Import List String Arith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FivePIDRecheckSupport Require Import MathGuards.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDFiltered Require Import Spec.
From FivePIDFilteredSupport Require Import Tracked.
Import ListNotations.
Local Open Scope string_scope.
Definition allowed_statements:=Spec.lp_statements.
Class AllowedStatement(st:statement):Prop:={allowed_statement:In st allowed_statements}.
#[export] Hint Extern 2 (AllowedStatement _) =>constructor;unfold allowed_statements,Spec.lp_statements;
 cbn[map seq List.app In head source_tail fn_body FiveCrazyfliePID.Source.f_lpf2pApply];auto 60 : typeclass_instances.
Lemma state_control:forall st k e m,AllowedStatement st->SourceControl(State FiveCrazyfliePID.Source.f_lpf2pApply st k e m).
Proof. intros;right;left;split;[reflexivity|exact(@allowed_statement st H)]. Qed.
Lemma expression_control:forall a k e m,fp_math_guarded FiveCrazyfliePID.Execution.ge e m a->SourceControl(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m).
Proof. intros;split;[right;left;reflexivity|intros;assumption]. Qed.
Lemma singleton_total:forall Q s next rule,
 SourceControl s->callback_free_state s->silent_state FiveCrazyfliePID.Execution.ge s->
 Cexec.do_step FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet s=[TR rule E0 next]->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q next->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q s.
Proof.
 intros Q s next rule CURRENT CB SIL DS END;apply FivePIDFilteredSupport.Tracked.next;[exact CURRENT| |].
 - exists E0,next;apply(proj1(pure_do_step_exact FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL));exists rule;rewrite DS;cbn;auto.
 - intros t n STEP;destruct(proj2(pure_do_step_exact FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL)STEP)as[r IN].
   rewrite DS in IN;cbn in IN;destruct IN as[EQ|NO];[inversion EQ;subst;exact END|contradiction].
Qed.
Lemma sequence_total:forall Q a b k e m,AllowedStatement(Ssequence a b)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply a(Kseq b k)e m)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Ssequence a b)k e m).
Proof. intros;eapply singleton_total with(rule:="step_seq");eauto using state_control,Control.statement_silent;reflexivity. Qed.
Lemma skip_sequence_total:forall Q st k e m,FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply st k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply Sskip(Kseq st k)e m).
Proof. intros;eapply singleton_total with(rule:="step_skip_seq");eauto using Control.statement_silent;try reflexivity;apply state_control;typeclasses eauto. Qed.
Lemma do_total:forall Q a k e m,AllowedStatement(Sdo a)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a(Kdo k)e m)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sdo a)k e m).
Proof. intros;eapply singleton_total with(rule:="step_do_1");eauto using state_control,Control.statement_silent;reflexivity. Qed.
Lemma do_value_total:forall Q v ty k e m,FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply Sskip k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(Eval v ty)(Kdo k)e m).
Proof. intros;eapply singleton_total with(rule:="step_do_2");eauto using Control.literal_silent;try reflexivity;apply expression_control;exact I. Qed.
Lemma if_start_total:forall Q a yes no k e m,AllowedStatement(Sifthenelse a yes no)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a(Kifthenelse yes no k)e m)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sifthenelse a yes no)k e m).
Proof. intros;eapply singleton_total with(rule:="step_ifthenelse_1");eauto using state_control,Control.statement_silent;reflexivity. Qed.
Lemma if_value_total:forall Q v ty yes no k e m choice,bool_val v ty m=Some choice->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(if choice then yes else no)k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(Eval v ty)(Kifthenelse yes no k)e m).
Proof.
 intros Q v ty yes no k e m choice B END;eapply singleton_total with(rule:="step_ifthenelse_2");
 eauto using Control.literal_silent;try(apply expression_control;exact I);try reflexivity.
 unfold Cexec.do_step;cbn -[bool_val];rewrite B;reflexivity.
Qed.
Lemma return_start_total:forall Q a k e m,AllowedStatement(Sreturn(Some a))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a(Kreturn k)e m)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sreturn(Some a))k e m).
Proof. intros;eapply singleton_total with(rule:="step_return_1");eauto using state_control,Control.statement_silent;reflexivity. Qed.
Lemma return_value_total:forall Q v ty k e m result mf,sem_cast v ty(fn_return FiveCrazyfliePID.Source.f_lpf2pApply)m=Some result->Mem.free_list m(blocks_of_env FiveCrazyfliePID.Execution.ge e)=Some mf->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate result(call_cont k)mf)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(Eval v ty)(Kreturn k)e m).
Proof.
 intros Q v ty k e m result mf CAST FREE END;eapply singleton_total with(rule:="step_return_2");eauto using Control.literal_silent;try(apply expression_control;exact I);try reflexivity.
 change(sem_cast v ty tfloat m=Some result)in CAST.
 unfold Cexec.do_step;cbn -[sem_cast Mem.free_list];rewrite CAST,FREE;reflexivity.
Qed.
Lemma return_to_caller_total:forall Q v e C ty k m,
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(C(Eval v ty))k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate v(Kcall FiveCrazyfliePID.Source.f_lpf2pApply e C ty k)m).
Proof. intros;eapply singleton_total with(rule:="step_returnstate");eauto using Control.return_silent;try exact I;reflexivity. Qed.

Lemma pure_math_step:forall a k e m t a',simple a=true->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a->
 Csem.estep FiveCrazyfliePID.Execution.ge(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m)t(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a' k e m)->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a'.
Proof. intros;destruct(fp_math_estep _ _ _ _ _ _ _ _ H H0 H1)as[BAD|[b[EQ[SB MATH]]]];[discriminate|inversion EQ;subst;exact MATH]. Qed.
Theorem pure_prefix_total:forall Q e m k a v,simple a=true->pure_rval FiveCrazyfliePID.Execution.ge e m a=Some v->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(Eval v(typeof a))k e m)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m).
Proof.
 intros Q e m k;apply(well_founded_induction(well_founded_ltof _ Total.expr_rank)(fun a=>forall v,simple a=true->pure_rval FiveCrazyfliePID.Execution.ge e m a=Some v->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(Eval v(typeof a))k e m)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m))).
 intros a IH v SA PV MG END;destruct a eqn:EA;try discriminate SA;try discriminate PV.
 all:try(simpl in PV;inversion PV;subst;exact END).
 all:apply FivePIDFilteredSupport.Tracked.next;[apply expression_control;exact MG| |].
 all:try(eapply Total.simple_nonvalue_progress;eauto;intros;discriminate).
 all:intros t next STEP;destruct STEP as[ES|SS];[|inversion SS;subst;discriminate].
 all:destruct(simple_estep _ _ _ _ _ _ _ _ SA ES)as[BAD|[a'[EQ[TY[SA' PV']]]]].
 all:try(exfalso;eapply(Total.simple_estep_not_stuck _ _ _ _ _ _ _ _ _ SA PV ES);exact BAD).
 all:subst next;apply IH with(v:=v);auto.
 all:try(unfold ltof;eapply Total.simple_estep_rank;eauto).
 all:try(rewrite <-PV';exact PV).
 all:try solve[match goal with ES:Csem.estep FiveCrazyfliePID.Execution.ge(ExprState FiveCrazyfliePID.Source.f_lpf2pApply ?aa ?kk ?ee ?mm)?tt(ExprState FiveCrazyfliePID.Source.f_lpf2pApply ?bb ?kk ?ee ?mm),SS:simple ?aa=true,GG:fp_math_guarded FiveCrazyfliePID.Execution.ge ?ee ?mm ?aa|-_=>exact(pure_math_step aa kk ee mm tt bb SS GG ES)end].
 all:try(rewrite TY;exact END).
Qed.
Lemma if_pure_total:forall Q a yes no k e m v choice,AllowedStatement(Sifthenelse a yes no)->
 simple a=true->pure_rval FiveCrazyfliePID.Execution.ge e m a=Some v->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a->bool_val v(typeof a)m=Some choice->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(if choice then yes else no)k e m)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sifthenelse a yes no)k e m).
Proof. intros;eapply if_start_total;[eassumption|];eapply pure_prefix_total;eauto;eapply if_value_total;eauto. Qed.
Lemma return_pure_total:forall Q a k e m v result mf,AllowedStatement(Sreturn(Some a))->
 simple a=true->pure_rval FiveCrazyfliePID.Execution.ge e m a=Some v->fp_math_guarded FiveCrazyfliePID.Execution.ge e m a->sem_cast v(typeof a)(fn_return FiveCrazyfliePID.Source.f_lpf2pApply)m=Some result->Mem.free_list m(blocks_of_env FiveCrazyfliePID.Execution.ge e)=Some mf->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate result(call_cont k)mf)->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sreturn(Some a))k e m).
Proof. intros;eapply return_start_total;[eassumption|];eapply pure_prefix_total;eauto;eapply return_value_total;eauto. Qed.
Lemma internal_function_total:forall Q args k m e m1 m2,
 list_norepet(var_names(fn_params FiveCrazyfliePID.Source.f_lpf2pApply)++var_names(fn_vars FiveCrazyfliePID.Source.f_lpf2pApply))->
 Cexec.do_alloc_variables FiveCrazyfliePID.Execution.ge empty_env m(fn_params FiveCrazyfliePID.Source.f_lpf2pApply++fn_vars FiveCrazyfliePID.Source.f_lpf2pApply)=(e,m1)->
 Cexec.sem_bind_parameters FiveCrazyfliePID.Execution.ge Control.quiet e m1(fn_params FiveCrazyfliePID.Source.f_lpf2pApply)args=Some m2->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(fn_body FiveCrazyfliePID.Source.f_lpf2pApply)k e m2)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)args k m).
Proof.
 intros Q args k m e m1 m2 NR AL BIND END;eapply singleton_total with(rule:="step_internal_function");try exact END;try(apply Control.internal_silent);try exact I.
 - right;left;reflexivity.
 - cbn[Cexec.do_step];destruct(list_norepet_dec ident_eq(var_names(fn_params FiveCrazyfliePID.Source.f_lpf2pApply)++var_names(fn_vars FiveCrazyfliePID.Source.f_lpf2pApply)));[rewrite AL,BIND;reflexivity|contradiction].
Qed.
Lemma binary_other:forall op v w,op<>Oadd->op<>Osub->op<>Omul->op<>Odiv->fp_binary_math_guard op v w.
Proof. intros;destruct op;try contradiction;destruct v;destruct w;exact I. Qed.
Lemma unary_other:forall op v,op<>Oneg->fp_unary_math_guard op v.
Proof. intros;destruct op;try contradiction;destruct v;exact I. Qed.
Ltac trivial_math:=cbn[fp_math_guarded fp_math_guarded_list];repeat split;intros;first[assumption|exact I|eapply binary_other;discriminate|eapply unary_other;discriminate].
Class GuardedExpression(e:env)(m:mem)(a:expr):Prop:={guarded_expression:fp_math_guarded FiveCrazyfliePID.Execution.ge e m a}.
#[export] Hint Extern 2(GuardedExpression _ _ _)=>constructor;trivial_math:typeclass_instances.
Lemma quiet_successors_total:forall Q a k e m,forall{MATH:GuardedExpression e m a},
 SideEffects.quiet_expr a=true->
 (exists rule t next,In(TR rule t next)(Cexec.do_step FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m)))->
 (forall rule t next,In(TR rule t next)(Cexec.do_step FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m))->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q next)->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m).
Proof.
 intros Q a k e m MATH QUIET[rule[t[next IN]]]ALL.
 assert(CB:callback_free_state(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m))by(apply SideEffects.quiet_no_builtin;exact QUIET).
 assert(SIL:silent_state FiveCrazyfliePID.Execution.ge(ExprState FiveCrazyfliePID.Source.f_lpf2pApply a k e m))by(apply SideEffects.quiet_expression_silent;exact QUIET).
 apply FivePIDFilteredSupport.Tracked.next;[apply expression_control;exact(@guarded_expression e m a MATH)| |].
 - exists t,next;apply(proj1(pure_do_step_exact FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL));exists rule;exact IN.
 - intros u n STEP;destruct(proj2(pure_do_step_exact FiveCrazyfliePID.Execution.ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL)STEP)as[r R];eapply ALL;exact R.
Qed.
