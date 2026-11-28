From Stdlib Require Import Reals ZArith Lia Lra Psatz.
From compcert Require Import Integers Floats.
From FivePIDSupport Require Import Contract FloatClass Constrain Roundoff.
From FivePIDReal Require Import Spec.
Open Scope R_scope.
Lemma unit_roundoff_positive:0<=u /\0<=eta /\eta<=u.
Proof. rewrite u_value,eta_value;repeat split;lra. Qed.
Lemma abs_add_error:forall a b c d A B,
 Rabs(a-c)<=A->Rabs(b-d)<=B->Rabs((a+b)-(c+d))<=A+B.
Proof. intros;replace((a+b)-(c+d))with((a-c)+(b-d))by ring;eapply Rle_trans;[apply Rabs_triang|lra]. Qed.
Lemma abs_trans_error:forall a b c A B,
 Rabs(a-b)<=A->Rabs(b-c)<=B->Rabs(a-c)<=A+B.
Proof. intros;replace(a-c)with((a-b)+(b-c))by ring;eapply Rle_trans;[apply Rabs_triang|lra]. Qed.
Lemma abs_scale_error:forall k x y K E,
 Rabs k<=K->Rabs(x-y)<=E->Rabs(k*x-k*y)<=K*E.
Proof. intros;replace(k*x-k*y)with(k*(x-y))by ring;rewrite Rabs_mult;pose proof(Rabs_pos k);pose proof(Rabs_pos(x-y));nra. Qed.
Lemma add_round_error:forall x y A B,Bounded x A->Bounded y B->A+B<=1048576->
 Rabs(real32(Float32.add x y)-(real32 x+real32 y))<=u*(A+B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE.
 pose proof(abs_pair _ _ _ _ BX BY)as RANGE.
 destruct(add_finite_real x y FX FY ltac:(lra))as[F E];rewrite E.
 eapply Rle_trans;[apply RN_error|];destruct unit_roundoff_positive as[U _];nra.
Qed.
Lemma sub_round_error:forall x y A B,Bounded x A->Bounded y B->A+B<=1048576->
 Rabs(real32(Float32.sub x y)-(real32 x-real32 y))<=u*(A+B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE.
 pose proof(abs_diff _ _ _ _ BX BY)as RANGE.
 destruct(sub_finite_real x y FX FY ltac:(lra))as[F E];rewrite E.
 eapply Rle_trans;[apply RN_error|];destruct unit_roundoff_positive as[U _];nra.
Qed.
Lemma mul_round_error:forall x y A B,Bounded x A->Bounded y B->A*B<=1048576->
 Rabs(real32(Float32.mul x y)-(real32 x*real32 y))<=u*(A*B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE.
 assert(RANGE:Rabs(real32 x*real32 y)<=A*B).
 { rewrite Rabs_mult;pose proof(Rabs_pos(real32 x));pose proof(Rabs_pos(real32 y));nra. }
 destruct(mul_finite_real x y FX FY ltac:(lra))as[F E];rewrite E.
 eapply Rle_trans;[apply RN_error|];destruct unit_roundoff_positive as[U _];nra.
Qed.
Lemma div_h_round_error:forall x,Bounded x 32->
 Rabs(real32(Float32.div x h)-real32 x/real32 h)<=4096*u+eta.
Proof.
 intros x[FX BX].
 assert(RANGE:Rabs(real32 x/real32 h)<=4096).
 { rewrite h_real;unfold Rdiv;rewrite Rabs_mult;replace(/ /128)with 128 by field;rewrite(Rabs_pos_eq 128)by lra;lra. }
 destruct(div_finite_real x h FX h_finite ltac:(rewrite h_real;lra)ltac:(lra))as[F E];rewrite E.
 eapply Rle_trans;[apply RN_error|];destruct unit_roundoff_positive as[U _];nra.
Qed.
Lemma C_positive:forall L x,0<L->C L x=Rmax(-L)(Rmin L x).
Proof. intros;unfold C;destruct(Req_EM_T L 0);[lra|reflexivity]. Qed.
Lemma C_range:forall L x,0<L->Rabs(C L x)<=L.
Proof. intros;rewrite C_positive by lra;apply Rabs_le;split;[apply Rmax_l|apply Rmax_lub;[lra|apply Rmin_l]]. Qed.
Lemma abs_bounds:forall x M,Rabs x<=M->-M<=x<=M.
Proof. intros x M H;destruct(Rcase_abs x);[rewrite Rabs_left in H by lra|rewrite Rabs_right in H by lra];split;lra. Qed.
Lemma C_fixed:forall L x,0<L->Rabs x<=L->C L x=x.
Proof. intros L x POS B;apply abs_bounds in B;rewrite C_positive by lra;rewrite Rmin_right by lra;apply Rmax_right;lra. Qed.
Lemma C_lipschitz:forall L x y,0<L->Rabs(C L x-C L y)<=Rabs(x-y).
Proof.
 intros L x y POS;rewrite !C_positive by lra.
 pose proof(abs_bounds(x-y)(Rabs(x-y))(Rle_refl _));pose proof(Rabs_pos(x-y)).
 unfold Rmin,Rmax;repeat destruct Rle_dec;apply Rabs_le;split;lra.
Qed.
Lemma clip_real:forall L x A,finite32 x->finite32 L->real32 L=A->0<A->real32(clip32 L x)=C A(real32 x).
Proof.
 intros L x A FX FL LA POS.
 rewrite <-(constrain_clip_exact x L FX FL(neg_finite L FL)ltac:(lra)(neg_real L)).
 rewrite constrained_real by auto using neg_finite;rewrite neg_real,LA,C_positive by lra.
 unfold Rmin,Rmax;repeat destruct Rle_dec;lra.
Qed.
