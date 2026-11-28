From Stdlib Require Import List ZArith Lia Reals.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Ctypes Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Chain Roundoff.
From FivePIDRecheck Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Theorem pointer_safety:PointerSafety.
Proof. intros args m[b[p[s[y[ARGS[MEM DOM]]]]]];subst args;eapply Total.total_no_error;eapply pid_call_total;eauto. Qed.
Lemma field_from_memory:forall mf b p s j P,PidMemory mf b p s->(j<23)%nat->P(s j)->Field mf b p j P.
Proof. intros;exists(s j);split;[eapply pid_load;eauto|assumption]. Qed.
Theorem all_assertions:forall n,(1<=n<=9)%nat->Assertion n.
Proof.
 intros n RANGE b p s y m MEM DOM v mf[t PATH].
 pose proof(Total.total_result _ _ _ _ _ _(pid_call_total b p s y m MEM DOM)PATH)as[VALUE[OBJECT[FRAME VALID]]].
 pose proof(domain_numerical s y DOM)as N.
 destruct n as[|[|[|[|[|[|[|[|[|[|n]]]]]]]]]];try lia.
 - exists(output s y);split;[exact VALUE|exact(proj1(num_output _ _ N))].
 - split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_error _ _ N))]|];split.
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_derivative _ _ N))].
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_integral _ _ N))].
 - split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_P _ _ N))]|];split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_D _ _ N))]|];split.
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_I _ _ N))].
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(num_FF _ _ N))].
 - eapply field_from_memory;[exact OBJECT|lia|exact(num_error _ _ N)].
 - eapply field_from_memory;[exact OBJECT|lia|exact(num_derivative _ _ N)].
 - eapply field_from_memory;[exact OBJECT|lia|exact(num_integral _ _ N)].
 - exists(output s y);split;[exact VALUE|exact(num_output _ _ N)].
 - eapply field_from_memory;[exact OBJECT|lia|reflexivity].
 - exact FRAME.
Qed.
Lemma wrapper_access:forall m b j,Wrapper112 m b->0<=j<112->Mem.valid_access m Mint8unsigned b j Writable.
Proof.
 intros m b j RW J;constructor.
 - intros z Z;apply RW;cbn[size_chunk]in Z;lia.
 - cbn[align_chunk];exists j;ring.
Qed.
Theorem loop_safety:LoopSafety.
Proof.
 intros m b before W B j J;split;[lia|];split;[apply Int64.unsigned_repr;change(0<=j<=18446744073709551615);lia|];split.
 - eapply Mem.perm_valid_block;apply W;exact J.
 - split.
   + eapply Mem.perm_valid_block;apply B;exact J.
   + split;[eapply Mem.valid_access_implies;[apply wrapper_access;assumption|constructor]|apply wrapper_access;assumption].
Qed.
Print Assumptions pointer_safety.
Print Assumptions all_assertions.
Print Assumptions loop_safety.
