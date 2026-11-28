From Stdlib Require Import ZArith Lia.
From compcert Require Import Coqlib Integers Values Ctypes Cop Csyntaxdefs.
Open Scope Z_scope.
Definition command_bound(z:Z):Prop := -2858<=z<=2858.
Definition roll_z(y:Z):Z := (16383*y)/16384.
Definition pitch_z(x:Z):Z := (-(16383*x))/16384.
Definition roll_bits(y:Z):int := Int.shr(Int.mul(Int.repr 16383)(Int.repr y))(Int.repr 14).
Definition pitch_bits(x:Z):int := Int.shr(Int.neg(Int.mul(Int.repr 16383)(Int.repr x)))(Int.repr 14).
Definition in_i32(z:Z):Prop := Int.min_signed<=z<=Int.max_signed.
Lemma bounded_i32 z : command_bound z -> in_i32 z.
Proof. unfold command_bound,in_i32;change(-2858<=z<=2858 -> -2147483648<=z<=2147483647);lia. Qed.
Lemma product_bound z : command_bound z -> -46822614<=16383*z<=46822614.
Proof. unfold command_bound;lia. Qed.
Lemma product_i32 z : command_bound z -> in_i32(16383*z) /\in_i32(-(16383*z)).
Proof. intros B;pose proof(product_bound z B);unfold in_i32;change(-2147483648<=16383*z<=2147483647 /\ -2147483648<= -(16383*z)<=2147483647);lia. Qed.
Lemma floor_bounded n : -46822614<=n<=46822614 -> command_bound(n/16384).
Proof.
 intros B;unfold command_bound;split.
 - apply Z.div_le_lower_bound;lia.
 - apply Z.div_le_upper_bound;lia.
Qed.
Lemma roll_bounded y : command_bound y -> command_bound(roll_z y).
Proof. intros B;apply floor_bounded;apply product_bound;exact B. Qed.
Lemma pitch_bounded x : command_bound x -> command_bound(pitch_z x).
Proof. intros B;apply floor_bounded;pose proof(product_bound x B);lia. Qed.
Lemma mul_bits z : command_bound z -> Int.mul(Int.repr 16383)(Int.repr z)=Int.repr(16383*z).
Proof.
 intros B;rewrite Int.mul_signed.
 rewrite (Int.signed_repr 16383)by(change(-2147483648<=16383<=2147483647);lia).
 rewrite Int.signed_repr by(apply bounded_i32;exact B);reflexivity.
Qed.
Lemma roll_bits_exact y : command_bound y -> roll_bits y=Int.repr(roll_z y).
Proof.
 intros B;unfold roll_bits,roll_z;rewrite mul_bits by exact B.
 rewrite Int.shr_div_two_p.
 rewrite Int.signed_repr by(exact(proj1(product_i32 y B))).
 change(Int.repr(16383*y/16384)=Int.repr(16383*y/16384));reflexivity.
Qed.
Lemma pitch_bits_exact x : command_bound x -> pitch_bits x=Int.repr(pitch_z x).
Proof.
 intros B;unfold pitch_bits,pitch_z;rewrite mul_bits by exact B;rewrite Int.neg_repr.
 rewrite Int.shr_div_two_p.
 rewrite Int.signed_repr by(exact(proj2(product_i32 x B))).
 change(Int.repr(-(16383*x)/16384)=Int.repr(-(16383*x)/16384));reflexivity.
Qed.
Lemma roll_bits_signed y : command_bound y -> Int.signed(roll_bits y)=roll_z y.
Proof. intros B;rewrite roll_bits_exact by exact B;apply Int.signed_repr;apply bounded_i32;apply roll_bounded;exact B. Qed.
Lemma pitch_bits_signed x : command_bound x -> Int.signed(pitch_bits x)=pitch_z x.
Proof. intros B;rewrite pitch_bits_exact by exact B;apply Int.signed_repr;apply bounded_i32;apply pitch_bounded;exact B. Qed.
Record RotationOverflowGuards(x y:Z):Prop:={
 rotate_neg_s : in_i32(-0);
 rotate_neg_s_times_x : in_i32((-0)*x);
 rotate_c_times_y : in_i32(16383*y);
 rotate_roll_sum : in_i32((-0)*x+16383*y);
 rotate_c_times_x : in_i32(16383*x);
 rotate_s_times_y : in_i32(0*y);
 rotate_pitch_sum : in_i32(16383*x+0*y);
 rotate_pitch_neg : in_i32(-(16383*x+0*y))
}.
Theorem rotation_overflow_guards x y : command_bound x ->command_bound y ->RotationOverflowGuards x y.
Proof.
 intros X Y;pose proof(product_i32 x X);pose proof(product_i32 y Y).
 constructor;unfold in_i32 in *;change Int.min_signed with(-2147483648)in *;change Int.max_signed with 2147483647 in *;lia.
Qed.
Theorem original_main_overflow_guards x y : command_bound x ->command_bound y ->
 in_i32(16383*y) /\ in_i32(16383*x) /\in_i32(-(16383*x)).
Proof. intros X Y;pose proof(product_i32 x X);pose proof(product_i32 y Y);tauto. Qed.
Theorem original_concrete_witness : roll_bits 2858=Int.repr 2857 /\pitch_bits 2858=Int.repr(-2858).
Proof. vm_compute;split;reflexivity. Qed.
Print Assumptions roll_bits_exact.
Print Assumptions pitch_bits_exact.
Print Assumptions rotation_overflow_guards.
Print Assumptions original_main_overflow_guards.
