From Stdlib Require Import String.
From FivePIDResetSafety Require Import Spec.
From FivePIDResetSupport Require Import RecheckContract.
Definition SourceSafety:Prop:=FivePIDResetSafety.Spec.NoError.
Definition MemoryChecks:Prop:=DriverResults/\CopyChecks/\HarnessBounds/\HarnessNonvacuity.
Definition Assertions:Prop:=DriverResults/\EveryResult/\HarnessNonvacuity.

(* Actual CBMC ID: main.pointer_arithmetic.1 *)
Definition property_000:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_arithmetic.2 *)
Definition property_001:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_dereference.1 *)
Definition property_002:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_dereference.2 *)
Definition property_003:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.1 *)
Definition property_004:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer.1 *)
Definition property_005:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.2 *)
Definition property_006:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.3 *)
Definition property_007:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.4 *)
Definition property_008:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.5 *)
Definition property_009:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer.2 *)
Definition property_010:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.6 *)
Definition property_011:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.1 *)
Definition property_012:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.2 *)
Definition property_013:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.3 *)
Definition property_014:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.7 *)
Definition property_015:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer.3 *)
Definition property_016:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.8 *)
Definition property_017:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.9 *)
Definition property_018:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer.4 *)
Definition property_019:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.10 *)
Definition property_020:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.4 *)
Definition property_021:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.5 *)
Definition property_022:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.6 *)
Definition property_023:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.11 *)
Definition property_024:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer.5 *)
Definition property_025:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.12 *)
Definition property_026:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.13 *)
Definition property_027:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.14 *)
Definition property_028:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.15 *)
Definition property_029:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer.6 *)
Definition property_030:Prop:=MemoryChecks.

(* Actual CBMC ID: memcpy.pointer_arithmetic.16 *)
Definition property_031:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.7 *)
Definition property_032:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.8 *)
Definition property_033:Prop:=MemoryChecks.

(* Actual CBMC ID: main.precondition_instance.9 *)
Definition property_034:Prop:=MemoryChecks.

(* Actual CBMC ID: main.assertion.1 *)
Definition property_035:Prop:=Assertions.

(* Actual CBMC ID: main.pointer_arithmetic.3 *)
Definition property_036:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_arithmetic.4 *)
Definition property_037:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_dereference.3 *)
Definition property_038:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_dereference.4 *)
Definition property_039:Prop:=MemoryChecks.

(* Actual CBMC ID: main.array_bounds.1 *)
Definition property_040:Prop:=MemoryChecks.

(* Actual CBMC ID: main.assertion.2 *)
Definition property_041:Prop:=Assertions.

(* Actual CBMC ID: main.pointer_arithmetic.5 *)
Definition property_042:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_arithmetic.6 *)
Definition property_043:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_dereference.5 *)
Definition property_044:Prop:=MemoryChecks.

(* Actual CBMC ID: main.pointer_dereference.6 *)
Definition property_045:Prop:=MemoryChecks.

(* Actual CBMC ID: main.array_bounds.2 *)
Definition property_046:Prop:=MemoryChecks.

(* Actual CBMC ID: main.assertion.3 *)
Definition property_047:Prop:=Assertions.

(* Actual CBMC ID: pidReset.pointer_dereference.1 *)
Definition property_048:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.2 *)
Definition property_049:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.3 *)
Definition property_050:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.4 *)
Definition property_051:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.5 *)
Definition property_052:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.6 *)
Definition property_053:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.7 *)
Definition property_054:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.8 *)
Definition property_055:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.9 *)
Definition property_056:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.10 *)
Definition property_057:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.11 *)
Definition property_058:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.12 *)
Definition property_059:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.13 *)
Definition property_060:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.14 *)
Definition property_061:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.15 *)
Definition property_062:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.16 *)
Definition property_063:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.17 *)
Definition property_064:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.18 *)
Definition property_065:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.19 *)
Definition property_066:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.20 *)
Definition property_067:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.21 *)
Definition property_068:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.22 *)
Definition property_069:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.23 *)
Definition property_070:Prop:=SourceSafety.

(* Actual CBMC ID: pidReset.pointer_dereference.24 *)
Definition property_071:Prop:=SourceSafety.
