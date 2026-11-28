From Stdlib Require Import List ZArith Reals Lia Lra FunctionalExtensionality.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDSupport Require Import Contract Roundoff.
From FivePIDCompleteResetBound Require Import Spec.
From FivePIDCompleteResetBoundSupport Require Import Protocol.
Require FivePIDFilteredSupport.Witness FivePIDResetSupport.Memory.
Import ListNotations.
Local Open Scope Z_scope.
Lemma initialize_memory:forall s b n m mf,F.Initialize s b n m mf->RC.ResetMemory m b Ptrofs.zero->RC.ResetMemory mf b Ptrofs.zero.
Proof. intros s b n m mf INIT;induction INIT;intro MEM;[exact MEM|eapply FivePIDResetSupport.Memory.reset_after_store;[apply IHINIT;exact MEM|eassumption]]. Qed.
Theorem object_exists:forall(original:mem)s,exists m b,Object m b Ptrofs.zero s.
Proof.
 intros original s;destruct(FivePIDFilteredSupport.Witness.allocate_pid original s)as[ma[b[mb[mf[ALLOC[FLAG[INIT PID]]]]]]].
 assert(MA:RC.ResetMemory ma b Ptrofs.zero).
 { constructor.
 - change(0<=0/\0+96<=18446744073709551615);lia.
 - intros z Z;change(0<=z<96)in Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact ALLOC|exact Z]|constructor].
 - change(4|0);exists 0;lia. }
 exists mf,b;constructor.
 - eapply initialize_memory;[exact INIT|eapply FivePIDResetSupport.Memory.reset_after_store;[exact MA|exact FLAG]].
 - exact(FC.pid_load _ _ _ _ PID).
Qed.
(* Actual frozen C-math functions, not unspecified candidate library values. *)
Definition candidateT:=tan32.
Definition candidateC:=cos32.
Definition sample128:float32:=Float32.of_bits(Int.repr 1124073472).
Definition cutoff16:float32:=Float32.of_bits(Int.repr 1098907648).
Definition seed:=FivePIDFilteredSupport.Witness.seed.
Definition initial:=initialized seed Float32.zero sample128 cutoff16 candidateT candidateC.

Lemma actual_tangent:tan32(angle sample128 cutoff16)=Float32.of_bits(Int.repr 1054086082).
Proof. match goal with |- ?a = ?b =>rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);f_equal;vm_compute;reflexivity end. Qed.
Lemma actual_cosine:cos32(Float32.div pi32 four32)=Float32.of_bits(Int.repr 1060439282).
Proof. match goal with |- ?a = ?b =>rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);f_equal;vm_compute;reflexivity end. Qed.
Lemma candidate_a1:a1 candidateT candidateC sample128 cutoff16=Float32.of_bits(Int.repr 3211877372).
Proof. match goal with |- ?a = ?b =>rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);f_equal;vm_compute;reflexivity end. Qed.
Lemma candidate_a2:a2 candidateT candidateC sample128 cutoff16=Float32.of_bits(Int.repr 1051372213).
Proof. match goal with |- ?a = ?b =>rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);f_equal;vm_compute;reflexivity end. Qed.
Lemma candidate_b0:b0 candidateT candidateC sample128 cutoff16=Float32.of_bits(Int.repr 1036513983).
Proof. match goal with |- ?a = ?b =>rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);f_equal;vm_compute;reflexivity end. Qed.
Lemma candidate_b1:Float32.mul two32(b0 candidateT candidateC sample128 cutoff16)=Float32.of_bits(Int.repr 1044902591).
Proof. match goal with |- ?a = ?b =>rewrite<-(Float32.of_to_bits a),<-(Float32.of_to_bits b);f_equal;vm_compute;reflexivity end. Qed.
Theorem candidate_coefficients:FiveLPSupport.Contract.Coefficients(FC.filter_view initial).
Proof.
 unfold FiveLPSupport.Contract.Coefficients,FC.filter_view;change
 ((47/50<= -real32(a1 candidateT candidateC sample128 cutoff16)<=189/200)%R /\
 (83/250<=real32(a2 candidateT candidateC sample128 cutoff16)<=167/500)%R /\
 (3/32<=real32(b0 candidateT candidateC sample128 cutoff16)<=1/8)%R /\
 (3/16<=real32(Float32.mul two32(b0 candidateT candidateC sample128 cutoff16))<=1/4)%R /\
 (3/32<=real32(b0 candidateT candidateC sample128 cutoff16)<=1/8)%R /\
 (forall j,(j<5)%nat->finite32(initial(16+j)%nat))).
 rewrite candidate_a1,candidate_a2,candidate_b1,candidate_b0.
 split;[change((47/50<= -(-15817724*/16777216)<=189/200)%R);lra|].
 split;[change((83/250<=11184821*/33554432<=167/500)%R);lra|].
 split;[change((3/32<=13103807*/134217728<=1/8)%R);lra|].
 split;[change((3/16<=13103807*/67108864<=1/4)%R);lra|].
 split;[change((3/32<=13103807*/134217728<=1/8)%R);lra|].
 intros j J;do 5(destruct j as[|j];[vm_compute;reflexivity|]);lia.
Qed.
Theorem candidate_admissible:forall r y,(forall k,Bounded(r k)16/\Bounded(y k)16)->F.Admissible initial r y.
Proof.
 intros r y INPUT;pose proof(FivePIDFilteredSupport.Witness.seed_admissible r y INPUT)as[BASE REST].
 destruct BASE as[DOMAIN STREAM];destruct DOMAIN as[D[PREV[INTEG[GAINS[LI[LIM[DT[FINITE MEAS]]]]]]]].
 split.
 - split;[|exact INPUT];split;[exact D|];split;[exact PREV|];split;[exact INTEG|];split;[intros j J;destruct J as[<-|[<-|[<-|[<-|[]]]]];apply GAINS;cbn;auto|];split;[exact LI|];split;[exact LIM|];split;[exact DT|];split;[|exact MEAS].
   intros j J;do 23(destruct j as[|j];[vm_compute;reflexivity|]);lia.
 - split;[exact candidate_coefficients|];split;apply FivePIDFilteredSupport.Witness.zero_bound;lra.
Qed.
Theorem candidate_positive:Positive cutoff16.
Proof. split;vm_compute;reflexivity. Qed.
Print Assumptions object_exists.
Print Assumptions candidate_coefficients.
Print Assumptions candidate_admissible.
Print Assumptions candidate_positive.
