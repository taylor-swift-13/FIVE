From Stdlib Require Export String.
From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract Closure.
From FiveMatrixInplaceSupport Require Import Contract Call TrackedCall Copy Witness Harness.
From FiveMatrixInplace Require Import Spec.
Theorem nonvacuity_proved:Spec.Nonvacuity.
Proof. exact Witness.nonvacuity. Qed.
Theorem disjoint_call_proved:Spec.DisjointCall.
Proof. intros m bo bi po pi PRE;destruct(call_summary_current false m bo bi po pi PRE)as[mf[PATH[POST[SAFE ALL]]]];exists mf;split;[exact PATH|];split;assumption. Qed.
Theorem aliased_call_proved:Spec.AliasedCall.
Proof. intros m bo bi po pi PRE;destruct(call_summary_current true m bo bi po pi PRE)as[mf[PATH[POST[SAFE ALL]]]];exists mf;split;[exact PATH|];split;assumption. Qed.
Theorem no_error_proved:Spec.NoError.
Proof. intros alias m bo bi po pi PRE;destruct(call_summary_current alias m bo bi po pi PRE)as[mf[PATH[POST[SAFE ALL]]]];exact SAFE. Qed.
Theorem termination_proved:Spec.Termination.
Proof. exact FiveInv2Case.Closure.all_successor_termination. Qed.
Theorem runtime_math_proved:Spec.RuntimeMath.
Proof. exact FiveMatrixInplaceSupport.TrackedCall.runtime_math. Qed.
Theorem copy_observation_proved:Spec.CopyObservation.
Proof. exact FiveMatrixInplaceSupport.Copy.copy_checks. Qed.
Theorem counterexample_proved:Spec.Counterexample.
Proof. exact FiveMatrixInplaceSupport.Harness.harness_replay. Qed.
Lemma address_checks:Spec.AddressChecks.
Proof. intros alias m bo bi po pi[LINK[W RD]]i I.
 split;[discriminate|];split;[discriminate|];split;[eapply writable_access;eauto|].
 split;[eapply Mem.load_valid_access;apply(proj2(proj2 RD));exact I|].
 split;apply index_pointer with(n:=4);[exact(proj1(proj2 W))|exact I|exact(proj1(proj2 RD))|exact I]. Qed.
Print Assumptions nonvacuity_proved.
Print Assumptions disjoint_call_proved.
Print Assumptions aliased_call_proved.
Print Assumptions no_error_proved.
Print Assumptions termination_proved.
Print Assumptions runtime_math_proved.
Print Assumptions copy_observation_proved.
Print Assumptions counterexample_proved.
Theorem property_000:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.1"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_001:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.2"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_002:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.3"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_003:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.4"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_004:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.5"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_005:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.6"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_006:Spec.property_goal "float_mat_inv_2d.pointer_dereference.1"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_007:Spec.property_goal "float_mat_inv_2d.pointer_dereference.2"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_008:Spec.property_goal "float_mat_inv_2d.pointer_dereference.3"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_009:Spec.property_goal "float_mat_inv_2d.pointer_dereference.4"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_010:Spec.property_goal "float_mat_inv_2d.pointer_dereference.5"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_011:Spec.property_goal "float_mat_inv_2d.pointer_dereference.6"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_012:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.7"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_013:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.8"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_014:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.9"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_015:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.10"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_016:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.11"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_017:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.12"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_018:Spec.property_goal "float_mat_inv_2d.pointer_dereference.7"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_019:Spec.property_goal "float_mat_inv_2d.pointer_dereference.8"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_020:Spec.property_goal "float_mat_inv_2d.pointer_dereference.9"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_021:Spec.property_goal "float_mat_inv_2d.pointer_dereference.10"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_022:Spec.property_goal "float_mat_inv_2d.pointer_dereference.11"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_023:Spec.property_goal "float_mat_inv_2d.pointer_dereference.12"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_024:Spec.property_goal "float_mat_inv_2d.NaN.1"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_025:Spec.property_goal "float_mat_inv_2d.overflow.1"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_026:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.13"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_027:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.14"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_028:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.15"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_029:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.16"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_030:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.17"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_031:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.18"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_032:Spec.property_goal "float_mat_inv_2d.pointer_dereference.13"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_033:Spec.property_goal "float_mat_inv_2d.pointer_dereference.14"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_034:Spec.property_goal "float_mat_inv_2d.pointer_dereference.15"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_035:Spec.property_goal "float_mat_inv_2d.pointer_dereference.16"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_036:Spec.property_goal "float_mat_inv_2d.pointer_dereference.17"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_037:Spec.property_goal "float_mat_inv_2d.pointer_dereference.18"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_038:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.19"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_039:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.20"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_040:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.21"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_041:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.22"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_042:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.23"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_043:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.24"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_044:Spec.property_goal "float_mat_inv_2d.pointer_dereference.19"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_045:Spec.property_goal "float_mat_inv_2d.pointer_dereference.20"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_046:Spec.property_goal "float_mat_inv_2d.pointer_dereference.21"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_047:Spec.property_goal "float_mat_inv_2d.pointer_dereference.22"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_048:Spec.property_goal "float_mat_inv_2d.pointer_dereference.23"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_049:Spec.property_goal "float_mat_inv_2d.pointer_dereference.24"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_050:Spec.property_goal "float_mat_inv_2d.NaN.2"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_051:Spec.property_goal "float_mat_inv_2d.overflow.2"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_052:Spec.property_goal "float_mat_inv_2d.NaN.3"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_053:Spec.property_goal "float_mat_inv_2d.overflow.3"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_054:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.25"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_055:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.26"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_056:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.27"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_057:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.28"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_058:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.29"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_059:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.30"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_060:Spec.property_goal "float_mat_inv_2d.pointer_dereference.25"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_061:Spec.property_goal "float_mat_inv_2d.pointer_dereference.26"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_062:Spec.property_goal "float_mat_inv_2d.pointer_dereference.27"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_063:Spec.property_goal "float_mat_inv_2d.pointer_dereference.28"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_064:Spec.property_goal "float_mat_inv_2d.pointer_dereference.29"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_065:Spec.property_goal "float_mat_inv_2d.pointer_dereference.30"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_066:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.31"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_067:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.32"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_068:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.33"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_069:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.34"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_070:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.35"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_071:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.36"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_072:Spec.property_goal "float_mat_inv_2d.pointer_dereference.31"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_073:Spec.property_goal "float_mat_inv_2d.pointer_dereference.32"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_074:Spec.property_goal "float_mat_inv_2d.pointer_dereference.33"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_075:Spec.property_goal "float_mat_inv_2d.pointer_dereference.34"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_076:Spec.property_goal "float_mat_inv_2d.pointer_dereference.35"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_077:Spec.property_goal "float_mat_inv_2d.pointer_dereference.36"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_078:Spec.property_goal "float_mat_inv_2d.float-division-by-zero.1"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_079:Spec.property_goal "float_mat_inv_2d.NaN.4"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_080:Spec.property_goal "float_mat_inv_2d.overflow.4"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_081:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.37"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_082:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.38"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_083:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.39"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_084:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.40"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_085:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.41"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_086:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.42"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_087:Spec.property_goal "float_mat_inv_2d.pointer_dereference.37"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_088:Spec.property_goal "float_mat_inv_2d.pointer_dereference.38"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_089:Spec.property_goal "float_mat_inv_2d.pointer_dereference.39"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_090:Spec.property_goal "float_mat_inv_2d.pointer_dereference.40"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_091:Spec.property_goal "float_mat_inv_2d.pointer_dereference.41"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_092:Spec.property_goal "float_mat_inv_2d.pointer_dereference.42"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_093:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.43"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_094:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.44"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_095:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.45"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_096:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.46"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_097:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.47"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_098:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.48"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_099:Spec.property_goal "float_mat_inv_2d.pointer_dereference.43"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_100:Spec.property_goal "float_mat_inv_2d.pointer_dereference.44"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_101:Spec.property_goal "float_mat_inv_2d.pointer_dereference.45"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_102:Spec.property_goal "float_mat_inv_2d.pointer_dereference.46"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_103:Spec.property_goal "float_mat_inv_2d.pointer_dereference.47"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_104:Spec.property_goal "float_mat_inv_2d.pointer_dereference.48"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_105:Spec.property_goal "float_mat_inv_2d.float-division-by-zero.2"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_106:Spec.property_goal "float_mat_inv_2d.NaN.5"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_107:Spec.property_goal "float_mat_inv_2d.overflow.5"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_108:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.49"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_109:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.50"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_110:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.51"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_111:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.52"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_112:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.53"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_113:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.54"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_114:Spec.property_goal "float_mat_inv_2d.pointer_dereference.49"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_115:Spec.property_goal "float_mat_inv_2d.pointer_dereference.50"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_116:Spec.property_goal "float_mat_inv_2d.pointer_dereference.51"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_117:Spec.property_goal "float_mat_inv_2d.pointer_dereference.52"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_118:Spec.property_goal "float_mat_inv_2d.pointer_dereference.53"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_119:Spec.property_goal "float_mat_inv_2d.pointer_dereference.54"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_120:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.55"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_121:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.56"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_122:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.57"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_123:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.58"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_124:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.59"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_125:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.60"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_126:Spec.property_goal "float_mat_inv_2d.pointer_dereference.55"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_127:Spec.property_goal "float_mat_inv_2d.pointer_dereference.56"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_128:Spec.property_goal "float_mat_inv_2d.pointer_dereference.57"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_129:Spec.property_goal "float_mat_inv_2d.pointer_dereference.58"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_130:Spec.property_goal "float_mat_inv_2d.pointer_dereference.59"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_131:Spec.property_goal "float_mat_inv_2d.pointer_dereference.60"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_132:Spec.property_goal "float_mat_inv_2d.float-division-by-zero.3"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_133:Spec.property_goal "float_mat_inv_2d.NaN.6"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_134:Spec.property_goal "float_mat_inv_2d.overflow.6"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_135:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.61"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_136:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.62"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_137:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.63"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_138:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.64"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_139:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.65"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_140:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.66"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_141:Spec.property_goal "float_mat_inv_2d.pointer_dereference.61"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_142:Spec.property_goal "float_mat_inv_2d.pointer_dereference.62"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_143:Spec.property_goal "float_mat_inv_2d.pointer_dereference.63"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_144:Spec.property_goal "float_mat_inv_2d.pointer_dereference.64"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_145:Spec.property_goal "float_mat_inv_2d.pointer_dereference.65"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_146:Spec.property_goal "float_mat_inv_2d.pointer_dereference.66"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_147:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.67"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_148:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.68"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_149:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.69"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_150:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.70"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_151:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.71"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_152:Spec.property_goal "float_mat_inv_2d.pointer_arithmetic.72"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_153:Spec.property_goal "float_mat_inv_2d.pointer_dereference.67"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_154:Spec.property_goal "float_mat_inv_2d.pointer_dereference.68"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_155:Spec.property_goal "float_mat_inv_2d.pointer_dereference.69"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_156:Spec.property_goal "float_mat_inv_2d.pointer_dereference.70"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_157:Spec.property_goal "float_mat_inv_2d.pointer_dereference.71"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_158:Spec.property_goal "float_mat_inv_2d.pointer_dereference.72"%string.
Proof. change(Spec.NoError/\Spec.AddressChecks);split;[exact no_error_proved|exact address_checks]. Qed.
Theorem property_159:Spec.property_goal "float_mat_inv_2d.float-division-by-zero.4"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_160:Spec.property_goal "float_mat_inv_2d.NaN.7"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_161:Spec.property_goal "float_mat_inv_2d.overflow.7"%string.
Proof. change(Spec.RuntimeMath);exact runtime_math_proved. Qed.
Theorem property_162:Spec.property_goal "memcpy.pointer_arithmetic.1"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_163:Spec.property_goal "memcpy.pointer.1"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_164:Spec.property_goal "memcpy.pointer_arithmetic.2"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_165:Spec.property_goal "memcpy.pointer_arithmetic.3"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_166:Spec.property_goal "memcpy.pointer_arithmetic.4"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_167:Spec.property_goal "memcpy.pointer_arithmetic.5"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_168:Spec.property_goal "memcpy.pointer.2"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_169:Spec.property_goal "memcpy.pointer_arithmetic.6"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_170:Spec.property_goal "main.precondition_instance.1"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_171:Spec.property_goal "main.precondition_instance.2"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_172:Spec.property_goal "main.precondition_instance.3"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_173:Spec.property_goal "memcpy.pointer_arithmetic.7"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_174:Spec.property_goal "memcpy.pointer.3"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_175:Spec.property_goal "memcpy.pointer_arithmetic.8"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_176:Spec.property_goal "memcpy.pointer_arithmetic.9"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_177:Spec.property_goal "memcpy.pointer_arithmetic.10"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_178:Spec.property_goal "memcpy.pointer_arithmetic.11"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_179:Spec.property_goal "memcpy.pointer.4"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_180:Spec.property_goal "memcpy.pointer_arithmetic.12"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_181:Spec.property_goal "main.precondition_instance.4"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_182:Spec.property_goal "main.precondition_instance.5"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_183:Spec.property_goal "main.precondition_instance.6"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_184:Spec.property_goal "memcpy.pointer_arithmetic.13"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_185:Spec.property_goal "memcpy.pointer.5"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_186:Spec.property_goal "memcpy.pointer_arithmetic.14"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_187:Spec.property_goal "memcpy.pointer_arithmetic.15"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_188:Spec.property_goal "memcpy.pointer_arithmetic.16"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_189:Spec.property_goal "memcpy.pointer_arithmetic.17"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_190:Spec.property_goal "memcpy.pointer.6"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_191:Spec.property_goal "memcpy.pointer_arithmetic.18"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_192:Spec.property_goal "main.precondition_instance.7"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_193:Spec.property_goal "main.precondition_instance.8"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_194:Spec.property_goal "main.precondition_instance.9"%string.
Proof. change(Spec.CopyObservation);exact copy_observation_proved. Qed.
Theorem property_195:Spec.property_goal "main.assertion.1"%string.
Proof. change(Spec.DisjointCall/\Spec.AliasedCall);split;[exact disjoint_call_proved|exact aliased_call_proved]. Qed.
Theorem property_196:Spec.property_goal "main.assertion.2"%string.
Proof. change(Spec.Counterexample);exact counterexample_proved. Qed.
Theorem property_197:Spec.property_goal "main.assertion.3"%string.
Proof. change(Spec.Counterexample);exact counterexample_proved. Qed.
Theorem property_198:Spec.property_goal "main.assertion.4"%string.
Proof. change(Spec.Counterexample);exact counterexample_proved. Qed.
Theorem property_199:Spec.property_goal "main.assertion.5"%string.
Proof. change(Spec.Counterexample);exact counterexample_proved. Qed.
Theorem property_200:Spec.property_goal "main.assertion.6"%string.
Proof. change(Spec.Counterexample);exact counterexample_proved. Qed.
