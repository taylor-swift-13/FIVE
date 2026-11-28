Require Import FivePIDCompleteReset.Spec.
Require Import FivePIDCompleteResetSupport.Initializer.
Require Import FivePIDCompleteResetAttempt001.Proof.
Definition goal_0 : FivePIDCompleteReset.Spec.SpecificationErasure := FivePIDCompleteResetAttempt001.Proof.specification_erasure.
Print Assumptions goal_0.
Definition goal_1 : FivePIDCompleteReset.Spec.SameSnapshotContinuation := FivePIDCompleteResetAttempt001.Proof.same_snapshot_continuation.
Print Assumptions goal_1.
Definition goal_2 : FivePIDCompleteReset.Spec.ExternalCallTotality := FivePIDCompleteResetAttempt001.Proof.external_call_totality.
Print Assumptions goal_2.
Definition goal_3 : FivePIDCompleteResetSupport.Initializer.DelaySuffixGoal := FivePIDCompleteResetAttempt001.Proof.source_delay_suffix.
Print Assumptions goal_3.
