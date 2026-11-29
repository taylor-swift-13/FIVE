From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Floats Values Memory.
From FiveVarianceProof Require Import Domain.
Import ListNotations. Local Open Scope Z_scope.

(* Existence is by finite induction, without evaluating the 65536 stores. *)
Lemma fill_zero_prefix:forall k upper b m,
 0<=Z.of_nat k<=upper->
 Mem.range_perm m b 0 (4*upper) Cur Freeable->
 exists mf,
 Mem.range_perm mf b 0 (4*upper) Cur Freeable /\
 (forall i,0<=i<Z.of_nat k->Mem.load Mfloat32 mf b (4*i)=Some(Vsingle Float32.zero)).
Proof.
 induction k as[|k IH];intros upper b m BOUND PERM.
 - exists m;split;[exact PERM|intros;lia].
 - rewrite Nat2Z.inj_succ in BOUND.
   destruct(IH upper b m ltac:(lia) PERM)as[mm[PM LD]].
   assert(VA:Mem.valid_access mm Mfloat32 b (4*Z.of_nat k) Writable).
   { split.
     - intros z ZR;eapply Mem.perm_implies;[apply PM;cbn[size_chunk]in ZR;lia|constructor].
     - cbn[align_chunk];exists(Z.of_nat k);ring. }
   destruct(Mem.valid_access_store mm Mfloat32 b (4*Z.of_nat k)(Vsingle Float32.zero)VA)as[mf ST].
   exists mf;split.
   + intros z ZR;eapply Mem.perm_store_1;[exact ST|apply PM;exact ZR].
   + intros i RI;rewrite Nat2Z.inj_succ in RI.
     destruct(Z.eq_dec i (Z.of_nat k))as[EQ|NE].
     * subst i;erewrite Mem.load_store_same by exact ST;reflexivity.
     * erewrite Mem.load_store_other;[apply LD;lia|exact ST|right;left;cbn[size_chunk];lia].
Qed.

Theorem zero_array_inhabited:exists pointer m,ZeroArray pointer m.
Proof.
 destruct(Mem.alloc Mem.empty 0 (4*N))as[ma b]eqn:ALLOC.
 assert(PERM:Mem.range_perm ma b 0 (4*N) Cur Freeable).
 { intros z ZR;eapply Mem.perm_alloc_2;[exact ALLOC|exact ZR]. }
 destruct(fill_zero_prefix (Z.to_nat N) N b ma ltac:(unfold N;rewrite Z2Nat.id;lia) PERM)as[mf[PM LD]].
 exists(Vptr b Ptrofs.zero),mf;exists b,Ptrofs.zero.
 split;[reflexivity|];rewrite Ptrofs.unsigned_zero.
 split.
 - change(0+4*65536<=18446744073709551616);lia.
 - split.
   + intros z ZR;eapply Mem.perm_implies;[apply PM;exact ZR|constructor].
   + intros i RI;cbn[Z.add];apply LD;rewrite Z2Nat.id;[exact RI|unfold N;lia].
Qed.
Theorem domain_inhabited:exists args m,ValidInputs args m.
Proof.
 destruct zero_array_inhabited as[p[m ZEROS]].
 exists[p;Vint(Int.repr N)],m;exists p;auto.
Qed.
Print Assumptions zero_array_inhabited.
Print Assumptions domain_inhabited.
