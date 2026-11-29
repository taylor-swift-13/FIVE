
from pathlib import Path
old=Path('paparazzi/models/float_quat_of_rmat/rocq/no_error/attempts/001/Proof.v').read_text()
w=old[old.index('Theorem domain_inhabited:'):]
a=w.index(' assert(Q:Spec.Quaternion');b=w.index(' assert(M:Spec.Matrix',a);w=w[:a]+w[b:]
w=w.replace('intros z Z;eapply Mem.perm_implies;[apply PERM;exact Z|constructor]','intros z Z;apply PERM;exact Z')
w=w.replace('exists[Vptr b Ptrofs.zero;Vptr b Ptrofs.zero],m9.\n exists(Vptr b Ptrofs.zero),(Vptr b Ptrofs.zero);split;[reflexivity|];split;assumption.','exists[Vptr b Ptrofs.zero],m9.\n exists(Vptr b Ptrofs.zero);split;[reflexivity|exact M].')
s=r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FiveRmatReorthNoError Require Import Spec.
From FiveRmatReorthProof Require Import Memory Matrix Body.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
Lemma matrix_memory:forall pointer m,Spec.Matrix pointer m->
 exists b p,pointer=Vptr b p/\MMemory m b p/\
 forall i,(i<9)%nat->Mem.valid_access m Mfloat32 b(offset p i)Writable.
Proof.
 intros pointer m[b[p[EQ[BOUND[PERM READ]]]]].
 exists b,p;split;[exact EQ|];split.
 - constructor;[exact BOUND|];intros i I;exact(READ i I).
 - intros i I;constructor.
   + intros z Z;apply PERM;unfold offset,base in *;cbn[size_chunk]in Z;lia.
   + destruct(READ 0%nat ltac:(lia))as[x LD].
     replace(Ptrofs.unsigned p+4*Z.of_nat 0)with(Ptrofs.unsigned p)in LD by lia.
     pose proof(proj2(Mem.load_valid_access _ _ _ _ _ LD))as A.
     destruct A as[k A];exists(k+Z.of_nat i);unfold offset,base;cbn[align_chunk]in *;lia.
Qed.
Theorem no_error:Spec.NoError.
Proof.
 intros args m[rm[EQ M]].
 destruct(matrix_memory rm m M)as[b[p[MEQ[MM WRITE]]]].
 subst args rm;apply(Total.total_no_error _ (fun _ _=>True)).
 exact(Body.entry_total m b p MM WRITE).
Qed.
Print Assumptions no_error.
"""
Path('paparazzi/models/float_rmat_reorthogonalize/rocq/no_error/attempts/001/Proof.v').write_text(s+w)
