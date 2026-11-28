From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From PidTotalTiltSupport Require Import AttitudeInitialMemory AttitudeRotate.
From StabWarmSupport Require Import WarmMemory.
From StabCbmcProblem Require Import Spec.
From StabCbmcAttempt001 Require Import OriginalSites StaticBindings ScopeContext HarnessPrefix SourceMathCoverage LookupMath SourceArrayGuards FullMathGuards.
Import ListNotations.
Open Scope Z_scope.
Local Opaque E.ge S.prog.
Lemma scope_lookup_math_inputs h:exists bsin bcos lookup,
 LookupMathInputs(scope_m1 h)(scope_tb h)bsin bcos lookup.
Proof.
 pose proof(scope_observation h LookupArgument)as O.
 destruct actual_sine_target as[bsin[SS SF]];destruct actual_cosine_target as[bcos[CS CF]].
 set(lookup:=fun n=>Int.repr(nth(Z.to_nat n)attitude_table_values 0)).
 assert(TABLE:forall n,0<=n<6434->Mem.load Mint16signed(scope_m1 h)(scope_tb h)(2*n)=Some(Vint(lookup n))).
 { intros n B;apply(observation_table _ _ _ _ _ _ _ _ _ _ _ _ _ _ O);exact B. }
 assert(L0:lookup 0=Int.zero).
 { pose proof(TABLE 0 ltac:(lia))as L;change(Mem.load Mint16signed(scope_m1 h)(scope_tb h)0=Some(Vint(lookup 0)))in L;pose proof(observation_sin0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)as ZERO;change(Mem.load Mint16signed(scope_m1 h)(scope_tb h)0=Some(Vint Int.zero))in ZERO;rewrite ZERO in L;congruence. }
 assert(LE:lookup 6433=Int.repr 16383).
 { pose proof(TABLE 6433 ltac:(lia))as L;change(Mem.load Mint16signed(scope_m1 h)(scope_tb h)12866=Some(Vint(lookup 6433)))in L;pose proof(observation_cos0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)as ENDLOAD;change(Mem.load Mint16signed(scope_m1 h)(scope_tb h)12866=Some(Vint(Int.repr 16383)))in ENDLOAD;rewrite ENDLOAD in L;congruence. }
 exists bsin,bcos,lookup;constructor;[exact(observation_table_symbol _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|exact SS|exact SF|exact CS|exact CF|exact TABLE|exact L0|exact LE].
Qed.
Lemma scope_table_valid h origin:Mem.valid_block(source_base h origin)(scope_tb h).
Proof.
 pose proof(scope_observation h origin)as O.
 eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact(observation_sin0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|constructor].
Qed.
Lemma scope_table_extent h origin:OriginalTableExtent(source_base h origin)(scope_tb h).
Proof. intros ofs PERM;exact(observation_table_max _ _ _ _ _ _ _ _ _ _ _ _ _ _(scope_observation h origin)ofs PERM). Qed.
Lemma scope_every_expression_math h origin prefix f a k e m:
 star Csem.step E.ge(source_initial h origin)prefix(ExprState f a k e m)->full_math_guarded E.ge e m a.
Proof.
 intros PATH;destruct origin;cbn[source_initial]in PATH.
 - eapply SourceMathCoverage.warm_entry_every_expression_math;[apply scope_first_pre|exact PATH].
 - eapply SourceMathCoverage.warm_entry_every_expression_math;[apply scope_second_pre|exact PATH].
 - destruct(scope_lookup_math_inputs h)as[bsin[bcos[lookup INPUT]]].
   eapply lookup_fragment_every_expression_math;[exact INPUT|exact PATH].
Qed.
Lemma scope_every_table_index h origin prefix index k e m C:
 star Csem.step E.ge(source_initial h origin)prefix
 (ExprState S.f_pprz_itrig_sin(C(Evalof(Eloc(scope_tb h)(Ptrofs.repr(2*Int.signed index))Full tshort)tshort))k e m)->
 Csem.context RV RV C->0<=Int.signed index<6434.
Proof.
 intros PATH CTX;destruct origin;cbn[source_initial]in PATH.
 - eapply warm_entry_table_read_index;[apply scope_first_pre|apply(scope_table_valid h FirstEntry)|apply(scope_table_extent h FirstEntry)|exact PATH|exact CTX].
 - eapply warm_entry_table_read_index;[apply scope_second_pre|apply(scope_table_valid h SecondEntry)|apply(scope_table_extent h SecondEntry)|exact PATH|exact CTX].
 - destruct(scope_lookup_math_inputs h)as[bsin[bcos[lookup INPUT]]].
   eapply lookup_table_read_index;[exact INPUT|apply(scope_table_valid h LookupArgument)|apply(scope_table_extent h LookupArgument)|exact PATH|exact CTX].
Qed.
Theorem original_source_binary_goal f op:SourceBinaryGoal f op.
Proof. intros h origin prefix a k e m v w PATH OCC;eapply full_current_binary_guard;[eapply scope_every_expression_math;exact PATH|exact OCC]. Qed.
Theorem original_source_unary_goal f op:SourceUnaryGoal f op.
Proof. intros h origin prefix a k e m v PATH OCC;eapply full_current_unary_guard;[eapply scope_every_expression_math;exact PATH|exact OCC]. Qed.
Theorem original_array_goal lower:ArrayGoal lower.
Proof.
 intros h origin prefix index k e m C PATH CTX;pose proof(scope_every_table_index h origin prefix index k e m C PATH CTX)as B;destruct lower;[change(0<=2*Int.signed index);lia|change(Int.signed index<6434);lia].
Qed.

Theorem cbmc_pprz_itrig_cos_overflow_1:StabCbmcProblem.Spec.property_pprz_itrig_cos_overflow_1.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_015|]. apply original_source_binary_goal. Qed.

Theorem cbmc_pprz_itrig_sin_overflow_1:StabCbmcProblem.Spec.property_pprz_itrig_sin_overflow_1.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_016|]. apply original_source_binary_goal. Qed.

Theorem cbmc_pprz_itrig_sin_overflow_2:StabCbmcProblem.Spec.property_pprz_itrig_sin_overflow_2.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_017|]. apply original_source_binary_goal. Qed.

Theorem cbmc_pprz_itrig_sin_overflow_3:StabCbmcProblem.Spec.property_pprz_itrig_sin_overflow_3.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_018|]. apply original_source_binary_goal. Qed.

Theorem cbmc_pprz_itrig_sin_overflow_4:StabCbmcProblem.Spec.property_pprz_itrig_sin_overflow_4.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_019|]. apply original_source_binary_goal. Qed.

Theorem cbmc_pprz_itrig_sin_array_bounds_1:StabCbmcProblem.Spec.property_pprz_itrig_sin_array_bounds_1.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_020|]. apply original_array_goal. Qed.

Theorem cbmc_pprz_itrig_sin_array_bounds_2:StabCbmcProblem.Spec.property_pprz_itrig_sin_array_bounds_2.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_020|]. apply original_array_goal. Qed.

Theorem cbmc_pprz_itrig_sin_overflow_5:StabCbmcProblem.Spec.property_pprz_itrig_sin_overflow_5.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_021|]. apply original_source_unary_goal. Qed.

Theorem cbmc_pprz_itrig_sin_array_bounds_3:StabCbmcProblem.Spec.property_pprz_itrig_sin_array_bounds_3.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_022|]. apply original_array_goal. Qed.

Theorem cbmc_pprz_itrig_sin_array_bounds_4:StabCbmcProblem.Spec.property_pprz_itrig_sin_array_bounds_4.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_022|]. apply original_array_goal. Qed.

Theorem cbmc_pprz_itrig_sin_overflow_6:StabCbmcProblem.Spec.property_pprz_itrig_sin_overflow_6.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_023|]. apply original_source_unary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_1:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_1.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_028|]. apply original_source_unary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_2:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_2.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_030|]. apply original_source_binary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_3:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_3.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_032|]. apply original_source_binary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_4:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_4.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_033|]. apply original_source_binary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_5:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_5.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_034|]. apply original_source_binary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_6:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_6.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_035|]. apply original_source_binary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_7:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_7.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_036|]. apply original_source_binary_goal. Qed.

Theorem cbmc_stab_sp_rotate_i_overflow_8:StabCbmcProblem.Spec.property_stab_sp_rotate_i_overflow_8.
Proof. split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_037|]. apply original_source_unary_goal. Qed.

Print Assumptions original_source_binary_goal.
Print Assumptions original_array_goal.
