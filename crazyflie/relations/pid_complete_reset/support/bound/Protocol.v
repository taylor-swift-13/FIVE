From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Chain.
From FivePIDCompleteResetBound Require Import Spec.
From FivePIDCompleteResetBoundSupport Require Import FilterWrapper.
Require FivePIDResetSupport.Call FivePIDResetSupport.Memory.
Require FivePIDCompleteResetBoundSupport.Core.
Import ListNotations.
Local Open Scope Z_scope.
Definition reset_snapshot(s:Snapshot)(actual:float32)(j:nat):float32:=match j with
 |1%nat=>Float32.zero|2%nat=>actual|3%nat=>Float32.zero|4%nat=>Float32.zero|_=>s j end.
Lemma reset_object:forall m mr b p s actual v,Object m b p s->RC.Post m b p actual v mr->Object mr b p(reset_snapshot s actual).
Proof.
 intros m mr b p s actual v OBJ POST;constructor;[exact(RC.post_memory _ _ _ _ _ _ POST)|].
 intros j J;destruct(in_dec Nat.eq_dec j[1%nat;2%nat;3%nat;4%nat])as[IN|OUT].
 - rewrite(RC.post_fields _ _ _ _ _ _ POST j IN);f_equal;f_equal.
   simpl in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|BAD]]]];[subst j;reflexivity|subst j;reflexivity|subst j;reflexivity|subst j;reflexivity|contradiction].
 - assert(VAL:reset_snapshot s actual j=s j)by(destruct j as[|[|[|[|[|j]]]]];try reflexivity;exfalso;apply OUT;simpl;auto).
   rewrite VAL,(RC.post_load_frame _ _ _ _ _ _ POST Mfloat32 b(base p+float_offset j)(FivePIDResetSupport.Memory.reset_valid _ _ _ (object_memory _ _ _ _ OBJ))).
   + exact(object_fields _ _ _ _ OBJ j J).
   + unfold RC.Outside;right;assert(j=0%nat \/(5<=j)%nat)by(destruct j as[|[|[|[|[|j]]]]];simpl in OUT;intuition lia);destruct H;[left|right];cbn[size_chunk];unfold float_offset;lia.
Qed.
Lemma initialized_after_reset:forall s actual sample cutoff T C,
 filter_updated(reset_snapshot s actual)sample cutoff T C=initialized s actual sample cutoff T C.
Proof. intros;apply functional_extensionality;intro j;do 23(destruct j as[|j];[reflexivity|]);reflexivity. Qed.
Theorem filter_entry_total:forall m b p s sample cutoff T C,Object m b p s->NumericalBinding sample cutoff T C->Positive cutoff->
 Total.total FE.ge(FilterPost m b p s sample cutoff T C)(FE.entry[Vptr b p;Vsingle sample;Vsingle cutoff;Vint Int.one]m).
Proof. intros;unfold FE.entry;eapply filter_call_total;[exact H|exact H0|exact H1|exact I|intros;apply Total.total_final;assumption]. Qed.
Theorem source_join:SourceJoin.
Proof.
 intros T C sample cutoff actual s b p m MI POS OBJ;split.
 - destruct(FivePIDResetSupport.Call.reset_call_summary b p actual m(object_memory _ _ _ _ OBJ))as[mr[RESET[RP WRITES]]].
   pose proof(reset_object _ _ _ _ _ _ _ OBJ RP)as RO.
   destruct(total_return_exists _ _ _ (filter_entry_total mr b p(reset_snapshot s actual)sample cutoff T C RO MI POS))as[vf[mf[tr[PATH POST]]]].
   exists mf;split.
   + eapply protocol;[exact RESET|exists tr;exact PATH].
   + rewrite<-initialized_after_reset;exact(filter_object _ _ _ _ _ _ _ _ _ _ POST).
 - intros mf PROTOCOL;inversion PROTOCOL as[m0 mr mf0 vr vf RESET FILTER];subst.
   pose proof(FivePIDResetSupport.Call.reset_all_returns b p actual m(object_memory _ _ _ _ OBJ)vr mr RESET)as RP.
   pose proof(reset_object _ _ _ _ _ _ _ OBJ RP)as RO.
   destruct FILTER as[tr PATH].
   pose proof(Total.total_result _ _ _ _ _ _ (filter_entry_total mr b p(reset_snapshot s actual)sample cutoff T C RO MI POS)PATH)as POST.
   rewrite<-initialized_after_reset;exact(filter_object _ _ _ _ _ _ _ _ _ _ POST).
Qed.
Theorem history_independence:HistoryIndependence.
Proof.
 intros T C sample cutoff actual s t ba pa bb pb ma mb MI POS HIST OA OB r y ADM n.
 pose proof(FivePIDCompleteResetBoundSupport.Core.specification_erasure s t actual sample cutoff T C HIST)as SAME.
 destruct(source_join T C sample cutoff actual s ba pa ma MI POS OA)as[[ra[PA MA]]ALLA].
 destruct(source_join T C sample cutoff actual t bb pb mb MI POS OB)as[[rb[PB MB]]ALLB].
 rewrite<-SAME in MB.
 destruct(FivePIDCompleteResetBoundSupport.Core.same_snapshot_continuation(initialized s actual sample cutoff T C)r y ba pa bb pb ra rb ADM MA MB n)as[EX EVERY].
 split.
 - destruct EX as[fa[fb[values[DA DB]]]];exists ra,rb,fa,fb,values;auto.
 - intros xa xb fa fb va vb A B DA DB.
   pose proof(ALLA xa A)as AINIT;pose proof(ALLB xb B)as BINIT;rewrite<-SAME in BINIT.
   destruct(FivePIDCompleteResetBoundSupport.Core.same_snapshot_continuation(initialized s actual sample cutoff T C)r y ba pa bb pb xa xb ADM AINIT BINIT n)as[_ ALL].
   destruct(ALL fa fb va vb DA DB)as[VAL[WORDS REST]];exact(conj WORDS REST).
Qed.
Theorem filter_no_error:forall m b p s sample cutoff T C,Object m b p s->NumericalBinding sample cutoff T C->Positive cutoff->
 FiveShared.verification.Obligations.no_error FE.ge(FE.entry[Vptr b p;Vsingle sample;Vsingle cutoff;Vint Int.one]m).
Proof. intros;eapply Total.total_no_error;eapply filter_entry_total;eassumption. Qed.
Theorem filter_termination:forall m b p s sample cutoff T C,Object m b p s->NumericalBinding sample cutoff T C->Positive cutoff->
 FiveShared.verification.Obligations.terminates FE.ge(FE.entry[Vptr b p;Vsingle sample;Vsingle cutoff;Vint Int.one]m).
Proof. intros;eapply Total.total_termination;eapply filter_entry_total;eassumption. Qed.
Print Assumptions source_join.
Print Assumptions history_independence.
Print Assumptions filter_no_error.
Print Assumptions filter_termination.
