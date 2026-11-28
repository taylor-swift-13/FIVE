From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Floats Values Memory Ctypes Csem.
From FiveShared.compcert_libc Require Import Library.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
Open Scope Z_scope.

Lemma filter_layout : sizeof (Ctypes.prog_comp_env Source.prog)
  (Tstruct Source._MedianFilterFloat noattr) = 108.
Proof. vm_compute; reflexivity. Qed.

Lemma copy_regions_disjoint : forall b ofs n,
  1 <= n <= 13 -> Library.disjoint b (ofs+52) b ofs (4*n).
Proof. intros; unfold Library.disjoint; right; left; lia. Qed.

Lemma next_index_in_range : forall n index,
  1 <= n <= 13 -> 0 <= index < n -> 0 <= (index+1) mod n < n.
Proof. intros; apply Z.mod_pos_bound; lia. Qed.

Lemma outer_access_bounds : forall n i,
  1 <= n <= 13 -> 1 <= i < n -> 0 <= i < 13.
Proof. intros; lia. Qed.

Lemma inner_read_write_bounds : forall n i j,
  1 <= n <= 13 -> 1 <= i < n -> 0 <= j < i ->
  0 <= j < 13 /\ 0 <= j+1 < 13.
Proof. intros; lia. Qed.

Lemma insertion_write_bounds : forall n i j,
  1 <= n <= 13 -> 1 <= i < n -> -1 <= j < i -> 0 <= j+1 < 13.
Proof. intros; lia. Qed.

Lemma outer_variant_decreases : forall n i,
  0 <= i < n -> (Z.to_nat (n-(i+1)) < Z.to_nat (n-i))%nat.
Proof. intros; apply Z2Nat.inj_lt; lia. Qed.

Lemma inner_variant_decreases : forall j,
  0 <= j -> (Z.to_nat j < Z.to_nat (j+1))%nat.
Proof. intros; apply Z2Nat.inj_lt; lia. Qed.

Lemma middle_index_bounds : forall n,
  1 <= n <= 13 -> 0 <= n/2 < 13.
Proof.
 intros n H. pose proof (Z.div_mod n 2 ltac:(lia)).
 pose proof (Z.mod_pos_bound n 2 ltac:(lia)). lia.
Qed.

Lemma even_middle_indices_bounds : forall n,
  1 <= n <= 13 -> n mod 2 = 0 -> 0 <= n/2-1 < 13 /\ 0 <= n/2 < 13.
Proof.
 intros n H EVEN. pose proof (Z.div_mod n 2 ltac:(lia)).
 rewrite EVEN in H0. lia.
Qed.
Print Assumptions filter_layout.
Print Assumptions copy_regions_disjoint.
Print Assumptions outer_variant_decreases.
Print Assumptions inner_variant_decreases.
