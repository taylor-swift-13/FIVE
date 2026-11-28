From Stdlib Require Import ZArith List Reals Psatz Lia Bool.
From compcert Require Import Integers Floats IEEE754_extra.
From Flocq Require Import Core BinarySingleNaN Binary.
Import ListNotations.
Open Scope Z_scope.
Local Transparent Float32.add Float32.of_int Float32.of_intu Float32.div Float32.to_int.

Definition sample_bound (x : int) : Prop := -32768 <= Int.signed x <= 32768.
Fixpoint sample_sum (xs : list int) : Z :=
  match xs with [] => 0 | x :: tl => Int.signed x + sample_sum tl end.
Fixpoint accum_from (a : float32) (xs : list int) : float32 :=
  match xs with [] => a | x :: tl => accum_from (Float32.add a (Float32.of_int x)) tl end.
Definition accum (xs : list int) : float32 := accum_from Float32.zero xs.
Definition exact_int (z : Z) : float32 := BofZ 24 128 eq_refl eq_refl z.

Lemma sample_sum_bound : forall xs, Forall sample_bound xs ->
  - Z.of_nat (length xs) * 32768 <= sample_sum xs <= Z.of_nat (length xs) * 32768.
Proof.
  intros xs HX. induction HX as [|x xs Hx HX IH].
  - simpl. lia.
  - change (- Z.of_nat (S (length xs)) * 32768 <= Int.signed x + sample_sum xs <= Z.of_nat (S (length xs)) * 32768).
    rewrite Nat2Z.inj_succ. unfold sample_bound in Hx. lia.
Qed.

Lemma accum_from_app : forall xs ys a,
  accum_from a (xs ++ ys) = accum_from (accum_from a xs) ys.
Proof. induction xs; simpl; intros; auto. Qed.
Lemma accum_add : forall xs x,
  accum (xs ++ [x]) = Float32.add (accum xs) (Float32.of_int x).
Proof. intros. unfold accum. rewrite accum_from_app. reflexivity. Qed.

Lemma representable_small : forall z, -16777216 <= z <= 16777216 ->
  integer_representable 24 128 z.
Proof. intros. apply (IEEE754_extra.integer_representable_n 24 128 eq_refl eq_refl); exact H. Qed.

Lemma accum_from_exact : forall xs z, Forall sample_bound xs ->
  Z.abs z + Z.of_nat (length xs) * 32768 <= 16777216 ->
  accum_from (exact_int z) xs = exact_int (z + sample_sum xs).
Proof.
  intros xs. induction xs as [|x xs IH]; intros z HX HB.
  - simpl. now rewrite Z.add_0_r.
  - inversion HX as [|? ? Hx Hxs]; subst.
    change (Z.abs z + Z.of_nat (S (length xs)) * 32768 <= 16777216) in HB.
    change (accum_from (Float32.add (exact_int z) (Float32.of_int x)) xs = exact_int (z + (Int.signed x + sample_sum xs))).
    rewrite Nat2Z.inj_succ in HB.
    assert (Hz : -16777216 <= z <= 16777216).
    { assert (AZ : Z.abs z <= 16777216) by (pose proof (Nat2Z.is_nonneg (length xs)); lia).
      now apply Z.abs_le in AZ. }
    assert (Hxsmall : -16777216 <= Int.signed x <= 16777216).
    { unfold sample_bound in Hx. lia. }
    unfold exact_int, Float32.add, Float32.of_int.
    rewrite BofZ_plus by (apply representable_small; assumption).
    fold (exact_int (z + Int.signed x)).
    rewrite IH.
    + replace (z + (Int.signed x + sample_sum xs)) with ((z + Int.signed x) + sample_sum xs) by lia. reflexivity.
    + exact Hxs.
    + eapply Z.le_trans.
      * apply Z.add_le_mono_r. apply Z.abs_triangle.
      * assert (Z.abs (Int.signed x) <= 32768) by (apply Z.abs_le; exact Hx). lia.
Qed.

Theorem accum_exact : forall xs, Forall sample_bound xs ->
  Z.of_nat (length xs) <= 256 -> accum xs = exact_int (sample_sum xs).
Proof.
  intros xs HX HN. unfold accum.
  change (accum_from (exact_int 0) xs = exact_int (sample_sum xs)).
  rewrite accum_from_exact; try assumption.
  - reflexivity.
  - simpl. lia.
Qed.

Lemma sample_bound_firstn : forall k xs, Forall sample_bound xs -> Forall sample_bound (firstn k xs).
Proof.
  induction k; intros xs HX; destruct xs; simpl; try constructor.
  - inversion HX; auto.
  - apply IHk. inversion HX; auto.
Qed.

Theorem accum_prefix_exact : forall xs k, Forall sample_bound xs ->
  Z.of_nat (length xs) <= 256 ->
  accum (firstn k xs) = exact_int (sample_sum (firstn k xs)).
Proof.
  intros xs k HX HN. apply accum_exact.
  - apply sample_bound_firstn. exact HX.
  - rewrite length_firstn. pose proof (Nat.le_min_r k (length xs)). lia.
Qed.

Lemma exact_int_correct : forall z, -16777216 <= z <= 16777216 ->
  B2R 24 128 (exact_int z) = IZR z /\ is_finite 24 128 (exact_int z) = true.
Proof.
  intros z Hz. unfold exact_int.
  destruct (BofZ_exact 24 128 eq_refl eq_refl z Hz) as [A [B C]]. auto.
Qed.

Lemma rounded_small : forall r, (-16777216 <= r <= 16777216)%R ->
  (-16777216 <= round radix2 (SpecFloat.fexp 24 128) (round_mode mode_NE) r <= 16777216)%R.
Proof.
  intros r Hr.
  assert (GL : generic_format radix2 (SpecFloat.fexp 24 128) (IZR (-16777216))).
  { apply (proj2 (representable_small (-16777216) ltac:(lia))). }
  assert (GU : generic_format radix2 (SpecFloat.fexp 24 128) (IZR 16777216)).
  { apply (proj2 (representable_small 16777216 ltac:(lia))). }
  split.
  - change (IZR (-16777216) <= round radix2 (SpecFloat.fexp 24 128) (round_mode mode_NE) r)%R.
    apply round_ge_generic; auto with typeclass_instances.
    + change (Valid_exp (FLT_exp (SpecFloat.emin 24 128) 24)). apply FLT_exp_valid. reflexivity.
    + exact (proj1 Hr).
  - change (round radix2 (SpecFloat.fexp 24 128) (round_mode mode_NE) r <= IZR 16777216)%R.
    apply round_le_generic; auto with typeclass_instances.
    + change (Valid_exp (FLT_exp (SpecFloat.emin 24 128) 24)). apply FLT_exp_valid. reflexivity.
    + exact (proj2 Hr).
Qed.

Theorem div_exact_int_finite : forall z n,
  -16777216 <= z <= 16777216 -> 1 <= n <= 256 ->
  is_finite 24 128 (Float32.div (exact_int z) (Float32.of_intu (Int.repr n))) = true /\
  (-16777216 <= B2R 24 128 (Float32.div (exact_int z) (Float32.of_intu (Int.repr n))) <= 16777216)%R.
Proof.
  intros z n Hz Hn.
  assert (Hnu : 0 <= n <= Int.max_unsigned) by (unfold Int.max_unsigned, Int.modulus, Int.wordsize; simpl; lia).
  assert (EN : Float32.of_intu (Int.repr n) = exact_int n).
  { unfold Float32.of_intu, exact_int. now rewrite Int.unsigned_repr. }
  rewrite EN.
  destruct (exact_int_correct z Hz) as [Zval Zfin].
  destruct (exact_int_correct n ltac:(lia)) as [Nval Nfin].
  assert (NP : (0 < IZR n)%R) by (apply IZR_lt; lia).
  assert (NI : (1 <= IZR n)%R) by (apply IZR_le; lia).
  assert (ZR : (-16777216 <= IZR z <= 16777216)%R).
  { split.
    - change (IZR (-16777216) <= IZR z)%R. apply IZR_le; lia.
    - change (IZR z <= IZR 16777216)%R. apply IZR_le; lia. }
  assert (QR : (-16777216 <= IZR z / IZR n <= 16777216)%R).
  { split.
    - apply (Rmult_le_reg_r (IZR n)); [exact NP|].
      replace (IZR z / IZR n * IZR n)%R with (IZR z) by (field; lra). nra.
    - apply (Rmult_le_reg_r (IZR n)); [exact NP|].
      replace (IZR z / IZR n * IZR n)%R with (IZR z) by (field; lra). nra. }
  pose proof (rounded_small (IZR z / IZR n) QR) as RB.
  pose proof (Bdiv_correct 24 128 eq_refl eq_refl Float32.binop_nan mode_NE
      (exact_int z) (exact_int n) ltac:(rewrite Nval; lra)) as DC.
  rewrite Zval, Nval in DC.
  rewrite Rlt_bool_true in DC.
  - destruct DC as [DV [DF DS]]. unfold Float32.div. split.
    + exact (eq_trans DF Zfin).
    + exact (eq_ind_r (fun v : R => (-16777216 <= v <= 16777216)%R) RB DV).
  - apply Rle_lt_trans with 16777216%R.
    + apply Rabs_le. exact RB.
    + change (IZR 16777216 < IZR (2^128))%R. apply IZR_lt. vm_compute. reflexivity.
Qed.

Lemma finite_small_to_int : forall f, is_finite 24 128 f = true ->
  (-16777216 <= B2R 24 128 f <= 16777216)%R ->
  exists r, Float32.to_int f = Some r.
Proof.
  intros f HF HB.
  set (z := Ztrunc (B2R 24 128 f)).
  assert (ZB : -16777216 <= z <= 16777216).
  { unfold z. split.
    - rewrite <- (Ztrunc_IZR (-16777216)). apply Ztrunc_le. exact (proj1 HB).
    - rewrite <- (Ztrunc_IZR 16777216). apply Ztrunc_le. exact (proj2 HB). }
  exists (Int.repr z). unfold Float32.to_int.
  rewrite ZofB_range_correct, HF. fold z.
  assert (LO : (Int.min_signed <=? z) = true) by (apply Z.leb_le; unfold Int.min_signed, Int.half_modulus, Int.modulus, Int.wordsize; simpl; lia).
  assert (HI : (z <=? Int.max_signed) = true) by (apply Z.leb_le; unfold Int.max_signed, Int.half_modulus, Int.modulus, Int.wordsize; simpl; lia).
  now rewrite LO, HI.
Qed.

Theorem mean_cast_defined : forall xs n, 1 <= n <= 256 ->
  Z.of_nat (length xs) = n -> Forall sample_bound xs ->
  exists r, Float32.to_int (Float32.div (accum xs) (Float32.of_intu (Int.repr n))) = Some r.
Proof.
  intros xs n Hn Hlen HX. rewrite accum_exact by (try assumption; lia).
  apply finite_small_to_int.
  - apply div_exact_int_finite; [pose proof (sample_sum_bound xs HX); lia|exact Hn].
  - apply div_exact_int_finite; [pose proof (sample_sum_bound xs HX); lia|exact Hn].
Qed.
Print Assumptions accum_exact.
Print Assumptions accum_prefix_exact.
Print Assumptions mean_cast_defined.

