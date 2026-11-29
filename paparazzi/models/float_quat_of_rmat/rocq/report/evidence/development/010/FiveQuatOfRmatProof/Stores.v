From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Csyntax Csem Cexec.
From FiveGuidanceEntry Require Import BigstepSupport StackCleanup.
From FiveQuatOfRmatProof Require Import QuatMemory Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QE:=FiveQuatOfRmat.Execution.
Lemma q_any_single_store:forall m mf qb qp wb z x,
 QMemory m qb qp->Mem.valid_access m Mfloat32 wb z Writable->
 Mem.store Mfloat32 m wb z(Vsingle x)=Some mf->QMemory mf qb qp.
Proof.
 intros m mf qb qp wb z x QM VA ST;constructor;[exact(q_bound _ _ _ QM)| |].
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply q_write;eauto].
 - intros i I;destruct(peq qb wb)as[EQ|NE].
   + subst wb;destruct(Z.eq_dec(offset qp i)z)as[EQ|NE].
     * exists x;rewrite EQ;erewrite Mem.load_store_same by exact ST;reflexivity.
     * destruct(q_read _ _ _ QM i I)as[y LD];exists y.
       erewrite Mem.load_store_other;[exact LD|exact ST|right].
       pose proof(proj2(q_write _ _ _ QM i I))as A.
       pose proof(proj2 VA)as B.
       destruct A as[k A];destruct B as[l B];cbn[align_chunk size_chunk]in *;lia.
   + destruct(q_read _ _ _ QM i I)as[y LD];exists y.
     erewrite Mem.load_store_other;[exact LD|exact ST|left;exact NE].
Qed.
