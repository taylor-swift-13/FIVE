From Stdlib Require Import Reals Psatz Lra ZArith.
Open Scope R_scope.

(* The body z axis has vertical component cos(phi)*cos(theta) in ZYX Euler
   coordinates. This is independent of yaw; total_tilt is its physical angle. *)
Definition vertical_cosine (phi theta : R) : R := cos phi * cos theta.
Definition total_tilt (phi theta : R) : R := acos (vertical_cosine phi theta).
Definition angle_of_code (i : Z) : R := IZR i / 4096.

Lemma vertical_cosine_range phi theta : -1 <= vertical_cosine phi theta <= 1.
Proof.
  unfold vertical_cosine. pose proof (COS_bound phi). pose proof (COS_bound theta).
  nra.
Qed.

Lemma total_tilt_cosine phi theta : cos (total_tilt phi theta) = vertical_cosine phi theta.
Proof. unfold total_tilt. apply cos_acos, vertical_cosine_range. Qed.

Theorem total_tilt_limit_iff phi theta alpha :
  0 <= alpha <= PI ->
  (total_tilt phi theta <= alpha <-> cos alpha <= vertical_cosine phi theta).
Proof.
  intros Ha. pose proof (acos_bound (vertical_cosine phi theta)) as Ht.
  split; intro H.
  - rewrite <- total_tilt_cosine. apply cos_decr_1; unfold total_tilt in *; lra.
  - apply (cos_decr_0 alpha (total_tilt phi theta)); try (unfold total_tilt in *; lra).
    rewrite total_tilt_cosine. exact H.
Qed.

Lemma cos_quadratic_lower x :
  - PI / 2 <= x <= PI / 2 -> 1 - x*x/2 <= cos x.
Proof.
  intros Hx. pose proof (cos_bound x 0 (proj1 Hx) (proj2 Hx)) as H.
  unfold cos_approx, cos_term in H; simpl in H.
  destruct H as [H _]. nra.
Qed.

Theorem symbolic_sufficient_axis_bound phi theta b alpha :
  0 <= alpha <= PI -> 0 <= b -> b <= PI/2 ->
  b*b <= 1 - cos alpha ->
  -b <= phi <= b -> -b <= theta <= b ->
  total_tilt phi theta <= alpha.
Proof.
  intros Ha Hb Hbpi Hcap Hp Hq.
  apply (proj2 (total_tilt_limit_iff phi theta alpha Ha)).
  pose proof (cos_quadratic_lower phi ltac:(lra)) as HpL.
  pose proof (cos_quadratic_lower theta ltac:(lra)) as HqL.
  pose proof (cos_ge_0 phi ltac:(lra) ltac:(lra)) as Hp0.
  pose proof (cos_ge_0 theta ltac:(lra) ltac:(lra)) as Hq0.
  pose proof (COS_bound alpha) as Hcos.
  assert (Hpp:phi*phi <= b*b) by nra.
  assert (Hqq:theta*theta <= b*b) by nra.
  unfold vertical_cosine.
  assert (Hlow: 1-b*b/2 <= cos phi /\ 1-b*b/2 <= cos theta) by (split;nra).
  assert (Hbase:0 <= 1-b*b/2) by nra.
  destruct Hlow. nra.
Qed.

Lemma cos_abs x : cos (Rabs x) = cos x.
Proof.
  unfold Rabs; destruct (Rcase_abs x); [apply cos_neg|reflexivity].
Qed.

Theorem symbolic_sufficient_l1_bound phi theta alpha :
  0 <= alpha <= PI ->
  Rabs phi + Rabs theta <= alpha ->
  total_tilt phi theta <= alpha.
Proof.
  intros Ha Hsum.
  apply (proj2 (total_tilt_limit_iff phi theta alpha Ha)).
  pose proof (Rabs_pos phi) as Hp. pose proof (Rabs_pos theta) as Hq.
  assert (Hs: 0 <= Rabs phi + Rabs theta <= PI) by lra.
  pose proof (cos_decr_1 (Rabs phi + Rabs theta) alpha
     ltac:(lra) ltac:(lra) ltac:(lra) ltac:(lra) Hsum) as Hmono.
  pose proof (sin_ge_0 (Rabs phi) ltac:(lra) ltac:(lra)) as Hsp.
  pose proof (sin_ge_0 (Rabs theta) ltac:(lra) ltac:(lra)) as Hsq.
  rewrite cos_plus, !cos_abs in Hmono.
  unfold vertical_cosine. nra.
Qed.

Lemma witness_cos_small : 0 <= cos (angle_of_code 2858) < 4/5.
Proof.
  unfold angle_of_code. cbn [IZR].
  pose proof PI2_1 as Hpi.
  pose proof (cos_bound (2858/4096) 0 ltac:(lra) ltac:(lra)) as H.
  pose proof (cos_ge_0 (2858/4096) ltac:(lra) ltac:(lra)) as H0.
  unfold cos_approx, cos_term in H; simpl in H.
  split; [exact H0|]. destruct H as [_ H]. nra.
Qed.

Theorem symmetric_2858_codes_exceed_45 :
  PI / 4 < total_tilt (angle_of_code 2858) (angle_of_code (-2858)).
Proof.
  pose proof witness_cos_small as Hc.
  assert (He:angle_of_code (-2858) = -angle_of_code 2858) by (unfold angle_of_code; change (-2858/4096 = -(2858/4096)); field).
  assert (Hprod:vertical_cosine (angle_of_code 2858) (angle_of_code (-2858)) < 16/25).
  { unfold vertical_cosine. rewrite He, cos_neg. nra. }
  assert (Hcos45: 16/25 < cos (PI/4)).
  { rewrite cos_PI4. pose proof (sqrt_pos 2). pose proof (sqrt_def 2 ltac:(lra)).
    apply (Rmult_lt_reg_r (sqrt 2)); [nra|].
    replace (1 / sqrt 2 * sqrt 2) with 1 by (field; nra). nra. }
  pose proof (acos_bound (vertical_cosine (angle_of_code 2858) (angle_of_code (-2858)))) as Ht.
  apply (cos_decreasing_0 (total_tilt (angle_of_code 2858) (angle_of_code (-2858))) (PI/4));
    try (unfold total_tilt in *;pose proof PI_RGT_0;lra).
  rewrite total_tilt_cosine. lra.
Qed.

Lemma witness_cos_small_2857 : 0 <= cos (angle_of_code 2857) < 4/5.
Proof.
  unfold angle_of_code. cbn [IZR].
  pose proof PI2_1 as Hpi.
  pose proof (cos_bound (2857/4096) 0 ltac:(lra) ltac:(lra)) as H.
  pose proof (cos_ge_0 (2857/4096) ltac:(lra) ltac:(lra)) as H0.
  unfold cos_approx, cos_term in H; simpl in H.
  split; [exact H0|]. destruct H as [_ H]. nra.
Qed.

(* The unchanged integer LUT rotation at yaw zero uses cos(0)=16383:
   positive roll 2858 becomes 2857; negative pitch remains -2858. *)
Theorem actual_euler_codes_exceed_45 :
  PI / 4 < total_tilt (angle_of_code 2857) (angle_of_code (-2858)).
Proof.
  pose proof witness_cos_small as Hc2.
  pose proof witness_cos_small_2857 as Hc1.
  assert (He:angle_of_code (-2858) = -angle_of_code 2858) by
    (unfold angle_of_code; change (-2858/4096 = -(2858/4096)); field).
  assert (Hprod:vertical_cosine (angle_of_code 2857) (angle_of_code (-2858)) < 16/25).
  { unfold vertical_cosine. rewrite He, cos_neg. nra. }
  assert (Hcos45: 16/25 < cos (PI/4)).
  { rewrite cos_PI4. pose proof (sqrt_pos 2). pose proof (sqrt_def 2 ltac:(lra)).
    apply (Rmult_lt_reg_r (sqrt 2)); [nra|].
    replace (1 / sqrt 2 * sqrt 2) with 1 by (field; nra). nra. }
  pose proof (acos_bound (vertical_cosine (angle_of_code 2857) (angle_of_code (-2858)))) as Ht.
  apply (cos_decreasing_0 (total_tilt (angle_of_code 2857) (angle_of_code (-2858))) (PI/4));
    try (unfold total_tilt in *;pose proof PI_RGT_0;lra).
  rewrite total_tilt_cosine. lra.
Qed.
