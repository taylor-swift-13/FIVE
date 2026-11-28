From Stdlib Require Import List Reals.
From compcert Require Import Integers Floats AST Values Memory Csem.
From FivePIDSupport Require Import Contract.
From FivePIDCompleteResetBound Require Import Spec.
Require FivePIDCompleteResetBoundSupport.Initializer FivePIDCompleteResetBoundSupport.Witness.
Require FivePIDCompleteResetAttempt003.Proof.
Definition goal_0 : FivePIDCompleteResetBound.Spec.ClosedSourceJoin := FivePIDCompleteResetAttempt003.Proof.source_join.
Print Assumptions goal_0.
Definition goal_1 : FivePIDCompleteResetBound.Spec.ClosedHistoryIndependence := FivePIDCompleteResetAttempt003.Proof.history_independence.
Print Assumptions goal_1.
Definition goal_2 : FivePIDCompleteResetBound.Spec.SpecificationErasure := FivePIDCompleteResetAttempt003.Proof.specification_erasure.
Print Assumptions goal_2.
Definition goal_3 : FivePIDCompleteResetBound.Spec.SameSnapshotContinuation := FivePIDCompleteResetAttempt003.Proof.same_snapshot_continuation.
Print Assumptions goal_3.
Definition goal_4 : FivePIDCompleteResetBoundSupport.Initializer.DelaySuffixGoal := FivePIDCompleteResetAttempt003.Proof.source_delay_suffix.
Print Assumptions goal_4.
Definition goal_5 : forall m b p s sample cutoff,Object m b p s->Positive cutoff->
 FiveShared.verification.Obligations.no_error FE.ge(FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m) := FivePIDCompleteResetAttempt003.Proof.filter_no_error.
Print Assumptions goal_5.
Definition goal_6 : forall m b p s sample cutoff,Object m b p s->Positive cutoff->
 FiveShared.verification.Obligations.terminates FE.ge(FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m) := FivePIDCompleteResetAttempt003.Proof.filter_termination.
Print Assumptions goal_6.
Definition goal_7 : forall(original:mem)s,exists m b,Object m b Ptrofs.zero s := FivePIDCompleteResetAttempt003.Proof.object_nonvacuity.
Print Assumptions goal_7.
Definition goal_8 : forall r y,(forall k,Bounded(r k)16%R/\Bounded(y k)16%R)->
 F.Admissible FivePIDCompleteResetBoundSupport.Witness.initial r y := FivePIDCompleteResetAttempt003.Proof.initial_numerical_nonvacuity.
Print Assumptions goal_8.
Definition goal_9 : forall(original:mem)s,
 OldHistories s FivePIDCompleteResetBoundSupport.Witness.seed->
 exists m b mf,Object m b Ptrofs.zero s /\
 Protocol b Ptrofs.zero Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 m mf /\
 FC.PidMemory mf b Ptrofs.zero(initialized s Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 tan32 cos32) /\
 (forall r y,(forall k,Bounded(r k)16%R/\Bounded(y k)16%R)->
 F.Admissible(initialized s Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 tan32 cos32)r y) := FivePIDCompleteResetAttempt003.Proof.actual_configured_protocol_nonvacuity.
Print Assumptions goal_9.
