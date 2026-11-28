From Stdlib Require Import List String ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTotalTiltSupport Require Import AttitudeTrig.
From StabWarmSupport Require Import WarmCos.
From StabCbmcAttempt001 Require Import ObserverExpressions BoolTree.
Import ListNotations.
Open Scope Z_scope.
Definition lookup_funty:=Tfunction[tint]tint cc_default.
Definition endpoint_call(id:ident):expr:=Ecall(Evalof(Evar id lookup_funty)lookup_funty)(Econs(Eval(Vint Int.zero)tint)Enil)tint.
Definition endpoint_sin_test:=Ebinop Oeq(endpoint_call H._pprz_itrig_sin)(Eval(Vint Int.zero)tint)tint.
Definition endpoint_cos_test:=Ebinop Oeq(endpoint_call H._pprz_itrig_cos)(Eval(Vint(Int.repr 16383))tint)tint.
Definition endpoint_sin_context(a:expr):expr:=Eseqand(Ebinop Oeq a(Eval(Vint Int.zero)tint)tint)endpoint_cos_test tint.
Definition endpoint_cos_context(a:expr):expr:=Eparen(Ebinop Oeq a(Eval(Vint(Int.repr 16383))tint)tint)type_bool tint.
Lemma original_assertion_7_shape:original_assertion_expr 7=Eseqand endpoint_sin_test endpoint_cos_test tint.
Proof. reflexivity. Qed.

Lemma endpoint_sin_call_prefix (ge:Csem.genv) Q f e m k bsin:
 e!H._pprz_itrig_sin=None->Genv.find_symbol ge H._pprz_itrig_sin=Some bsin->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin)->
 total ge Q(Callstate(Internal P.f_pprz_itrig_sin)[Vint Int.zero]
   (Kcall f e endpoint_sin_context tint k)m)->
 total ge Q(ExprState f(original_assertion_expr 7)k e m).
Proof.
 intros ENV SYM FUN END;rewrite original_assertion_7_shape.
 assert(ADDR:Cexec.do_deref_loc ge Control.quiet lookup_funty m bsin Ptrofs.zero Full=Some(Control.quiet,E0,Vptr bsin Ptrofs.zero))by reflexivity.
 assert(TY:type_of_fundef(Internal P.f_pprz_itrig_sin)=lookup_funty)by reflexivity.
 assert(CAST:sem_cast(Vint Int.zero)tint tint m=Some(Vint Int.zero))by reflexivity.
 unfold endpoint_sin_test,endpoint_sin_context,endpoint_cos_test,endpoint_call,lookup_funty in *.
 let rec dag :=first[exact END|
  eapply quiet_successors_total;
  [reflexivity|
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof];
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app];rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?dec_eq_true));repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
   intros rule trace next IN;
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof]in IN;
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app]in IN;rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?dec_eq_true in IN));
    cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
    match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Lemma endpoint_cos_call_prefix (ge:Csem.genv) Q f e m k bcos:
 e!H._pprz_itrig_cos=None->Genv.find_symbol ge H._pprz_itrig_cos=Some bcos->
 Genv.find_funct ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos)->
 total ge Q(Callstate(Internal P.f_pprz_itrig_cos)[Vint Int.zero]
   (Kcall f e endpoint_cos_context tint k)m)->
 total ge Q(ExprState f(endpoint_sin_context(Eval(Vint Int.zero)tint))k e m).
Proof.
 intros ENV SYM FUN END.
 assert(ADDR:Cexec.do_deref_loc ge Control.quiet lookup_funty m bcos Ptrofs.zero Full=Some(Control.quiet,E0,Vptr bcos Ptrofs.zero))by reflexivity.
 assert(TY:type_of_fundef(Internal P.f_pprz_itrig_cos)=lookup_funty)by reflexivity.
 assert(CAST:sem_cast(Vint Int.zero)tint tint m=Some(Vint Int.zero))by reflexivity.
 assert(BOOL:bool_val(Vint Int.one)tint m=Some true)by reflexivity.
 assert(EQ0:sem_binary_operation ge Oeq(Vint Int.zero)tint(Vint Int.zero)tint m=Some(Vint Int.one))by reflexivity.
 unfold endpoint_sin_context,endpoint_cos_context,endpoint_cos_test,endpoint_call,lookup_funty in *.
 let rec dag :=first[exact END|
  eapply quiet_successors_total;
  [reflexivity|
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof];
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app];rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?EQ0,?BOOL,?dec_eq_true));repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
   intros rule trace next IN;
   repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state Cexec.sem_cast_arguments classify_fun typeof]in IN;
    cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app]in IN;rewrite ?ENV,?SYM,?FUN,?TY,?CAST,?ADDR,?EQ0,?BOOL,?dec_eq_true in IN));
    cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
    match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Theorem original_lookup_assertion_total (ge:Csem.genv) Q f e m k table bsin bcos lookup:
 e!H._pprz_itrig_sin=None->e!H._pprz_itrig_cos=None->
 Genv.find_symbol ge P._pprz_trig_int=Some table->
 Genv.find_symbol ge P._pprz_itrig_sin=Some bsin->Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin)->
 Genv.find_symbol ge P._pprz_itrig_cos=Some bcos->Genv.find_funct ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos)->
 (forall n,0<=n<6434->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n)))->lookup 0=Int.zero->lookup 6433=Int.repr 16383->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf->total ge Q(ExprState f(Eval(Vint Int.one)tint)k e mf))->
 total ge Q(ExprState f(original_assertion_expr 7)k e m).
Proof.
 intros ES EC TS SS SF CS CF TABLE L0 LE END.
 apply endpoint_sin_call_prefix with(bsin:=bsin);auto.
 apply sin_entry_total_cont with(table:=table)(lookup:=lookup);auto.
 - change(-12867<=0<=12867);lia.
 - intros m1 FRAME1.
   change(total ge Q(Returnstate(Vint(lookup 0))(Kcall f e endpoint_sin_context tint k)m1)).
   rewrite L0;apply return_to_caller_total.
   apply endpoint_cos_call_prefix with(bcos:=bcos);auto.
   apply cos_zero_total_cont with(table:=table)(bsin:=bsin)(lookup:=lookup);auto.
   + intros n B;eapply Mem.load_unchanged_on;[exact FRAME1| |apply TABLE;exact B].
     intros i RANGE;unfold old_blocks;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;
     [eapply Mem.load_valid_access;apply(TABLE n B)|constructor].
   + intros mf FRAME2;rewrite LE;apply return_to_caller_total.
     eapply true_tree_total.
     * unfold endpoint_cos_context;apply tree_paren;apply tree_pure;reflexivity.
     * apply END.
       eapply Mem.unchanged_on_trans;[exact FRAME1|].
     eapply Mem.unchanged_on_implies;[exact FRAME2|].
     intros b ofs OLD VALID;exact VALID.
Qed.
Print Assumptions original_lookup_assertion_total.
