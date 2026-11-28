From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FivePaparazziUpdateMedianFilterFNoErrorV2 Require Import Spec.
From FivePaparazziUpdateMedianFilterFSupport Require Import MedianMemory.
Import ListNotations.
Open Scope Z_scope.

(** The frozen domain admits every new-sample bit pattern. For size one,
    the raw cell is overwritten before its first read, so its initial bytes
    and every scratch byte can remain undefined in a freshly allocated block. *)
Theorem caller_domain_inhabited_for_every_sample : forall sample:float32,
 exists b m,Spec.typed_arguments[Vptr b Ptrofs.zero;Vsingle sample]m.
Proof.
 intros sample;destruct(Mem.alloc Mem.empty 0 108)as[ma b]eqn:ALLOC.
 assert(R:Mem.range_perm ma b 0 108 Cur Writable).
 { intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact ALLOC|exact Z]|constructor]. }
 assert(VI:Mem.valid_access ma Mint8unsigned b 104 Writable)by(eapply byte_cell_access;[exact R|lia]).
 destruct(Mem.valid_access_store ma Mint8unsigned b 104(Vint Int.zero)VI)as[mi SI].
 assert(RI:Mem.range_perm mi b 0 108 Cur Writable)by(eapply range_store;eauto).
 assert(VS:Mem.valid_access mi Mint8unsigned b 105 Writable)by(eapply byte_cell_access;[exact RI|lia]).
 destruct(Mem.valid_access_store mi Mint8unsigned b 105(Vint Int.one)VS)as[mf SS].
 exists b,mf;unfold Spec.typed_arguments.
 exists b,Ptrofs.zero,sample,Int.zero,Int.one.
 split;[reflexivity|];rewrite Ptrofs.unsigned_zero;split;[reflexivity|].
 split;[change(108<=18446744073709551616);lia|].
 split;[eapply range_store;[exact SS|exact RI]|].
 split.
 - erewrite Mem.load_store_other;[exact(Mem.load_store_same _ _ _ _ _ _ SI)|exact SS|right;left;reflexivity].
 - split;[exact(Mem.load_store_same _ _ _ _ _ _ SS)|].
   split;[change(1<=1<=13);lia|].
   split;[change(0<=0<1);lia|].
   intros k K NE;change(0<=k<1)in K;change(k<>0)in NE;lia.
Qed.
Print Assumptions caller_domain_inhabited_for_every_sample.
