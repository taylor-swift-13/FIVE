From Stdlib Require Import Reals ZArith Lia Psatz.
Require Import PidTotalTiltSupport.TotalTiltGeometry.
Open Scope Z_scope.

(* Unbounded-integer reference policy. Quotient truncates toward zero.
   A machine implementation must separately establish intermediate-width safety. *)
Definition l1_denominator (budget x y : Z) : Z :=
  Z.max budget (Z.abs x + Z.abs y).
Definition l1_limit (budget x y : Z) : Z * Z :=
  let d := l1_denominator budget x y in
  (Z.quot (x * budget) d, Z.quot (y * budget) d).

Lemma l1_denominator_bounds budget x y :
  0 < budget ->
  0 < l1_denominator budget x y /\
  budget <= l1_denominator budget x y /\
  Z.abs x + Z.abs y <= l1_denominator budget x y.
Proof.
  unfold l1_denominator. intros Hb.
  pose proof (Z.le_max_l budget (Z.abs x + Z.abs y)).
  pose proof (Z.le_max_r budget (Z.abs x + Z.abs y)). lia.
Qed.

Lemma abs_scaled_quot budget d x :
  0 <= budget -> 0 < d ->
  Z.abs (Z.quot (x*budget) d) = Z.quot (Z.abs x * budget) d.
Proof.
  intros Hb Hd.
  rewrite <- (Z.quot_abs (x*budget) d ltac:(lia)).
  rewrite Z.abs_mul, (Z.abs_eq budget Hb), (Z.abs_eq d ltac:(lia)).
  reflexivity.
Qed.

Theorem l1_limit_envelope budget x y :
  0 < budget ->
  Z.abs (fst (l1_limit budget x y)) +
  Z.abs (snd (l1_limit budget x y)) <= budget.
Proof.
  intros Hb.
  destruct (l1_denominator_bounds budget x y Hb) as [Hd [Hbd Hsd]].
  unfold l1_limit; cbn [fst snd].
  rewrite !abs_scaled_quot by lia.
  pose proof (Z.abs_nonneg x) as Hx.
  pose proof (Z.abs_nonneg y) as Hy.
  pose proof (Z.mul_quot_le (Z.abs x * budget)
    (l1_denominator budget x y) ltac:(nia) ltac:(lia)) as Hqx.
  pose proof (Z.mul_quot_le (Z.abs y * budget)
    (l1_denominator budget x y) ltac:(nia) ltac:(lia)) as Hqy.
  nia.
Qed.

Theorem l1_limit_preserves_in_envelope budget x y :
  0 < budget -> Z.abs x + Z.abs y <= budget ->
  l1_limit budget x y = (x,y).
Proof.
  intros Hb Hs. unfold l1_limit, l1_denominator.
  rewrite Z.max_l by lia. rewrite !Z.quot_mul by lia. reflexivity.
Qed.

Theorem l1_limit_never_increases_axis budget x y :
  0 < budget ->
  Z.abs (fst (l1_limit budget x y)) <= Z.abs x /\
  Z.abs (snd (l1_limit budget x y)) <= Z.abs y.
Proof.
  intros Hb.
  destruct (l1_denominator_bounds budget x y Hb) as [Hd [Hbd Hsd]].
  unfold l1_limit; cbn [fst snd].
  rewrite !abs_scaled_quot by lia.
  pose proof (Z.abs_nonneg x). pose proof (Z.abs_nonneg y).
  split; apply Z.quot_le_upper_bound; nia.
Qed.

Open Scope R_scope.
Lemma angle_of_code_abs i :
  Rabs (angle_of_code i) = IZR (Z.abs i) / 4096.
Proof.
  unfold angle_of_code, Rdiv. rewrite Rabs_mult, Rabs_inv, <- abs_IZR.
  replace (Rabs 4096) with 4096 by (symmetry; apply Rabs_pos_eq; lra).
  reflexivity.
Qed.

Theorem l1_limit_total_tilt budget x y :
  (0 < budget)%Z ->
  0 <= IZR budget / 4096 <= PI ->
  total_tilt (angle_of_code (fst (l1_limit budget x y)))
             (angle_of_code (snd (l1_limit budget x y))) <= IZR budget / 4096.
Proof.
  intros Hb Ha. apply symbolic_sufficient_l1_bound; [exact Ha|].
  rewrite !angle_of_code_abs.
  pose proof (l1_limit_envelope budget x y Hb) as Henv.
  apply IZR_le in Henv. rewrite plus_IZR in Henv. lra.
Qed.

Lemma q12_budget_3216_below_pi4 : 3216/4096 < PI/4.
Proof.
  assert (Hsmall: 7072/10000 < cos (3216/4096)).
  { destruct (pre_cos_bound (3216/4096) 1 ltac:(lra) ltac:(lra)) as [H _].
    unfold cos_approx, cos_term in H; simpl in H. nra. }
  assert (Hcos: 0 < cos (3216/2048)).
  { replace (3216/2048) with (2*(3216/4096)) by field.
    rewrite cos_2a_cos. nra. }
  pose proof (PI2_lower_bound (3216/2048) ltac:(lra) Hcos).
  lra.
Qed.

Definition reference_limit_45 (x y : Z) : Z * Z := l1_limit 3216 x y.

Theorem reference_limit_45_safe x y :
  total_tilt (angle_of_code (fst (reference_limit_45 x y)))
             (angle_of_code (snd (reference_limit_45 x y))) <= PI/4.
Proof.
  unfold reference_limit_45.
  pose proof (q12_budget_3216_below_pi4) as Hb.
  pose proof PI_RGT_0 as Hpi.
  pose proof (l1_limit_total_tilt 3216 x y ltac:(lia) ltac:(cbn; lra)) as H.
  change (total_tilt (angle_of_code (fst (l1_limit 3216 x y)))
                    (angle_of_code (snd (l1_limit 3216 x y))) <= 3216/4096) in H.
  lra.
Qed.

Theorem reference_limit_45_preserves_in_envelope x y :
  (Z.abs x + Z.abs y <= 3216)%Z -> reference_limit_45 x y = (x,y).
Proof.
  intros H. apply l1_limit_preserves_in_envelope; lia.
Qed.

Theorem reference_limit_45_witness :
  reference_limit_45 2858 (-2858) = (1608,-1608)%Z.
Proof. vm_compute. reflexivity. Qed.

Theorem l1_limit_sign_preserving budget x y :
  (0 < budget)%Z ->
  ((0 <= x)%Z -> (0 <= fst (l1_limit budget x y))%Z) /\
  ((x <= 0)%Z -> (fst (l1_limit budget x y) <= 0)%Z) /\
  ((0 <= y)%Z -> (0 <= snd (l1_limit budget x y))%Z) /\
  ((y <= 0)%Z -> (snd (l1_limit budget x y) <= 0)%Z).
Proof.
  intros Hb.
  destruct (l1_denominator_bounds budget x y Hb) as [Hd [Hbd Hsd]].
  unfold l1_limit; cbn [fst snd].
  repeat split; intros Hsign.
  - apply Z.quot_pos; nia.
  - pose proof (Z.quot_le_mono (x*budget) 0 (l1_denominator budget x y)
        Hd ltac:(nia)) as H.
    rewrite Z.quot_0_l in H by lia. exact H.
  - apply Z.quot_pos; nia.
  - pose proof (Z.quot_le_mono (y*budget) 0 (l1_denominator budget x y)
        Hd ltac:(nia)) as H.
    rewrite Z.quot_0_l in H by lia. exact H.
Qed.

Theorem reference_limit_45_actual_witness :
  reference_limit_45 2857 (-2858) = (1607,-1608)%Z.
Proof. vm_compute. reflexivity. Qed.
