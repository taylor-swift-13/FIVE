From Stdlib Require Import List Reals.
From compcert Require Import Integers Floats AST Values Memory Csem.
From FivePIDCompleteReset Require Import Spec.
Require FivePIDCompleteResetSupport.Initializer FivePIDCompleteResetSupport.Protocol FivePIDCompleteResetSupport.Witness.
Require FivePIDCompleteResetAttempt001.Proof.
Theorem source_join:SourceJoin.
Proof. exact FivePIDCompleteResetSupport.Protocol.source_join. Qed.
Theorem history_independence:HistoryIndependence.
Proof. exact FivePIDCompleteResetSupport.Protocol.history_independence. Qed.
Theorem specification_erasure:SpecificationErasure.
Proof. exact FivePIDCompleteResetAttempt001.Proof.specification_erasure. Qed.
Theorem same_snapshot_continuation:SameSnapshotContinuation.
Proof. exact FivePIDCompleteResetAttempt001.Proof.same_snapshot_continuation. Qed.
Theorem external_call_totality:ExternalCallTotality.
Proof. exact FivePIDCompleteResetAttempt001.Proof.external_call_totality. Qed.
Theorem source_delay_suffix:FivePIDCompleteResetSupport.Initializer.DelaySuffixGoal.
Proof. exact FivePIDCompleteResetAttempt001.Proof.source_delay_suffix. Qed.
Theorem filter_no_error:forall m b p s sample cutoff T C,Object m b p s->MathInterface sample cutoff T C->Positive cutoff->
 FiveShared.verification.Obligations.no_error FE.ge(FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m).
Proof. exact FivePIDCompleteResetSupport.Protocol.filter_no_error. Qed.
Theorem filter_termination:forall m b p s sample cutoff T C,Object m b p s->MathInterface sample cutoff T C->Positive cutoff->
 FiveShared.verification.Obligations.terminates FE.ge(FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m).
Proof. exact FivePIDCompleteResetSupport.Protocol.filter_termination. Qed.
Theorem object_nonvacuity:forall(original:mem)s,exists m b,Object m b Ptrofs.zero s.
Proof. exact FivePIDCompleteResetSupport.Witness.object_exists. Qed.
Theorem initial_numerical_nonvacuity:forall r y,(forall k,FivePIDSupport.Contract.Bounded(r k)16%R/\FivePIDSupport.Contract.Bounded(y k)16%R)->
 F.Admissible FivePIDCompleteResetSupport.Witness.initial r y.
Proof. exact FivePIDCompleteResetSupport.Witness.candidate_admissible. Qed.
Print Assumptions source_join.
Print Assumptions history_independence.
Print Assumptions specification_erasure.
Print Assumptions same_snapshot_continuation.
Print Assumptions external_call_totality.
Print Assumptions source_delay_suffix.
Print Assumptions filter_no_error.
Print Assumptions filter_termination.
Print Assumptions object_nonvacuity.
Print Assumptions initial_numerical_nonvacuity.
