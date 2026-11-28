From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Integers Floats Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PidTiltAttitude Require Import Source Execution.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control.
Import ListNotations.
Open Scope Z_scope.
Module S:=PidTiltAttitude.Source.

Lemma actual_sin_body: S.f_pprz_itrig_sin=PlainBody.fun_sin.
Proof. reflexivity. Qed.

Lemma pure_expression:forall ge e m a v,
 simple a=true ->source_simple a=true ->pure_rval ge e m a=Some v ->
 Cstrategy.eval_expression ge e m a E0 m v.
Proof.
 intros ge e m a v SA SS EV;apply simple_expression;[|exact SS].
 apply(proj1(pure_eval_big a ge e m SA));exact EV.
Qed.

Lemma small_fold_exec:forall ge b m a,
 0<=Int.signed a<=6433 ->Mem.load Mint32 m b 0=Some(Vint a) ->
 Cstrategy.exec_stmt ge(angle_env b)m fold_stmt E0 m Out_normal.
Proof.
 intros ge b m a B LOAD.
 assert(G:Int.cmp Cgt a(Int.repr 6433)=false).
 { destruct(Int.cmp Cgt a(Int.repr 6433))eqn:G;auto;apply cmp_gt_6433 in G;lia. }
 assert(N:Int.cmp Clt a(Int.repr(-6433))=false).
 { destruct(Int.cmp Clt a(Int.repr(-6433)))eqn:N;auto;apply cmp_lt_neg6433 in N;lia. }
 change(Cstrategy.exec_stmt ge(angle_env b)m(Sifthenelse fold_guard fold_yes fold_no)E0 m Out_normal).
 replace E0 with(E0**E0)by reflexivity.
 eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.zero)(b:=false).
 - apply pure_expression;try reflexivity;rewrite(fold_guard_value _ _ _ _ LOAD),G;reflexivity.
 - reflexivity.
 - change(Cstrategy.exec_stmt ge(angle_env b)m(Sifthenelse fold_negative_guard fold_negative_yes Sskip)E0 m Out_normal).
   replace E0 with(E0**E0)by reflexivity.
   eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.zero)(b:=false).
   + apply pure_expression;try reflexivity;rewrite(fold_negative_guard_value _ _ _ _ LOAD),N;reflexivity.
   + reflexivity.
   + constructor.
Qed.

Lemma small_return_exec:forall(ge:Csem.genv)local m table a lookup,
 0<=Int.signed a<=6433 ->Mem.load Mint32 m local 0=Some(Vint a) ->
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 Cstrategy.exec_stmt ge(angle_env local)m return_stmt E0 m
 (Out_return(Some(Vint(lookup(Int.signed a)),tshort))).
Proof.
 intros ge local m table a lookup B LOAD SYMBOL TABLE.
 assert(P:Int.cmp Cge a Int.zero=true)by(apply cmp_nonneg;lia).
 change(Cstrategy.exec_stmt ge(angle_env local)m(Sifthenelse return_guard return_positive return_negative)E0 m(Out_return(Some(Vint(lookup(Int.signed a)),tshort)))).
 replace E0 with(E0**E0)by reflexivity.
 eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.one)(b:=true).
 - apply pure_expression;try reflexivity;rewrite(return_guard_value _ _ _ _ LOAD),P;reflexivity.
 - reflexivity.
 - change(Cstrategy.exec_stmt ge(angle_env local)m(Sreturn(Some lookup_expr))E0 m(Out_return(Some(Vint(lookup(Int.signed a)),tshort)))).
   apply Cstrategy.exec_Sreturn_some.
   apply pure_expression;try reflexivity.
   apply lookup_value with(table:=table)(a:=a);auto;[lia|apply TABLE;lia].
Qed.

Lemma small_sin_body_exec:forall(ge:Csem.genv)local m table a lookup,
 0<=Int.signed a<=6433 ->Mem.load Mint32 m local 0=Some(Vint a) ->
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 Cstrategy.exec_stmt ge(angle_env local)m PlainBody.body E0 m
 (Out_return(Some(Vint(lookup(Int.signed a)),tshort))).
Proof.
 intros ge local m table a lookup B LOAD SYMBOL TABLE.
 rewrite body_shape;apply sequence_normal with(ma:=m).
 - apply sequence_normal with(ma:=m).
   + eapply Cstrategy.exec_Swhile_false with(v:=Vint Int.zero).
     * apply pure_expression;try reflexivity;apply upper_guard_false with(a:=a);auto;lia.
     * reflexivity.
   + eapply Cstrategy.exec_Swhile_false with(v:=Vint Int.zero).
     * apply pure_expression;try reflexivity;apply lower_guard_false with(a:=a);auto;lia.
     * reflexivity.
 - apply sequence_normal with(ma:=m).
   + apply small_fold_exec with(a:=a);assumption.
   + apply small_return_exec with(table:=table)(a:=a)(lookup:=lookup);assumption.
Qed.

Lemma bind_angle_big:forall ge local m a m',Mem.store Mint32 m local 0(Vint a)=Some m' ->
 Csem.bind_parameters ge(angle_env local)m[(S._angle,tint)][Vint a]m'.
Proof.
 intros ge local m a m' STORE.
 eapply bind_parameters_cons with(v1':=Vint a)(b:=local)(m1:=m').
 - unfold angle_env;apply PTree.gss.
 - apply assign_scalar with(chunk:=Mint32);try reflexivity.
   change(Mem.store Mint32 m local(Ptrofs.unsigned Ptrofs.zero)(Vint a)=Some m');exact STORE.
 - constructor.
Qed.

Theorem sin_small_exec:forall(ge:Csem.genv)m table a lookup,
 0<=Int.signed a<=6433 ->Genv.find_symbol ge S._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 exists mf,Cstrategy.eval_funcall ge m(Internal S.f_pprz_itrig_sin)[Vint a]E0 mf(Vint(lookup(Int.signed a))) /\
 Mem.unchanged_on(old_blocks m)m mf.
Proof.
 intros ge m table a lookup B SYMBOL TABLE.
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
 exists mf;split.
 - rewrite actual_sin_body.
   eapply Cstrategy.eval_funcall_internal with(e:=angle_env local)(m1:=m1)(m2:=m2)(m3:=m2)
    (out:=Out_return(Some(Vint(lookup(Int.signed a)),tshort))).
   + cbn[PlainBody.fun_sin fn_params fn_vars var_names];repeat constructor;cbn;auto.
   + change(Csem.alloc_variables ge empty_env m[(S._angle,tint)](angle_env local)m1).
     eapply alloc_variables_cons;[exact ALLOC|constructor].
   + apply bind_angle_big;exact STORE.
   + apply small_sin_body_exec with(table:=table)(a:=a)(lookup:=lookup);auto.
     * exact(Mem.load_store_same _ _ _ _ _ _ STORE).
     * intros n NB;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto.
       rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID.
       apply TABLE;exact NB.
   + split;[discriminate|reflexivity].
   + rewrite angle_env_blocks;cbn[Mem.free_list];rewrite FREE;reflexivity.
 - eapply Mem.unchanged_on_trans with(m2:=m1);[eapply Mem.alloc_unchanged_on;exact ALLOC|].
   eapply Mem.unchanged_on_trans with(m2:=m2).
   + eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
   + eapply Mem.free_unchanged_on;[exact FREE|intros;exact FRESH].
Qed.

Lemma nested_original_call:forall ge m fd args mf result k,
 Cstrategy.eval_funcall ge m fd args E0 mf result ->is_call_cont k ->
 star Csem.step ge(Callstate fd args k m)E0(Returnstate result k mf).
Proof. intros;apply strategy_star_csem;eapply Cstrategy.eval_funcall_to_steps;eauto. Qed.
Print Assumptions sin_small_exec.
Print Assumptions nested_original_call.

Definition cos_call:expr:=match fn_body S.f_pprz_itrig_cos with Sreturn(Some a)=>a|_=>Eval Vundef tint end.
Definition cos_rf:expr:=Evalof(Evar S._pprz_itrig_sin(Tfunction[tint]tint cc_default))(Tfunction[tint]tint cc_default).
Definition cos_arg:expr:=Ebinop Oadd read_angle halfpi_expr tint.
Lemma cos_call_shape:fn_body S.f_pprz_itrig_cos=Sreturn(Some(Ecall cos_rf(Econs cos_arg Enil)tint)).
Proof. reflexivity. Qed.
Lemma cos_rf_value:forall(ge:Csem.genv)local m bsin,
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 pure_rval ge(angle_env local)m cos_rf=Some(Vptr bsin Ptrofs.zero).
Proof.
 intros ge local m bsin SYM;cbn[pure_rval pure_lval cos_rf cos_call].
 rewrite dec_eq_true;unfold angle_env;rewrite PTree.gso by(vm_compute;discriminate).
 rewrite PTree.gempty,SYM;reflexivity.
Qed.
Lemma cos_arg_zero:forall ge local m,
 Mem.load Mint32 m local 0=Some(Vint Int.zero) ->
 pure_rval ge(angle_env local)m cos_arg=Some(Vint(Int.repr 6433)).
Proof.
 intros ge local m LOAD.
 change(match pure_rval ge(angle_env local)m read_angle,pure_rval ge(angle_env local)m halfpi_expr with
 |Some v,Some w=>sem_binary_operation ge Oadd v tint w tint m|_,_=>None end=Some(Vint(Int.repr 6433))).
 rewrite(angle_read _ _ _ _ LOAD),halfpi_expr_value;reflexivity.
Qed.

Theorem cos_zero_exec:forall(ge:Csem.genv)m table bsin lookup,
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 exists mf,Cstrategy.eval_funcall ge m(Internal S.f_pprz_itrig_cos)[Vint Int.zero]E0 mf(Vint(lookup 6433)) /\
 Mem.unchanged_on(old_blocks m)m mf.
Proof.
 intros ge m table bsin lookup TABLESYM SINSYM SINDEF TABLE.
 destruct(Mem.alloc m 0 4)as[m1 local]eqn:ALLOC.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;exact ALLOC).
 assert(TVALID:Mem.valid_block m table)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;apply(TABLE 0);lia|constructor]).
 assert(NE:table<>local)by(congruence).
 assert(VAF:Mem.valid_access m1 Mint32 local 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn;lia|exists 0;reflexivity]. }
 assert(VAW:Mem.valid_access m1 Mint32 local 0 Writable)by(eapply Mem.valid_access_freeable_any;exact VAF).
 destruct(Mem.valid_access_store _ _ _ _(Vint Int.zero)VAW)as[m2 STORE].
 assert(LOAD:Mem.load Mint32 m2 local 0=Some(Vint Int.zero))by exact(Mem.load_store_same _ _ _ _ _ _ STORE).
 assert(LOCAL:Mem.valid_block m2 local)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LOAD|constructor]).
 assert(PERM:Mem.range_perm m2 local 0 4 Cur Freeable).
 { intros ofs RANGE;eapply Mem.perm_store_1;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. }
 assert(TABLE2:forall n,0<=n<6434 ->Mem.load Mint16signed m2 table(2*n)=Some(Vint(lookup n))).
 { intros n NB;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID;apply TABLE;exact NB. }
 destruct(sin_small_exec ge m2 table(Int.repr 6433)lookup ltac:(change(0<=6433<=6433);lia)TABLESYM TABLE2)
 as(ms&SINCALL&SINFRAME).
 assert(PERMS:Mem.range_perm ms local 0 4 Cur Freeable).
 { intros ofs RANGE;eapply Mem.perm_unchanged_on;[exact SINFRAME|exact LOCAL|apply PERM;exact RANGE]. }
 destruct(Mem.range_perm_free _ _ _ _ PERMS)as[mf FREE].
 exists mf;split.
 - eapply Cstrategy.eval_funcall_internal with(e:=angle_env local)(m1:=m1)(m2:=m2)(m3:=ms)
    (out:=Out_return(Some(Vint(lookup 6433),tint))).
   + cbn[fn_params fn_vars var_names];repeat constructor;cbn;auto.
   + change(Csem.alloc_variables ge empty_env m[(S._angle,tint)](angle_env local)m1).
     eapply alloc_variables_cons;[exact ALLOC|constructor].
   + apply bind_angle_big;exact STORE.
   + change(Cstrategy.exec_stmt ge(angle_env local)m2(Sreturn(Some(Ecall cos_rf(Econs cos_arg Enil)tint)))E0 ms(Out_return(Some(Vint(lookup 6433),tint)))).
     apply Cstrategy.exec_Sreturn_some.
     eapply Cstrategy.eval_expression_intro with(a':=Eval(Vint(lookup 6433))tint);[|constructor].
     eapply simple_call_expr with(vf:=Vptr bsin Ptrofs.zero)(vargs:=[Vint(Int.repr 6433)])
       (targs:=[tint])(tres:=tint)(cc:=cc_default)(fd:=Internal S.f_pprz_itrig_sin).
     * apply(proj1(pure_eval_big cos_rf ge(angle_env local)m2 ltac:(reflexivity)));apply cos_rf_value;exact SINSYM.
     * reflexivity.
     * eapply Cstrategy.esrl_cons with(v':=Vint(Int.repr 6433));[|reflexivity|constructor].
       apply(proj1(pure_eval_big cos_arg ge(angle_env local)m2 ltac:(reflexivity)));apply cos_arg_zero;exact LOAD.
     * reflexivity.
     * reflexivity.
     * exact SINDEF.
     * reflexivity.
     * exact SINCALL.
   + split;[discriminate|reflexivity].
   + rewrite angle_env_blocks;cbn[Mem.free_list];rewrite FREE;reflexivity.
 - eapply Mem.unchanged_on_trans with(m2:=m1);[eapply Mem.alloc_unchanged_on;exact ALLOC|].
   eapply Mem.unchanged_on_trans with(m2:=m2).
   + eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
   + eapply Mem.unchanged_on_trans with(m2:=ms).
     * eapply Mem.unchanged_on_implies;[exact SINFRAME|].
       intros b ofs OLD VALID;exact VALID.
     * eapply Mem.free_unchanged_on;[exact FREE|intros;exact FRESH].
Qed.
Print Assumptions cos_zero_exec.

Theorem lookup_return_total_cont : forall (ge:Csem.genv)Q f k local m table a lookup mf,
 fn_return f=tint -> -6433<=Int.signed a<=6433 -> Mem.load Mint32 m local 0=Some(Vint a) ->
 Genv.find_symbol ge PprzTrigPlain.Source._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 Mem.free_list m(blocks_of_env ge(angle_env local))=Some mf ->
 total ge Q(Returnstate(Vint(table_result lookup a))(call_cont k)mf) ->
 total ge Q(State f return_stmt k(angle_env local)m).
Proof.
 intros ge Q f k local m table a lookup mf RET B LOAD SYM TABLE FREE OBS.
 change(total ge Q(State f(Sifthenelse return_guard return_positive return_negative)k(angle_env local)m)).
 eapply if_pure_total with(v:=Val.of_bool(Int.cmp Cge a Int.zero))(choice:=Int.cmp Cge a Int.zero).
 - reflexivity.
 - apply return_guard_value;exact LOAD.
 - apply bool_of_bool.
 - destruct(Int.cmp Cge a Int.zero)eqn:POS;simpl.
   + assert(P:0<=Int.signed a)by(apply cmp_nonneg;exact POS).
     eapply return_pure_total with(v:=Vint(lookup(Int.signed a)))(res:=Vint(lookup(Int.signed a)))(mf:=mf).
     * reflexivity.
     * apply lookup_value with(table:=table)(a:=a);auto;[lia|apply TABLE;lia].
     * rewrite RET;reflexivity.
     * exact FREE.
     * unfold table_result in OBS;rewrite POS in OBS;exact OBS.
   + assert(N:Int.signed a<0).
     { destruct(Z_le_gt_dec 0(Int.signed a))as[NN|NN];[|lia].
       assert(C:Int.cmp Cge a Int.zero=true)by(apply cmp_nonneg;lia);congruence. }
     eapply return_pure_total with(v:=Vint(Int.neg(lookup(-Int.signed a))))(res:=Vint(Int.neg(lookup(-Int.signed a))))(mf:=mf).
     * reflexivity.
     * apply lookup_negative_value with(table:=table)(a:=a);auto;[lia|apply TABLE;lia].
     * rewrite RET;reflexivity.
     * exact FREE.
     * unfold table_result in OBS;rewrite POS in OBS;exact OBS.
Qed.

Theorem plain_body_total_cont : forall (ge:Csem.genv)Q k local m table a lookup,
 -12867<=Int.signed a<=12867 -> Mem.load Mint32 m local 0=Some(Vint a) ->
 Mem.valid_access m Mint32 local 0 Writable -> Mem.range_perm m local 0 4 Cur Freeable ->
 table<>local -> Genv.find_symbol ge PprzTrigPlain.Source._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 (forall mf,fold_finish ge local a m mf -> total ge Q(Returnstate(Vint(table_result lookup(folded a)))(call_cont k)mf)) ->
 total ge Q(State fun_sin body k(angle_env local)m).
Proof.
 intros ge Q k local m table a lookup RANGE LOAD VA PERM NE SYM TABLE OBS.
 rewrite body_shape. apply normalized_front_total with(a:=a);auto.
 intros middle FM.
 destruct(fold_memory_local _ _ _ _ LOAD PERM FM)as[MLOAD MPERM].
 destruct(Mem.range_perm_free _ _ _ _ MPERM)as[mf FREE].
 assert(FL:Mem.free_list middle(blocks_of_env ge(angle_env local))=Some mf).
 { rewrite angle_env_blocks;cbn[Mem.free_list];rewrite FREE;reflexivity. }
 apply lookup_return_total_cont with(table:=table)(a:=folded a)(lookup:=lookup)(mf:=mf);auto;try reflexivity.
 - apply folded_bounds;exact RANGE.
 - intros n NB;rewrite(fold_memory_other _ _ _ _ _ _ _ NE FM);apply TABLE;exact NB.
 - apply OBS;exists middle;auto.
Qed.


Theorem sin_entry_total_cont:forall(ge:Csem.genv)Q k m table a lookup,
 -12867<=Int.signed a<=12867 ->Genv.find_symbol ge S._pprz_trig_int=Some table ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf ->
 total ge Q(Returnstate(Vint(table_result lookup(folded a)))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_sin)[Vint a]k m).
Proof.
 intros ge Q k m table a lookup RANGE SYM TABLE END.
 rewrite actual_sin_body.
 destruct(Mem.alloc m 0 4)as[m1 local]eqn:ALLOC.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;eauto).
 assert(TVALID:Mem.valid_block m table).
 { eapply Mem.valid_access_valid_block.
   eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;apply(TABLE 0);lia|constructor]. }
 assert(NE:table<>local)by(congruence).
 assert(VAF:Mem.valid_access m1 Mint32 local 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn;lia|]. exists 0;reflexivity. }
 assert(VAW:Mem.valid_access m1 Mint32 local 0 Writable)by(eapply Mem.valid_access_freeable_any;eauto).
 destruct(Mem.valid_access_store _ _ _ _ (Vint a) VAW)as[m2 STORE].
 eapply internal_function_total with(e:=angle_env local)(m1:=m1)(m2:=m2).
 - cbn[fun_sin fn_params fn_vars var_names];repeat constructor;cbn;auto.
 - change(Cexec.do_alloc_variables ge empty_env m[(PprzTrigPlain.Source._angle,tint)]=(angle_env local,m1)).
   cbn[Cexec.do_alloc_variables];change(match Mem.alloc m 0 4 with
      |(mm,bb)=>(PTree.set PprzTrigPlain.Source._angle(bb,tint)empty_env,mm)end=(angle_env local,m1)).
   rewrite ALLOC;reflexivity.
 - apply bind_angle;exact STORE.
 - apply plain_body_total_cont with(table:=table)(a:=a)(lookup:=lookup);auto.
   + exact(Mem.load_store_same _ _ _ _ _ _ STORE).
   + eapply Mem.store_valid_access_1;[exact STORE|exact VAW].
   + intros ofs B;eapply Mem.perm_store_1;[exact STORE|].
     exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur B).
   + intros n B. rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto.
     rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID.
     apply TABLE;exact B.
   + intros mf FIN;apply END.
     eapply Mem.unchanged_on_trans with(m2:=m1).
     * eapply Mem.alloc_unchanged_on;exact ALLOC.
     * eapply Mem.unchanged_on_trans with(m2:=m2).
       -- eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
       -- eapply fold_finish_frame;eauto.
Qed.


Print Assumptions sin_entry_total_cont.
