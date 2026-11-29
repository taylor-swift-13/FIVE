From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveQuatOfRmatNoError Require Import Spec.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Body.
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

Lemma matrix_memory:forall pointer m,Spec.Matrix pointer m->
 exists b p,pointer=Vptr b p/\MMemory m b p.
Proof.
 intros pointer m[b[p[EQ[BOUND[PERM READ]]]]].
 exists b,p;split;[exact EQ|];constructor;[exact BOUND|].
 intros i I;exact(READ i I).
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m[q[rm[EQ[Q M]]]].
 destruct(valid_memory q m Q)as[qb[qp[QEQ QM]]].
 destruct(matrix_memory rm m M)as[wb[wp[MEQ MM]]].
 subst args q rm;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m qb qp wb wp QM MM).
Qed.
Print Assumptions no_error.
Theorem domain_inhabited:exists args m,Spec.ValidInputs args m.
Proof.
 destruct(Mem.alloc Mem.empty 0 36)as[m0 b]eqn:AL.
 assert(W0:forall i,0<=i<9->Mem.valid_access m0 Mfloat32 b(4*i)Writable).
 { intros i I;constructor;[|exists i;cbn[align_chunk];lia].
   intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|cbn[size_chunk]in Z;lia]|constructor]. }
 destruct(Mem.valid_access_store m0 Mfloat32 b 0(Vsingle Float32.zero)(W0 0 ltac:(lia)))as[m1 S0].
 assert(W1:forall j,0<=j<9->Mem.valid_access m1 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S0|apply W0;assumption]. }
 destruct(Mem.valid_access_store m1 Mfloat32 b 4(Vsingle Float32.zero)(W1 1 ltac:(lia)))as[m2 S1].
 assert(W2:forall j,0<=j<9->Mem.valid_access m2 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S1|apply W1;assumption]. }
 destruct(Mem.valid_access_store m2 Mfloat32 b 8(Vsingle Float32.zero)(W2 2 ltac:(lia)))as[m3 S2].
 assert(W3:forall j,0<=j<9->Mem.valid_access m3 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S2|apply W2;assumption]. }
 destruct(Mem.valid_access_store m3 Mfloat32 b 12(Vsingle Float32.zero)(W3 3 ltac:(lia)))as[m4 S3].
 assert(W4:forall j,0<=j<9->Mem.valid_access m4 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S3|apply W3;assumption]. }
 destruct(Mem.valid_access_store m4 Mfloat32 b 16(Vsingle Float32.zero)(W4 4 ltac:(lia)))as[m5 S4].
 assert(W5:forall j,0<=j<9->Mem.valid_access m5 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S4|apply W4;assumption]. }
 destruct(Mem.valid_access_store m5 Mfloat32 b 20(Vsingle Float32.zero)(W5 5 ltac:(lia)))as[m6 S5].
 assert(W6:forall j,0<=j<9->Mem.valid_access m6 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S5|apply W5;assumption]. }
 destruct(Mem.valid_access_store m6 Mfloat32 b 24(Vsingle Float32.zero)(W6 6 ltac:(lia)))as[m7 S6].
 assert(W7:forall j,0<=j<9->Mem.valid_access m7 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S6|apply W6;assumption]. }
 destruct(Mem.valid_access_store m7 Mfloat32 b 28(Vsingle Float32.zero)(W7 7 ltac:(lia)))as[m8 S7].
 assert(W8:forall j,0<=j<9->Mem.valid_access m8 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S7|apply W7;assumption]. }
 destruct(Mem.valid_access_store m8 Mfloat32 b 32(Vsingle Float32.zero)(W8 8 ltac:(lia)))as[m9 S8].
 assert(W9:forall j,0<=j<9->Mem.valid_access m9 Mfloat32 b(4*j)Writable).
 { intros;eapply Mem.store_valid_access_1;[exact S8|apply W8;assumption]. }
 assert(LD:forall i:nat,(i<9)%nat->Mem.load Mfloat32 m9 b(4*Z.of_nat i)=Some(Vsingle Float32.zero)).
 { intros i I;destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;cbn[Z.of_nat Z.mul].
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S6|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S5|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S4|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S3|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S2|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S1|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S0;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S6|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S5|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S4|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S3|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S2|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S1;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S6|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S5|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S4|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S3|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S2;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S6|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S5|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S4|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S3;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S6|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S5|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S4;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S6|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S5;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_other;[|exact S7|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S6;reflexivity.
   - erewrite Mem.load_store_other;[|exact S8|right;cbn[size_chunk];lia].
     erewrite Mem.load_store_same by exact S7;reflexivity.
   - erewrite Mem.load_store_same by exact S8;reflexivity.
 }
 assert(PERM:Mem.range_perm m9 b 0 36 Cur Writable).
 { intros z Z.
   eapply Mem.perm_store_1;[exact S8|].
   eapply Mem.perm_store_1;[exact S7|].
   eapply Mem.perm_store_1;[exact S6|].
   eapply Mem.perm_store_1;[exact S5|].
   eapply Mem.perm_store_1;[exact S4|].
   eapply Mem.perm_store_1;[exact S3|].
   eapply Mem.perm_store_1;[exact S2|].
   eapply Mem.perm_store_1;[exact S1|].
   eapply Mem.perm_store_1;[exact S0|].
   eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor]. }
 assert(Q:Spec.Quaternion(Vptr b Ptrofs.zero)m9).
 { exists b,Ptrofs.zero,Float32.zero,Float32.zero,Float32.zero,Float32.zero.
   split;[reflexivity|];split;[change(16<=18446744073709551616);lia|];split.
   - rewrite Ptrofs.unsigned_zero;intros z Z;apply PERM;lia.
   - rewrite Ptrofs.unsigned_zero;cbn[Z.add].
     split;[exact(LD 0%nat ltac:(lia))|].
     split;[exact(LD 1%nat ltac:(lia))|].
     split;[exact(LD 2%nat ltac:(lia))|exact(LD 3%nat ltac:(lia))]. }
 assert(M:Spec.Matrix(Vptr b Ptrofs.zero)m9).
 { exists b,Ptrofs.zero;split;[reflexivity|];split;[change(36<=18446744073709551616);lia|];split.
   - rewrite Ptrofs.unsigned_zero;intros z Z;eapply Mem.perm_implies;[apply PERM;exact Z|constructor].
   - intros i I;exists Float32.zero;rewrite Ptrofs.unsigned_zero,Z.add_0_l;exact(LD i I). }
 exists[Vptr b Ptrofs.zero;Vptr b Ptrofs.zero],m9.
 exists(Vptr b Ptrofs.zero),(Vptr b Ptrofs.zero);split;[reflexivity|];split;assumption.
Qed.
Print Assumptions domain_inhabited.
