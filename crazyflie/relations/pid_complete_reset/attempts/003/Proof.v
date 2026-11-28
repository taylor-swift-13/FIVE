From Stdlib Require Import List Reals.
From compcert Require Import Integers Floats AST Values Memory Csem.
From FivePIDSupport Require Import Contract.
From FivePIDCompleteResetBound Require Import Spec.
Require FivePIDCompleteResetBoundSupport.Initializer FivePIDCompleteResetBoundSupport.Protocol FivePIDCompleteResetBoundSupport.Witness FivePIDCompleteResetBoundSupport.Core.
Theorem source_join:ClosedSourceJoin.
Proof. intros sample cutoff actual s b p m POS OBJ;exact(FivePIDCompleteResetBoundSupport.Protocol.source_join tan32 cos32 sample cutoff actual s b p m(numerical_binding sample cutoff)POS OBJ). Qed.
Theorem history_independence:ClosedHistoryIndependence.
Proof. intros sample cutoff actual s t ba pa bb pb ma mb POS HIST OA OB r y ADM n;exact(FivePIDCompleteResetBoundSupport.Protocol.history_independence tan32 cos32 sample cutoff actual s t ba pa bb pb ma mb(numerical_binding sample cutoff)POS HIST OA OB r y ADM n). Qed.
Theorem specification_erasure:SpecificationErasure.
Proof. exact FivePIDCompleteResetBoundSupport.Core.specification_erasure. Qed.
Theorem same_snapshot_continuation:SameSnapshotContinuation.
Proof. exact FivePIDCompleteResetBoundSupport.Core.same_snapshot_continuation. Qed.
Theorem source_delay_suffix:FivePIDCompleteResetBoundSupport.Initializer.DelaySuffixGoal.
Proof. exact FivePIDCompleteResetBoundSupport.Initializer.actual_delay_suffix. Qed.
Theorem filter_no_error:forall m b p s sample cutoff,Object m b p s->Positive cutoff->
 FiveShared.verification.Obligations.no_error FE.ge(FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m).
Proof. intros;eapply FivePIDCompleteResetBoundSupport.Protocol.filter_no_error with(T:=tan32)(C:=cos32);[exact H|apply numerical_binding|exact H0]. Qed.
Theorem filter_termination:forall m b p s sample cutoff,Object m b p s->Positive cutoff->
 FiveShared.verification.Obligations.terminates FE.ge(FE.entry(Vptr b p::Vsingle sample::Vsingle cutoff::Vint Int.one::nil)m).
Proof. intros;eapply FivePIDCompleteResetBoundSupport.Protocol.filter_termination with(T:=tan32)(C:=cos32);[exact H|apply numerical_binding|exact H0]. Qed.
Theorem object_nonvacuity:forall(original:mem)s,exists m b,Object m b Ptrofs.zero s.
Proof. exact FivePIDCompleteResetBoundSupport.Witness.object_exists. Qed.
Theorem initial_numerical_nonvacuity:forall r y,(forall k,Bounded(r k)16%R/\Bounded(y k)16%R)->
 F.Admissible FivePIDCompleteResetBoundSupport.Witness.initial r y.
Proof. exact FivePIDCompleteResetBoundSupport.Witness.candidate_admissible. Qed.
Theorem actual_configured_protocol_nonvacuity:forall(original:mem)s,
 OldHistories s FivePIDCompleteResetBoundSupport.Witness.seed->
 exists m b mf,Object m b Ptrofs.zero s /\
 Protocol b Ptrofs.zero Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 m mf /\
 FC.PidMemory mf b Ptrofs.zero(initialized s Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 tan32 cos32) /\
 (forall r y,(forall k,Bounded(r k)16%R/\Bounded(y k)16%R)->
 F.Admissible(initialized s Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 tan32 cos32)r y).
Proof.
 intros original s HIST;destruct(object_nonvacuity original s)as[m[b OBJ]].
 destruct(source_join FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 Float32.zero s b Ptrofs.zero m FivePIDCompleteResetBoundSupport.Witness.candidate_positive OBJ)as[[mf[PATH POST]]ALL].
 exists m,b,mf;split;[exact OBJ|];split;[exact PATH|];split;[exact POST|].
 intros r y INPUT;rewrite(specification_erasure s FivePIDCompleteResetBoundSupport.Witness.seed Float32.zero FivePIDCompleteResetBoundSupport.Witness.sample128 FivePIDCompleteResetBoundSupport.Witness.cutoff16 tan32 cos32 HIST).
 exact(initial_numerical_nonvacuity r y INPUT).
Qed.
Print Assumptions source_join.
Print Assumptions history_independence.
Print Assumptions specification_erasure.
Print Assumptions same_snapshot_continuation.
Print Assumptions source_delay_suffix.
Print Assumptions filter_no_error.
Print Assumptions filter_termination.
Print Assumptions object_nonvacuity.
Print Assumptions initial_numerical_nonvacuity.
Print Assumptions actual_configured_protocol_nonvacuity.
