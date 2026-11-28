From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveQuatLagrangeNoError Require Import Spec.
From FiveQuatLagrangeProof Require Import QuatMemory Rates Body.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
Lemma valid_memory:forall pointer m,Spec.Quaternion pointer m->
 exists b p,pointer=Vptr b p/\QMemory m b p.
Proof.
 intros pointer m[b[p[a[c[d[f[ARGS[BOUND[PERM[A[C[D F]]]]]]]]]]]].
 exists b,p;split;[exact ARGS|];constructor;[exact BOUND| |].
 - intros i I;constructor.
   + intros z RANGE;apply PERM;unfold offset,base in RANGE.
     destruct i as[|[|[|[|i]]]];cbn[size_chunk]in *;lia.
   + assert(AL:(align_chunk Mfloat32|base p)).
     { exact(proj2(Mem.load_valid_access _ _ _ _ _ A)). }
     destruct AL as[k AL];exists(k+Z.of_nat i);unfold offset;cbn[align_chunk]in *;lia.
 - intros i I;destruct i as[|[|[|[|i]]]];try lia;unfold offset;cbn;unfold base;[exists a|exists c|exists d|exists f];cbn;try rewrite Z.add_0_r;assumption.
Qed.
Lemma rates_memory:forall pointer m,Spec.Rates pointer m->
 exists b p,pointer=Vptr b p/\RMemory m b p.
Proof.
 intros pointer m[b[p[a[c[d[EQ[BOUND[PERM[A[C D]]]]]]]]]].
 exists b,p;split;[exact EQ|];constructor;[exact BOUND|].
 intros i I;destruct i as[|[|[|i]]];try lia;unfold offset;cbn;unfold base;[exists a|exists c|exists d];cbn;try rewrite Z.add_0_r;assumption.
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m[o[r[q[EQ[O[R Q]]]]]].
 destruct(valid_memory o m O)as[ob[op[OEQ OM]]].
 destruct(rates_memory r m R)as[rb[rp[REQ RM]]].
 destruct(valid_memory q m Q)as[qb[qp[QEQ QM]]].
 subst args o r q;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m ob op rb rp qb qp OM RM QM).
Qed.
Print Assumptions no_error.
Theorem single_inhabited:exists pointer m,Spec.Quaternion pointer m.
Proof.
 destruct(Mem.alloc Mem.empty 0 16)as[m0 b]eqn:AL.
 assert(W0:forall i,0<=i<4->Mem.valid_access m0 Mfloat32 b(4*i)Writable).
 { intros i I;constructor;[|exists i;cbn[align_chunk];lia].
   intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|cbn[size_chunk]in Z;lia]|constructor]. }
 destruct(Mem.valid_access_store m0 Mfloat32 b 0(Vsingle Float32.zero)(W0 0 ltac:(lia)))as[m1 S0].
 assert(W1:forall j,0<=j<4->Mem.valid_access m1 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S0|apply W0;assumption]. }
 destruct(Mem.valid_access_store m1 Mfloat32 b 4(Vsingle Float32.zero)(W1 1 ltac:(lia)))as[m2 S1].
 assert(W2:forall j,0<=j<4->Mem.valid_access m2 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S1|apply W1;assumption]. }
 destruct(Mem.valid_access_store m2 Mfloat32 b 8(Vsingle Float32.zero)(W2 2 ltac:(lia)))as[m3 S2].
 assert(W3:forall j,0<=j<4->Mem.valid_access m3 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S2|apply W2;assumption]. }
 destruct(Mem.valid_access_store m3 Mfloat32 b 12(Vsingle Float32.zero)(W3 3 ltac:(lia)))as[m4 S3].
 exists(Vptr b Ptrofs.zero),m4.
 exists b,Ptrofs.zero,Float32.zero,Float32.zero,Float32.zero,Float32.zero.
 split;[reflexivity|];split;[change(16<=18446744073709551616);lia|];split.
 - rewrite Ptrofs.unsigned_zero;intros z Z.
   eapply Mem.perm_store_1;[exact S3|].
   eapply Mem.perm_store_1;[exact S2|].
   eapply Mem.perm_store_1;[exact S1|].
   eapply Mem.perm_store_1;[exact S0|].
   eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor].
 - rewrite Ptrofs.unsigned_zero;cbn[Z.add].
   repeat split.
   + erewrite Mem.load_store_other;[|exact S3|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S2|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S1|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S0;reflexivity.
   + erewrite Mem.load_store_other;[|exact S3|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S2|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S1;reflexivity.
   + erewrite Mem.load_store_other;[|exact S3|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S2;reflexivity.
   + erewrite Mem.load_store_same by exact S3;reflexivity.
Qed.
Lemma quaternion_as_rates:forall pointer m,Spec.Quaternion pointer m->Spec.Rates pointer m.
Proof.
 intros pointer m[b[p[a[c[d[f[EQ[BOUND[PERM[A[C[D F]]]]]]]]]]]].
 exists b,p,a,c,d;split;[exact EQ|];split;[lia|];split.
 - intros z RANGE;eapply Mem.perm_implies;[apply PERM;lia|constructor].
 - repeat split;assumption.
Qed.
Theorem domain_inhabited:exists args m,Spec.ValidInputs args m.
Proof.
 destruct single_inhabited as[q[m Q]];exists[q;q;q],m.
 exists q,q,q;split;[reflexivity|];split;[exact Q|];split;[apply quaternion_as_rates;exact Q|exact Q].
Qed.
Print Assumptions domain_inhabited.
