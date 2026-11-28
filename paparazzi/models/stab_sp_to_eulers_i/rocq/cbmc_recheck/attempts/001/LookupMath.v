From Stdlib Require Import List String ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From FiveShared.verification Require Import Obligations.
From PprzTrigRelationSupport Require Import BranchPure PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTotalTiltSupport Require Import AttitudeTrig.
From StabCbmcAttempt001 Require Import ObserverExpressions LookupAssertion FullMathGuards RuntimeGuards StackPermissions SourceMathFoundation SourceMathCos SourceArrayGuards.
Import ListNotations.
Local Open Scope string_scope.
Open Scope Z_scope.
Local Opaque X.ge P.prog.
Module M:=SourceMathFoundation.
Module MC:=SourceMathCos.
Ltac lookup_math_auto:=first[assumption|solve[
 cbn[full_math_guarded full_math_guarded_list];repeat split;intros;try assumption;
 repeat match goal with
 | H:BranchPure.branch_rval _ _ _ (Eval _ _)=_ |- _=>cbn[BranchPure.branch_rval]in H
 | H:Some _=Some _|-_=>inversion H;subst;clear H end;
 repeat match goal with v:val|-?G=>lazymatch G with context[v]=>destruct v end end;
 cbn[full_binary_math_guard full_unary_math_guard];try exact I;
 first[change(0<=1<32);lia|change(0<=14<32);lia|lia]]].
Lemma lookup_math_successors_total ge Q f a k e m:
 full_math_guarded ge e m a->quiet_expr a=true->
 (exists rule t next,In(TR rule t next)(Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet(ExprState f a k e m)))->
 (forall rule t next,In(TR rule t next)(Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet(ExprState f a k e m))->M.total ge Q next)->
 M.total ge Q(ExprState f a k e m).
Proof.
 intros MATH QUIET[rule[t[next IN]]]ALL.
 assert(CB:callback_free_state(ExprState f a k e m))by(apply quiet_no_builtin;exact QUIET).
 assert(SIL:silent_state ge(ExprState f a k e m))by(apply quiet_expression_silent;exact QUIET).
 apply M.source_total_next.
 - change(no_builtin a=true);apply quiet_no_builtin;exact QUIET.
 - exact MATH.
 - exists t,next;apply(proj1(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL));exists rule;exact IN.
 - intros u st STEP;destruct(proj2(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL)STEP)as[r R];eapply ALL;exact R.
Qed.
Lemma lookup_math_singleton ge Q s next rule:
 administrative_safe s->M.full_math_state ge s->callback_free_state s->silent_state ge s->
 Cexec.do_step ge Control.none_callback Control.none_callback Control.quiet s=[TR rule E0 next]->
 M.total ge Q next->M.total ge Q s.
Proof.
 intros ADMIN MATH CB SIL DS END;apply M.source_total_next;[exact ADMIN|exact MATH| |].
 - exists E0,next;apply(proj1(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL));exists rule;rewrite DS;cbn;auto.
 - intros t n STEP;destruct(proj2(pure_do_step_exact ge Control.none_callback Control.none_callback Control.quiet _ _ _ CB SIL)STEP)as[r IN].
   rewrite DS in IN;cbn in IN;destruct IN as[EQ|NO];[inversion EQ;subst;exact END|contradiction].
Qed.
Lemma lookup_math_return_to_caller ge Q v f e C ty k m:
 M.total ge Q(ExprState f(C(Eval v ty))k e m)->M.total ge Q(Returnstate v(Kcall f e C ty k)m).
Proof.
 intros END;eapply lookup_math_singleton with(rule:="step_returnstate");try exact I;eauto using return_silent;reflexivity.
Qed.
Lemma lookup_math_post_cos ge Q f k e m:
 M.total ge Q(ExprState f(Eval(Vint Int.one)tint)k e m)->
 M.total ge Q(ExprState f(endpoint_cos_context(Eval(Vint(Int.repr 16383))tint))k e m).
Proof.
 intros END;unfold endpoint_cos_context.
 assert(EQ1:sem_binary_operation ge Oeq(Vint(Int.repr 16383))tint(Vint(Int.repr 16383))tint m=Some(Vint Int.one))by reflexivity.
 assert(CAST1:sem_cast(Vint Int.one)tint type_bool m=Some(Vint Int.one))by reflexivity.
 let rec dag:=first[exact END|eapply lookup_math_successors_total;
 [lookup_math_auto|reflexivity|
 repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.is_val Cexec.is_loc Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state];
 cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app];rewrite ?EQ1,?CAST1));
 repeat eexists;cbn;left;reflexivity|
 intros rule trace next IN;
 repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.is_val Cexec.is_loc Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state]in IN;
 cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app]in IN;rewrite ?EQ1,?CAST1 in IN));
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]]in dag.
Qed.
Lemma lookup_sin_math_prefix (ge:Csem.genv) Q f e m k bsin:
 e!H._pprz_itrig_sin=None->Genv.find_symbol ge H._pprz_itrig_sin=Some bsin->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin)->
 M.total ge Q(Callstate(Internal P.f_pprz_itrig_sin)[Vint Int.zero]
   (Kcall f e endpoint_sin_context tint k)m)->
 M.total ge Q(ExprState f(original_assertion_expr 7)k e m).
Proof.
 intros ENV SYM FUN END;rewrite original_assertion_7_shape.
 assert(ADDR:Cexec.do_deref_loc ge Control.quiet lookup_funty m bsin Ptrofs.zero Full=Some(Control.quiet,E0,Vptr bsin Ptrofs.zero))by reflexivity.
 assert(TY:type_of_fundef(Internal P.f_pprz_itrig_sin)=lookup_funty)by reflexivity.
 assert(CAST:sem_cast(Vint Int.zero)tint tint m=Some(Vint Int.zero))by reflexivity.
 unfold endpoint_sin_test,endpoint_sin_context,endpoint_cos_test,endpoint_call,lookup_funty in *.
 let rec dag :=first[exact END|
  eapply lookup_math_successors_total;
  [lookup_math_auto|reflexivity|
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof];
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app];rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?dec_eq_true));repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
   intros rule trace next IN;
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof]in IN;
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app]in IN;rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?dec_eq_true in IN));
    cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
    match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Lemma lookup_cos_math_prefix (ge:Csem.genv) Q f e m k bcos:
 e!H._pprz_itrig_cos=None->Genv.find_symbol ge H._pprz_itrig_cos=Some bcos->
 Genv.find_funct ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos)->
 M.total ge Q(Callstate(Internal P.f_pprz_itrig_cos)[Vint Int.zero]
   (Kcall f e endpoint_cos_context tint k)m)->
 M.total ge Q(ExprState f(endpoint_sin_context(Eval(Vint Int.zero)tint))k e m).
Proof.
 intros ENV SYM FUN END.
 assert(ADDR:Cexec.do_deref_loc ge Control.quiet lookup_funty m bcos Ptrofs.zero Full=Some(Control.quiet,E0,Vptr bcos Ptrofs.zero))by reflexivity.
 assert(TY:type_of_fundef(Internal P.f_pprz_itrig_cos)=lookup_funty)by reflexivity.
 assert(CAST:sem_cast(Vint Int.zero)tint tint m=Some(Vint Int.zero))by reflexivity.
 assert(BOOL:bool_val(Vint Int.one)tint m=Some true)by reflexivity.
 assert(EQ0:sem_binary_operation ge Oeq(Vint Int.zero)tint(Vint Int.zero)tint m=Some(Vint Int.one))by reflexivity.
 unfold endpoint_sin_context,endpoint_cos_context,endpoint_cos_test,endpoint_call,lookup_funty in *.
 let rec dag :=first[exact END|
  eapply lookup_math_successors_total;
  [lookup_math_auto|reflexivity|
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof];
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app];rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?EQ0,?BOOL,?dec_eq_true));repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
   intros rule trace next IN;
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof]in IN;
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app]in IN;rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?EQ0,?BOOL,?dec_eq_true in IN));
    cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
    match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Theorem original_lookup_math_total_cont (ge:Csem.genv) Q f e m k table bsin bcos lookup:
 e!H._pprz_itrig_sin=None->e!H._pprz_itrig_cos=None->
 Genv.find_symbol ge P._pprz_trig_int=Some table->
 Genv.find_symbol ge P._pprz_itrig_sin=Some bsin->Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin)->
 Genv.find_symbol ge P._pprz_itrig_cos=Some bcos->Genv.find_funct ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos)->
 (forall n,0<=n<6434->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n)))->lookup 0=Int.zero->lookup 6433=Int.repr 16383->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf->M.total ge Q(ExprState f(Eval(Vint Int.one)tint)k e mf))->
 M.total ge Q(ExprState f(original_assertion_expr 7)k e m).
Proof.
 intros ES EC TS SS SF CS CF TABLE L0 LE END.
 eapply lookup_sin_math_prefix with(bsin:=bsin);[exact ES|exact SS|exact SF|].
 eapply M.sin_entry_total_cont with(table:=table)(lookup:=lookup).
 - change(0<=0<=6433);lia.
 - exact TS.
 - exact TABLE.
 - intros m1 FRAME1.
   change(M.total ge Q(Returnstate(Vint(lookup 0))(Kcall f e endpoint_sin_context tint k)m1)).
   rewrite L0;apply lookup_math_return_to_caller.
   eapply lookup_cos_math_prefix with(bcos:=bcos);[exact EC|exact CS|exact CF|].
   eapply MC.cos_zero_total_cont with(table:=table)(bsin:=bsin)(lookup:=lookup).
   + exact TS.
   + exact SS.
   + exact SF.
   + intros n B;eapply Mem.load_unchanged_on;[exact FRAME1| |apply TABLE;exact B].
     intros i RANGE;unfold old_blocks;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;
     [eapply Mem.load_valid_access;apply(TABLE n B)|constructor].
   + intros mf FRAME2;rewrite LE;apply lookup_math_return_to_caller.
     apply lookup_math_post_cos;apply END.
     eapply Mem.unchanged_on_trans;[exact FRAME1|].
     eapply Mem.unchanged_on_implies;[exact FRAME2|].
     intros b ofs OLD VALID;exact VALID.
Qed.

Print Assumptions original_lookup_math_total_cont.

Definition LookupFragment(m:mem):Csem.state:=
 ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m.
Record LookupMathInputs(m:mem)(table bsin bcos:block)(lookup:Z->int):Prop:={
 lookup_math_table_symbol:Genv.find_symbol X.ge P._pprz_trig_int=Some table;
 lookup_math_sin_symbol:Genv.find_symbol X.ge P._pprz_itrig_sin=Some bsin;
 lookup_math_sin_function:Genv.find_funct X.ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin);
 lookup_math_cos_symbol:Genv.find_symbol X.ge P._pprz_itrig_cos=Some bcos;
 lookup_math_cos_function:Genv.find_funct X.ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos);
 lookup_math_table:forall n,0<=n<6434->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n));
 lookup_math_zero:lookup 0=Int.zero;
 lookup_math_endpoint:lookup 6433=Int.repr 16383
}.
Lemma lookup_math_total_forget ge Q s:M.total ge Q s->Total.total ge Q s.
Proof.
 intros T;induction T as[v m POST|s ADM MATH PROGRESS ALL IH].
 - constructor;exact POST.
 - apply Total.total_next;[exact PROGRESS|exact IH].
Qed.
Lemma lookup_fragment_math_total m table bsin bcos lookup:
 LookupMathInputs m table bsin bcos lookup->
 M.total X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)(LookupFragment m).
Proof.
 intros INPUT;destruct INPUT as[TS SS SF CS CF TABLE L0 LE].
 unfold LookupFragment;apply(original_lookup_math_total_cont X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)H.f_main empty_env m(Kreturn Kstop)table bsin bcos lookup).
 - reflexivity.
 - reflexivity.
 - exact TS.
 - exact SS.
 - exact SF.
 - exact CS.
 - exact CF.
 - exact TABLE.
 - exact L0.
 - exact LE.
 - intros mf FRAME.
   eapply lookup_math_singleton with(rule:="step_return_2").
   + reflexivity.
   + lookup_math_auto.
   + reflexivity.
   + apply literal_silent.
   + reflexivity.
   + constructor;split;[reflexivity|exact FRAME].
Qed.
Theorem lookup_fragment_administrative m table bsin bcos lookup prefix reached:
 LookupMathInputs m table bsin bcos lookup->star Csem.step X.ge(LookupFragment m)prefix reached->
 administrative_safe reached.
Proof.
 intros INPUT PATH;exact(proj1(M.source_total_every_prefix _ _ _ _ _(lookup_fragment_math_total _ _ _ _ _ INPUT)PATH)).
Qed.
Theorem lookup_fragment_every_expression_math m table bsin bcos lookup prefix f a k e mr:
 LookupMathInputs m table bsin bcos lookup->
 star Csem.step X.ge(LookupFragment m)prefix(ExprState f a k e mr)->full_math_guarded X.ge e mr a.
Proof.
 intros INPUT PATH;exact(proj2(M.source_total_every_prefix _ _ _ _ _(lookup_fragment_math_total _ _ _ _ _ INPUT)PATH)).
Qed.
Theorem lookup_fragment_no_error m table bsin bcos lookup:
 LookupMathInputs m table bsin bcos lookup->no_error X.ge(LookupFragment m).
Proof.
 intros INPUT;eapply Total.total_no_error;apply lookup_math_total_forget;exact(lookup_fragment_math_total _ _ _ _ _ INPUT).
Qed.
Theorem lookup_table_read_index base table bsin bcos lookup index prefix f k e m C:
 LookupMathInputs base table bsin bcos lookup->Mem.valid_block base table->OriginalTableExtent base table->
 star Csem.step X.ge(LookupFragment base)prefix
 (ExprState f(C(Evalof(Eloc table(Ptrofs.repr(2*Int.signed index))Full tshort)tshort))k e m)->
 Csem.context RV RV C->0<=Int.signed index<6434.
Proof.
 intros INPUT VALID EXTENT PATH CTX.
 destruct(reachable_read_load X.ge(LookupFragment base)f k e m C tshort table(Ptrofs.repr(2*Int.signed index))Mint16signed prefix(lookup_fragment_no_error _ _ _ _ _ INPUT)PATH CTX eq_refl eq_refl)as[v LOAD].
 pose proof(Mem.load_valid_access _ _ _ _ _ LOAD)as[READ ALIGN].
 assert(PERM:Mem.perm m table(Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index)))Cur Readable).
 { apply READ;change(Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index))<=Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index))<Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index))+2);lia. }
 assert(ADMIN:forall t reached,star Csem.step X.ge(LookupFragment base)t reached->administrative_safe reached).
 { intros t reached REACH;eapply lookup_fragment_administrative;[exact INPUT|exact REACH]. }
 pose proof(max_star X.ge base _ _ _ PATH(restricted_refl base)ADMIN)as MAXINV.
 change(memory_restricted base m)in MAXINV.
 assert(MAX:Mem.perm base table(Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index)))Max Nonempty).
 { eapply(proj2 MAXINV);[exact VALID|]. apply Mem.perm_cur_max;eapply Mem.perm_implies;[exact PERM|constructor]. }
 apply signed_index_repr64;exact(proj2(EXTENT _ MAX)).
Qed.
Print Assumptions lookup_fragment_administrative.
Print Assumptions lookup_fragment_every_expression_math.
Print Assumptions lookup_table_read_index.
