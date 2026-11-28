From FivePIDReal Require Import Spec.
From FivePIDRealSupport Require Import Cycles Witness.
Theorem execution_exists_proved:Spec.ExecutionExists.
Proof. exact Cycles.execution_exists. Qed.
Theorem every_execution_proved:Spec.EveryExecution.
Proof. exact Cycles.every_execution. Qed.
Theorem nonvacuity_proved:Spec.Nonvacuity.
Proof. exact Witness.nonvacuity. Qed.
Print Assumptions execution_exists_proved.
Print Assumptions every_execution_proved.
Print Assumptions nonvacuity_proved.
