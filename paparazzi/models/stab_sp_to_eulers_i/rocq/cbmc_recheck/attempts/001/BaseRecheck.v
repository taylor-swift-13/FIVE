From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Ctypes Csyntax Csyntaxdefs.
From StabWarmSupport Require Import WarmMemory.
From StabCbmcProblem Require Import Spec.
From StabCbmcAttempt001 Require Import OriginalSites StaticBindings ScopeContext ScalarGuardBindings AggregateGuardBindings SourceControlFoundation SourceGuardCoverage.
Import ListNotations.
Module S:=PidTiltAttitude.Source.
Module H:=StabHarness.Source.
Lemma original_cold_function_goal f:(~In f warm_functions)->ColdFunctionGoal f.
Proof. intros COLD args base PRE prefix a k e m PATH;eapply cold_function_expression_unreachable;[exact PRE|exact COLD|exact PATH]. Qed.
Lemma original_cold_branch_goal st:In st discarded_entry_branches->ColdBranchGoal st.
Proof. intros DEAD args base PRE current PC;eapply discarded_entry_episode_unreachable;[exact PRE|exact DEAD|exact PC]. Qed.

Theorem cbmc_main_overflow_1:StabCbmcProblem.Spec.property_main_overflow_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_001|].
 apply original_main_binary_goal;auto.
Qed.

Theorem cbmc_main_assertion_1:StabCbmcProblem.Spec.property_main_assertion_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_002|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_overflow_2:StabCbmcProblem.Spec.property_main_overflow_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_003|].
 apply original_main_binary_goal;auto.
Qed.

Theorem cbmc_main_overflow_3:StabCbmcProblem.Spec.property_main_overflow_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_004|].
 apply original_main_unary_goal.
Qed.

Theorem cbmc_main_assertion_2:StabCbmcProblem.Spec.property_main_assertion_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_005|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_assertion_3:StabCbmcProblem.Spec.property_main_assertion_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_006|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_assertion_4:StabCbmcProblem.Spec.property_main_assertion_4.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_007|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_assertion_5:StabCbmcProblem.Spec.property_main_assertion_5.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_008|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_assertion_6:StabCbmcProblem.Spec.property_main_assertion_6.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_009|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_assertion_7:StabCbmcProblem.Spec.property_main_assertion_7.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_010|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_main_assertion_8:StabCbmcProblem.Spec.property_main_assertion_8.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_011|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_memcpy_pointer_arithmetic_1:StabCbmcProblem.Spec.property_memcpy_pointer_arithmetic_1.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_memcpy_pointer_1:StabCbmcProblem.Spec.property_memcpy_pointer_1.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_memcpy_pointer_arithmetic_2:StabCbmcProblem.Spec.property_memcpy_pointer_arithmetic_2.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_memcpy_pointer_arithmetic_3:StabCbmcProblem.Spec.property_memcpy_pointer_arithmetic_3.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_memcpy_pointer_2:StabCbmcProblem.Spec.property_memcpy_pointer_2.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_memcpy_pointer_arithmetic_4:StabCbmcProblem.Spec.property_memcpy_pointer_arithmetic_4.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_main_precondition_instance_1:StabCbmcProblem.Spec.property_main_precondition_instance_1.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_main_precondition_instance_2:StabCbmcProblem.Spec.property_main_precondition_instance_2.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_main_precondition_instance_3:StabCbmcProblem.Spec.property_main_precondition_instance_3.
Proof.
 apply original_memcpy_goal;lia.
Qed.

Theorem cbmc_main_assertion_9:StabCbmcProblem.Spec.property_main_assertion_9.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_012|].
 apply original_assertion_goal;lia.
Qed.

Theorem cbmc_orientationGetEulers_f_pointer_dereference_1:StabCbmcProblem.Spec.property_orientationGetEulers_f_pointer_dereference_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_013|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_orientationGetEulers_f_pointer_dereference_2:StabCbmcProblem.Spec.property_orientationGetEulers_f_pointer_dereference_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_013|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_orientationGetEulers_f_pointer_dereference_3:StabCbmcProblem.Spec.property_orientationGetEulers_f_pointer_dereference_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_013|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_orientationGetEulers_f_pointer_dereference_4:StabCbmcProblem.Spec.property_orientationGetEulers_f_pointer_dereference_4.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_013|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_orientationGetEulers_f_pointer_dereference_5:StabCbmcProblem.Spec.property_orientationGetEulers_f_pointer_dereference_5.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_013|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_orientationGetEulers_f_pointer_dereference_6:StabCbmcProblem.Spec.property_orientationGetEulers_f_pointer_dereference_6.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_013|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_orientationGetEulers_i_pointer_dereference_1:StabCbmcProblem.Spec.property_orientationGetEulers_i_pointer_dereference_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_014|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_orientationGetEulers_i_pointer_dereference_2:StabCbmcProblem.Spec.property_orientationGetEulers_i_pointer_dereference_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_014|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_orientationGetEulers_i_pointer_dereference_3:StabCbmcProblem.Spec.property_orientationGetEulers_i_pointer_dereference_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_014|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_orientationGetEulers_i_pointer_dereference_4:StabCbmcProblem.Spec.property_orientationGetEulers_i_pointer_dereference_4.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_014|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_orientationGetEulers_i_pointer_dereference_5:StabCbmcProblem.Spec.property_orientationGetEulers_i_pointer_dereference_5.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_014|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_orientationGetEulers_i_pointer_dereference_6:StabCbmcProblem.Spec.property_orientationGetEulers_i_pointer_dereference_6.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_014|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_1:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_024|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_2:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_024|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_3:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_024|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_4:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_4.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_024|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_5:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_5.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_024|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_6:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_6.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_024|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_7:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_7.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_025|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_8:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_8.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_025|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_9:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_9.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_025|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_10:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_10.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_025|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_11:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_11.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_025|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_12:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_12.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_025|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_13:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_13.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_026|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_14:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_14.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_026|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_15:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_15.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_026|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_16:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_16.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_026|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_17:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_17.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_026|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_f_pointer_dereference_18:StabCbmcProblem.Spec.property_stab_sp_rotate_f_pointer_dereference_18.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_026|].
 apply original_cold_function_goal;vm_compute;intros IN;repeat destruct IN as[IN|IN];try contradiction;discriminate.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_1:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_027|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_2:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_027|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_3:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_027|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_4:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_4.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_027|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_5:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_5.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_027|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_6:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_6.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_027|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_7:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_7.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_029|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_8:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_8.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_029|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_9:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_9.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_029|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_10:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_10.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_029|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_11:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_11.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_029|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_12:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_12.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_029|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_13:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_13.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_031|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_14:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_14.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_031|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_15:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_15.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_031|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_16:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_16.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_031|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_17:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_17.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_031|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_rotate_i_pointer_dereference_18:StabCbmcProblem.Spec.property_stab_sp_rotate_i_pointer_dereference_18.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_031|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_1:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_1.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_038|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_2:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_2.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_038|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_3:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_3.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_038|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_4:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_4.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_038|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_5:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_5.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_038|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_6:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_6.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_038|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_7:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_7.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_039|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_8:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_8.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_039|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_9:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_9.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_039|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_10:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_10.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_039|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_11:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_11.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_039|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_12:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_12.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_039|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_13:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_13.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_040|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_14:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_14.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_040|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_15:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_15.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_040|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_16:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_16.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_040|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_17:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_17.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_040|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_18:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_18.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_040|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_19:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_19.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_041|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_20:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_20.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_041|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_21:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_21.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_041|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_22:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_22.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_041|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_23:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_23.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_041|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_24:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_24.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_041|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_25:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_25.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_042|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_26:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_26.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_042|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_27:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_27.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_042|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_28:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_28.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_042|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_29:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_29.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_042|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_30:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_30.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_042|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_31:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_31.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_043|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_32:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_32.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_043|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_33:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_33.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_043|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_34:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_34.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_043|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_35:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_35.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_043|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_36:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_36.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_043|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_37:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_37.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_044|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_38:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_38.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_044|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_39:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_39.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_044|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_40:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_40.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_044|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_41:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_41.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_044|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_42:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_42.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_044|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_43:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_43.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_045|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_44:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_44.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_045|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_45:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_45.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_045|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_46:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_46.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_045|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_47:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_47.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_045|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_48:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_48.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_045|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_49:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_49.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_046|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_50:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_50.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_046|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_51:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_51.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_046|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_52:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_52.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_046|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_53:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_53.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_046|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_54:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_54.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_046|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_55:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_55.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_047|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_56:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_56.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_047|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_57:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_57.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_047|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_58:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_58.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_047|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_59:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_59.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_047|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_60:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_60.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_047|].
 apply original_scalar_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_61:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_61.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_048|].
 apply original_aggregate_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_62:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_62.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_048|].
 apply original_aggregate_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_63:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_63.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_048|].
 apply original_aggregate_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_64:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_64.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_048|].
 apply original_aggregate_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_65:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_65.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_048|].
 apply original_aggregate_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_66:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_66.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_048|].
 apply original_aggregate_call_guards;lia.
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_67:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_67.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_049|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_68:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_68.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_049|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_69:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_69.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_049|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_70:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_70.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_049|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_71:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_71.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_049|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Theorem cbmc_stab_sp_to_eulers_i_pointer_dereference_72:StabCbmcProblem.Spec.property_stab_sp_to_eulers_i_pointer_dereference_72.
Proof.
 split;[exact StabCbmcAttempt001.StaticBindings.actual_ast_binding_049|].
 apply original_cold_branch_goal;unfold discarded_entry_branches;first[left;reflexivity|right;left;reflexivity|right;right;left;reflexivity].
Qed.

Print Assumptions cbmc_main_assertion_1.
Print Assumptions cbmc_memcpy_pointer_1.
Print Assumptions cbmc_stab_sp_to_eulers_i_pointer_dereference_72.
