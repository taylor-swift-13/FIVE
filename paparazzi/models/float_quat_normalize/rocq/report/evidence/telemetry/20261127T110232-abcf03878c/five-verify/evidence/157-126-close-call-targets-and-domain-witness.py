
from pathlib import Path
c=Path('paparazzi/models/float_quat_normalize')
p=c/'rocq/support/Closure.v';p.write_text(p.read_text().replace('cbn[allowed];auto','cbn[allowed In];auto').replace(' Show.\n',''))
p=c/'rocq/no_error/attempts/001/Proof.v'
s=r"""
Theorem domain_inhabited:exists args m,Spec.ValidQuaternion args m.
Proof.
 destruct(Mem.alloc Mem.empty 0 16)as[m0 b]eqn:AL.
 assert(W0:forall i,0<=i<4->Mem.valid_access m0 Mfloat32 b(4*i)Writable).
 { intros i I;constructor;[|exists i;reflexivity].
   intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|cbn[size_chunk]in Z;lia]|constructor]. }
"""
for i in range(4):
 s+=f" destruct(Mem.valid_access_store m{i} Mfloat32 b {4*i}(Vsingle Float32.zero)(W{i} {i} ltac:(lia)))as[m{i+1} S{i}].\n"
 if i<3:
  s+=f" assert(W{i+1}:forall j,0<=j<4->Mem.valid_access m{i+1} Mfloat32 b(4*j)Writable).\n {{ intros;eapply Mem.store_valid_access_1;[exact S{i}|apply W{i};assumption]. }}\n"
s+=r""" exists [Vptr b Ptrofs.zero],m4.
 exists b,Ptrofs.zero,Float32.zero,Float32.zero,Float32.zero,Float32.zero.
 split;[reflexivity|];split;[vm_compute;lia|];split.
 - rewrite Ptrofs.unsigned_zero;intros z Z.
   eapply Mem.perm_store_1;[exact S3|].
   eapply Mem.perm_store_1;[exact S2|].
   eapply Mem.perm_store_1;[exact S1|].
   eapply Mem.perm_store_1;[exact S0|].
   eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor].
 - rewrite Ptrofs.unsigned_zero;cbn[Z.add].
   repeat split.
"""
for i in range(4):
 s+='   + '
 for j in range(3,i,-1):
  s+=f"erewrite Mem.load_store_other;[|exact S{j}|right;cbn[size_chunk];lia].\n     "
 s+=f"erewrite Mem.load_store_same by exact S{i};reflexivity.\n"
s+="Qed.\nPrint Assumptions domain_inhabited.\n"
p.write_text(p.read_text()+s)
