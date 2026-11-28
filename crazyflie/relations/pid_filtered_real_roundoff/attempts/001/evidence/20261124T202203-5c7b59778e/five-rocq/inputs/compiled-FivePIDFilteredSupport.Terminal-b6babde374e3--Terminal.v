From Stdlib Require Import List ZArith Lia Reals Lra.
From Flocq.Core Require Import Core.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Ctypes Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract Numerics.
From FivePIDFilteredSupport Require Import Contract Chain Numerics.
From FivePIDFiltered Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Module C:=FivePIDFilteredSupport.Contract.
Module N:=FivePIDSupport.Roundoff.
Module FN:=FivePIDFilteredSupport.Numerics.
Lemma lp_small_numerical:forall s x,LPDomain s x->Bounded(s 5%nat)131072->Bounded(s 6%nat)131072->
 Bounded(raw s x)176128/\Bounded(lp_output s x)71168.
Proof.
 intros s x[CO[D1[D2 X]]]B1 B2;destruct(lp_coeff_bounds s CO)as[A1[A2[C0[C1 C2]]]].
 assert(M1:Bounded(m1 s)126976).
 { unfold m1;eapply mul_exact_bound;[exact B1|exact A1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 126976));apply generic_integer;lia]. }
 assert(T1:Bounded(first s x)131072).
 { unfold first;eapply sub_exact_bound;[exact X|exact M1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 131072));apply generic_integer;lia]. }
 assert(M2:Bounded(m2 s)45056).
 { unfold m2;eapply mul_exact_bound;[exact B2|exact A2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 45056));apply generic_integer;lia]. }
 assert(RAW:Bounded(raw s x)176128).
 { unfold raw;fold(m1 s);fold(m2 s);fold(first s x);eapply sub_exact_bound;[exact T1|exact M2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 176128));apply generic_integer;lia]. }
 assert(Y0:Bounded(y0 s x)22016).
 { unfold y0;eapply mul_exact_bound;[exact RAW|exact C0|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 22016));apply generic_integer;lia]. }
 assert(Y1:Bounded(y1 s)32768).
 { unfold y1;eapply mul_exact_bound;[exact B1|exact C1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 32768));apply generic_integer;lia]. }
 assert(Y2:Bounded(y2 s)16384).
 { unfold y2;eapply mul_exact_bound;[exact B2|exact C2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 16384));apply generic_integer;lia]. }
 assert(PART:Bounded(partial s x)54784).
 { unfold partial;eapply add_exact_bound;[exact Y0|exact Y1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 54784));apply generic_integer;lia]. }
 split;[exact RAW|].
 unfold lp_output;fold(y0 s x);fold(y1 s);fold(y2 s);fold(partial s x);eapply add_exact_bound;[exact PART|exact Y2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 71168));apply generic_integer;lia].
Qed.
Theorem pointer_safety:Spec.NoError.
Proof. intros args m[b[p[s[y[ARGS[MEM DOM]]]]]];subst args;eapply Total.total_no_error;eapply FivePIDFilteredSupport.Chain.pid_call_total;eauto. Qed.
Lemma field_from_memory:forall mf b p s j P,C.PidMemory mf b p s->(j<23)%nat->P(s j)->Field mf b p j P.
Proof. intros;exists(s j);split;[eapply C.pid_load;eauto|assumption]. Qed.
Theorem all_assertions:forall n,(1<=n<=11)%nat->Assertion n.
Proof.
 intros n RANGE b p s y m MEM DOM B1 B2 v mf[t PATH].
 pose proof(Total.total_result _ _ _ _ _ _(FivePIDFilteredSupport.Chain.pid_call_total b p s y m MEM DOM)PATH)as[VALUE[OBJECT[FRAME VALID]]].
 pose proof(domain_numerical s y(proj1 DOM))as N;pose proof(FN.filtered_numerical s y DOM)as NUM.
 destruct(lp_small_numerical _ _(FN.filter_domain s y DOM)B1 B2)as[RAW OUT].
 destruct n as[|[|[|[|[|[|[|[|[|[|[|[|n]]]]]]]]]]]];try lia.
 - exists(filtered_output s y);split;[exact VALUE|exact(proj1(FN.num_output _ _ NUM))].
 - split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1(N.num_error _ _ N))]|];split.
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(FN.num_filter _ _ NUM))].
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(N.num_integral _ _ N))].
 - split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1(N.num_P _ _ N))]|];split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1(FN.num_D _ _ NUM))]|];split.
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(N.num_I _ _ N))].
   + eapply field_from_memory;[exact OBJECT|lia|exact(proj1(N.num_FF _ _ N))].
 - eapply field_from_memory;[exact OBJECT|lia|exact(N.num_error _ _ N)].
 - eapply field_from_memory;[exact OBJECT|lia|split;[exact(proj1 OUT)|change(Rabs(real32(filtered_derivative s y))<=131072)%R;unfold filtered_derivative;pose proof(proj2 OUT);lra]].
 - eapply field_from_memory;[exact OBJECT|lia|exact(N.num_integral _ _ N)].
 - exists(filtered_output s y);split;[exact VALUE|exact(FN.num_output _ _ NUM)].
 - eapply field_from_memory;[exact OBJECT|lia|reflexivity].
 - exact FRAME.
 - split;[eapply field_from_memory;[exact OBJECT|lia|exact(proj1 RAW)]|eapply field_from_memory;[exact OBJECT|lia|exact(proj1 B1)]].
 - eapply field_from_memory;[exact OBJECT|lia|split;[exact(proj1 RAW)|change(Rabs(real32(raw(filter_view s)(derivative s y)))<=262144)%R;pose proof(proj2 RAW);lra]].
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
Print Assumptions all_assertions.
Print Assumptions loop_safety.
