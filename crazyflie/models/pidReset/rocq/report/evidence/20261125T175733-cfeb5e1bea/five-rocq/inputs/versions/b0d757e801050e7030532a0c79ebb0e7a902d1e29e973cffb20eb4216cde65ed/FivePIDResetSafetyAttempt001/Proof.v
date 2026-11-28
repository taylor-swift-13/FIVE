From FivePIDResetSafety Require Import Spec.
From FivePIDResetSupport Require Import Contract Call.
Require FiveCrazyfliePIDReset.proof.Obligations.
Theorem no_error_proved:Spec.NoError.
Proof. exact reset_no_error. Qed.
Theorem normal_call_summary_proved:Spec.NormalCallSummary.
Proof. exact reset_call_summary. Qed.
Theorem all_returns_proved:Spec.AllReturns.
Proof. exact reset_all_returns. Qed.
Theorem nonvacuity_proved:Spec.Nonvacuity.
Proof. exact reset_nonvacuity. Qed.
Theorem generated_no_error_proved:FiveCrazyfliePIDReset.proof.Obligations.no_error_goal Contract.Precondition.
Proof. exact no_error_proved. Qed.
Print Assumptions no_error_proved.
Print Assumptions normal_call_summary_proved.
Print Assumptions all_returns_proved.
Print Assumptions nonvacuity_proved.
Print Assumptions generated_no_error_proved.
