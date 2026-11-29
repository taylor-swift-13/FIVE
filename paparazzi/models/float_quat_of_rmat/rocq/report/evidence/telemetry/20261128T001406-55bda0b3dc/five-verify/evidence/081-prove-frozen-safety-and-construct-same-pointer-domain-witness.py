
from pathlib import Path
d=Path('paparazzi/models/float_quat_of_rmat/rocq/no_error/attempts/001')
old=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/no_error/attempts/001/Proof.v').read_text()
a=old.index('Lemma valid_memory:');b=old.index('Lemma rates_memory:')
head=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveQuatOfRmatNoError Require Import Spec.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Body.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
"""
s=head+old[a:b]+r"""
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
"""
for i in range(9):
 s+=f' destruct(Mem.valid_access_store m{i} Mfloat32 b {4*i}(Vsingle Float32.zero)(W{i} {i} ltac:(lia)))as[m{i+1} S{i}].\n'
 s+=f' assert(W{i+1}:forall j,0<=j<9->Mem.valid_access m{i+1} Mfloat32 b(4*j)Writable).\n'
 s+=f' {{ intros;eapply Mem.store_valid_access_1;[exact S{i}|apply W{i};assumption]. }}\n'
s+=' assert(LD:forall i:nat,(i<9)%nat->Mem.load Mfloat32 m9 b(4*Z.of_nat i)=Some(Vsingle Float32.zero)).\n'
s+=' { intros i I;destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;cbn[Z.of_nat Z.mul].\n'
for i in range(9):
 s+='   '+('-'if i==0 else'-')+' '
 for j in reversed(range(i+1,9)):
  s+=f'erewrite Mem.load_store_other;[|exact S{j}|right;cbn[size_chunk];lia].\n     '
 s+=f'erewrite Mem.load_store_same by exact S{i};reflexivity.\n'
s+=' }\n assert(PERM:Mem.range_perm m9 b 0 36 Cur Writable).\n { intros z Z.\n'
for i in reversed(range(9)):s+=f'   eapply Mem.perm_store_1;[exact S{i}|].\n'
s+='   eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor]. }\n'
s+=r""" assert(Q:Spec.Quaternion(Vptr b Ptrofs.zero)m9).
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
"""
(d/'Proof.v').write_text(s)
