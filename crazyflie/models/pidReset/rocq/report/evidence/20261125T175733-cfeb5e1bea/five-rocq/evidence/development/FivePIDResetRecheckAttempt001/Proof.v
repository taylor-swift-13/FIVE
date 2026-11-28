From Stdlib Require Export String.
From FivePIDResetRecheck Require Import Spec.
From FivePIDResetSupport Require Import Recheck RecheckWitness.
Require FivePIDResetSafetyAttempt001.Proof.
Theorem source_safety:Spec.SourceSafety.
Proof. exact FivePIDResetSafetyAttempt001.Proof.no_error_proved. Qed.
Theorem memory_checks:Spec.MemoryChecks.
Proof. split;[exact driver_results|split;[exact copy_checks|split;[exact harness_bounds|exact harness_nonvacuity]]]. Qed.
Theorem assertions:Spec.Assertions.
Proof. split;[exact driver_results|split;[exact every_result|exact harness_nonvacuity]]. Qed.
Print Assumptions source_safety.
Print Assumptions memory_checks.
Print Assumptions assertions.

Theorem property_000:Spec.property_000.
Proof. exact memory_checks. Qed.

Theorem property_001:Spec.property_001.
Proof. exact memory_checks. Qed.

Theorem property_002:Spec.property_002.
Proof. exact memory_checks. Qed.

Theorem property_003:Spec.property_003.
Proof. exact memory_checks. Qed.

Theorem property_004:Spec.property_004.
Proof. exact memory_checks. Qed.

Theorem property_005:Spec.property_005.
Proof. exact memory_checks. Qed.

Theorem property_006:Spec.property_006.
Proof. exact memory_checks. Qed.

Theorem property_007:Spec.property_007.
Proof. exact memory_checks. Qed.

Theorem property_008:Spec.property_008.
Proof. exact memory_checks. Qed.

Theorem property_009:Spec.property_009.
Proof. exact memory_checks. Qed.

Theorem property_010:Spec.property_010.
Proof. exact memory_checks. Qed.

Theorem property_011:Spec.property_011.
Proof. exact memory_checks. Qed.

Theorem property_012:Spec.property_012.
Proof. exact memory_checks. Qed.

Theorem property_013:Spec.property_013.
Proof. exact memory_checks. Qed.

Theorem property_014:Spec.property_014.
Proof. exact memory_checks. Qed.

Theorem property_015:Spec.property_015.
Proof. exact memory_checks. Qed.

Theorem property_016:Spec.property_016.
Proof. exact memory_checks. Qed.

Theorem property_017:Spec.property_017.
Proof. exact memory_checks. Qed.

Theorem property_018:Spec.property_018.
Proof. exact memory_checks. Qed.

Theorem property_019:Spec.property_019.
Proof. exact memory_checks. Qed.

Theorem property_020:Spec.property_020.
Proof. exact memory_checks. Qed.

Theorem property_021:Spec.property_021.
Proof. exact memory_checks. Qed.

Theorem property_022:Spec.property_022.
Proof. exact memory_checks. Qed.

Theorem property_023:Spec.property_023.
Proof. exact memory_checks. Qed.

Theorem property_024:Spec.property_024.
Proof. exact memory_checks. Qed.

Theorem property_025:Spec.property_025.
Proof. exact memory_checks. Qed.

Theorem property_026:Spec.property_026.
Proof. exact memory_checks. Qed.

Theorem property_027:Spec.property_027.
Proof. exact memory_checks. Qed.

Theorem property_028:Spec.property_028.
Proof. exact memory_checks. Qed.

Theorem property_029:Spec.property_029.
Proof. exact memory_checks. Qed.

Theorem property_030:Spec.property_030.
Proof. exact memory_checks. Qed.

Theorem property_031:Spec.property_031.
Proof. exact memory_checks. Qed.

Theorem property_032:Spec.property_032.
Proof. exact memory_checks. Qed.

Theorem property_033:Spec.property_033.
Proof. exact memory_checks. Qed.

Theorem property_034:Spec.property_034.
Proof. exact memory_checks. Qed.

Theorem property_035:Spec.property_035.
Proof. exact assertions. Qed.

Theorem property_036:Spec.property_036.
Proof. exact memory_checks. Qed.

Theorem property_037:Spec.property_037.
Proof. exact memory_checks. Qed.

Theorem property_038:Spec.property_038.
Proof. exact memory_checks. Qed.

Theorem property_039:Spec.property_039.
Proof. exact memory_checks. Qed.

Theorem property_040:Spec.property_040.
Proof. exact memory_checks. Qed.

Theorem property_041:Spec.property_041.
Proof. exact assertions. Qed.

Theorem property_042:Spec.property_042.
Proof. exact memory_checks. Qed.

Theorem property_043:Spec.property_043.
Proof. exact memory_checks. Qed.

Theorem property_044:Spec.property_044.
Proof. exact memory_checks. Qed.

Theorem property_045:Spec.property_045.
Proof. exact memory_checks. Qed.

Theorem property_046:Spec.property_046.
Proof. exact memory_checks. Qed.

Theorem property_047:Spec.property_047.
Proof. exact assertions. Qed.

Theorem property_048:Spec.property_048.
Proof. exact source_safety. Qed.

Theorem property_049:Spec.property_049.
Proof. exact source_safety. Qed.

Theorem property_050:Spec.property_050.
Proof. exact source_safety. Qed.

Theorem property_051:Spec.property_051.
Proof. exact source_safety. Qed.

Theorem property_052:Spec.property_052.
Proof. exact source_safety. Qed.

Theorem property_053:Spec.property_053.
Proof. exact source_safety. Qed.

Theorem property_054:Spec.property_054.
Proof. exact source_safety. Qed.

Theorem property_055:Spec.property_055.
Proof. exact source_safety. Qed.

Theorem property_056:Spec.property_056.
Proof. exact source_safety. Qed.

Theorem property_057:Spec.property_057.
Proof. exact source_safety. Qed.

Theorem property_058:Spec.property_058.
Proof. exact source_safety. Qed.

Theorem property_059:Spec.property_059.
Proof. exact source_safety. Qed.

Theorem property_060:Spec.property_060.
Proof. exact source_safety. Qed.

Theorem property_061:Spec.property_061.
Proof. exact source_safety. Qed.

Theorem property_062:Spec.property_062.
Proof. exact source_safety. Qed.

Theorem property_063:Spec.property_063.
Proof. exact source_safety. Qed.

Theorem property_064:Spec.property_064.
Proof. exact source_safety. Qed.

Theorem property_065:Spec.property_065.
Proof. exact source_safety. Qed.

Theorem property_066:Spec.property_066.
Proof. exact source_safety. Qed.

Theorem property_067:Spec.property_067.
Proof. exact source_safety. Qed.

Theorem property_068:Spec.property_068.
Proof. exact source_safety. Qed.

Theorem property_069:Spec.property_069.
Proof. exact source_safety. Qed.

Theorem property_070:Spec.property_070.
Proof. exact source_safety. Qed.

Theorem property_071:Spec.property_071.
Proof. exact source_safety. Qed.
