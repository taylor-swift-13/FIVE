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

Definition real_error(s:Snapshot)(y:float32):R:=real32(s 0%nat)-real32 y.
Definition real_derivative(s:Snapshot)(y:float32):R:= -(real32 y-real32(s 2%nat))/real32 h.
Definition real_components(s:Snapshot)(y:float32):R:=
 real32(s 5%nat)*real_error s y+real32(s 7%nat)*real_derivative s y+
 real32(s 6%nat)*real32(integral s y)+real32(s 8%nat)*real32(s 0%nat).
Lemma error_local:forall s y,Domain s y->
 Rabs(real32(error s y)-real_error s y)<=32*u+eta.
Proof. intros s y[DES[PRE[INT[G[L[U[H[F Y]]]]]]]];unfold error,real_error;eapply Rle_trans;[apply sub_round_error with(A:=16)(B:=16);eauto;lra|ring_simplify;lra]. Qed.
Lemma derivative_local:forall s y,Domain s y->
 Rabs(real32(derivative s y)-real_derivative s y)<=8192*u+129*eta.
Proof.
 intros s y DOM;pose proof(domain_numerical s y DOM)as N.
 destruct DOM as[DES[PRE[INT[G[L[U[H[F Y]]]]]]]].
 pose proof(sub_round_error y(s 2%nat)16 16 Y PRE ltac:(lra))as E.
 pose proof(div_h_round_error(delta s y)(num_delta _ _ N))as D.
 unfold derivative;fold(delta s y);rewrite H;unfold real_derivative.
 assert(DELTA:Rabs(real32(delta s y)-(-(real32 y-real32(s 2%nat))))<=32*u+eta).
 { unfold delta;rewrite neg_real;replace(-real32(Float32.sub y(s 2%nat)) - -(real32 y-real32(s 2%nat)))with(-(real32(Float32.sub y(s 2%nat))-(real32 y-real32(s 2%nat))))by ring;rewrite Rabs_Ropp;ring_simplify in E;exact E. }
 assert(SCALE:Rabs(real32(delta s y)/real32 h-(-(real32 y-real32(s 2%nat)))/real32 h)<=128*(32*u+eta)).
 { rewrite h_real;unfold Rdiv;replace(/ /128)with 128 by field;replace(real32(delta s y)*128- -(real32 y-real32(s 2%nat))*128)with(128*real32(delta s y)-128* (-(real32 y-real32(s 2%nat))))by ring;apply abs_scale_error;[rewrite Rabs_pos_eq;lra|exact DELTA]. }
 pose proof(abs_trans_error _ _ _ _ _ D SCALE)as B;nra.
Qed.
Lemma integral_local:forall s y,Domain s y->
 Rabs(real32(integral s y)-C 64(real32(s 3%nat)+real32 h*real_error s y))<=deltaI.
Proof.
 intros s y DOM;pose proof(domain_numerical s y DOM)as N;pose proof(error_local s y DOM)as ERR.
 destruct DOM as[DES[PRE[INT[G[L[U[H[F Y]]]]]]]].
 pose proof(mul_round_error(error s y)h 32(/128)(num_error _ _ N)bound_h ltac:(lra))as STEP.
 pose proof(add_round_error(s 3%nat)(integral_step s y)64(/4)INT(num_step _ _ N)ltac:(lra))as RAW.
 assert(SCALE:Rabs(real32(error s y)*real32 h-real32 h*real_error s y)<=(/128)*(32*u+eta)).
 { replace(real32(error s y)*real32 h-real32 h*real_error s y)with(real32 h*real32(error s y)-real32 h*real_error s y)by ring;apply abs_scale_error;[rewrite h_real,Rabs_pos_eq;lra|exact ERR]. }
 assert(SE:Rabs(real32(integral_step s y)-real32 h*real_error s y)<=(/2)*u+(129/128)*eta).
 { unfold integral_step;rewrite H;pose proof(abs_trans_error _ _ _ _ _ STEP SCALE);nra. }
 assert(RE:Rabs(real32(integral_raw s y)-(real32(s 3%nat)+real32 h*real_error s y))<=(259/4)*u+(257/128)*eta).
 { pose proof(abs_add_error(real32(s 3%nat))(real32(integral_step s y))(real32(s 3%nat))(real32 h*real_error s y)0 _ ltac:(rewrite Rminus_diag_eq,Rabs_R0;lra)SE)as A.
   pose proof(abs_trans_error _ _ _ _ _ RAW A);exact ltac:(unfold integral_raw;nra). }
 unfold integral;fold(integral_step s y);fold(integral_raw s y);rewrite L.
 rewrite clip_real with(A:=64)by(auto using li_finite,li_real;exact(proj1(num_rawI _ _ N))||lra).
 eapply Rle_trans;[apply C_lipschitz;lra|];eapply Rle_trans;[exact RE|].
 destruct unit_roundoff_positive as[UP[EP EU]];unfold deltaI;rewrite u_value in *;nra.
Qed.

Lemma rounded_sum_error:forall x y a b A B E F,
 Bounded x A->Bounded y B->A+B<=1048576->
 Rabs(real32 x-a)<=E->Rabs(real32 y-b)<=F->
 Rabs(real32(Float32.add x y)-(a+b))<=u*(A+B)+eta+E+F.
Proof.
 intros x y a b A B E F BX BY SAFE EX EY.
 pose proof(add_round_error x y A B BX BY SAFE)as ROUND.
 pose proof(abs_add_error _ _ _ _ _ _ EX EY)as ARG.
 pose proof(abs_trans_error _ _ _ _ _ ROUND ARG);lra.
Qed.
Lemma output_local:forall s y,Domain s y->
 Rabs(real32(output s y)-C 256(real_components s y))<=deltaU.
Proof.
 intros s y DOM;pose proof(domain_numerical s y DOM)as N.
 pose proof(error_local s y DOM)as ERR;pose proof(derivative_local s y DOM)as DER.
 destruct DOM as[DES[PRE[INT[G[L[U[H[F Y]]]]]]]].
 assert(KP:Bounded(s 5%nat)16)by(apply G;simpl;auto).
 assert(KI:Bounded(s 6%nat)16)by(apply G;simpl;auto).
 assert(KD:Bounded(s 7%nat)16)by(apply G;simpl;auto).
 assert(KFF:Bounded(s 8%nat)16)by(apply G;simpl;auto).
 assert(PE:Rabs(real32(outP s y)-real32(s 5%nat)*real_error s y)<=1024*u+17*eta).
 { pose proof(mul_round_error(s 5%nat)(error s y)16 32 KP(num_error _ _ N)ltac:(lra))as R.
   pose proof(abs_scale_error _ _ _ _ _ (proj2 KP) ERR)as A.
   pose proof(abs_trans_error _ _ _ _ _ R A);unfold outP;nra. }
 assert(DE:Rabs(real32(outD s y)-real32(s 7%nat)*real_derivative s y)<=196608*u+2065*eta).
 { pose proof(mul_round_error(s 7%nat)(derivative s y)16 4096 KD(num_derivative _ _ N)ltac:(lra))as R.
   pose proof(abs_scale_error _ _ _ _ _ (proj2 KD) DER)as A.
   pose proof(abs_trans_error _ _ _ _ _ R A);unfold outD;nra. }
 assert(IE:Rabs(real32(outI s y)-real32(s 6%nat)*real32(integral s y))<=1024*u+eta).
 { unfold outI;pose proof(mul_round_error(s 6%nat)(integral s y)16 64 KI(num_integral _ _ N)ltac:(lra));nra. }
 assert(FE:Rabs(real32(outFF s)-real32(s 8%nat)*real32(s 0%nat))<=256*u+eta).
 { unfold outFF;pose proof(mul_round_error(s 8%nat)(s 0%nat)16 16 KFF DES ltac:(lra));nra. }
 assert(ZE:Rabs(real32 Float32.zero-0)<=0)by(rewrite zero_real,Rminus_diag_eq,Rabs_R0;lra).
 pose proof(rounded_sum_error _ _ _ _ _ _ _ _ bound_zero(num_P _ _ N)ltac:(lra)ZE PE)as SP.
 pose proof(rounded_sum_error _ _ _ _ _ _ _ _ (num_sumP _ _ N)(num_D _ _ N)ltac:(lra)SP DE)as SPD.
 pose proof(rounded_sum_error _ _ _ _ _ _ _ _ (num_sumPD _ _ N)(num_I _ _ N)ltac:(lra)SPD IE)as SPDI.
 pose proof(rounded_sum_error _ _ _ _ _ _ _ _ (num_sumPDI _ _ N)(num_FF _ _ N)ltac:(lra)SPDI FE)as SPDF.
 assert(RAW:Rabs(real32(sumPDIF s y)-real_components s y)<=659968*u+2088*eta).
 { unfold real_components;replace(real32(s 5%nat)*real_error s y+real32(s 7%nat)*real_derivative s y+real32(s 6%nat)*real32(integral s y)+real32(s 8%nat)*real32(s 0%nat))with(((0+real32(s 5%nat)*real_error s y)+real32(s 7%nat)*real_derivative s y)+real32(s 6%nat)*real32(integral s y)+real32(s 8%nat)*real32(s 0%nat))by ring;fold(sumP s y)in SPDF;fold(sumPD s y)in SPDF;fold(sumPDI s y)in SPDF;fold(sumPDIF s y)in SPDF;nra. }
 unfold output;fold(sumP s y);fold(sumPD s y);fold(sumPDI s y);fold(sumPDIF s y);rewrite U.
 rewrite clip_real with(A:=256)by(auto using lu_finite,lu_real;exact(proj1(num_sumPDIF _ _ N))||lra).
 eapply Rle_trans;[apply C_lipschitz;lra|];eapply Rle_trans;[exact RAW|].
 destruct unit_roundoff_positive as[UP[EP EU]];unfold deltaU;rewrite u_value in *;nra.
Qed.
Print Assumptions integral_local.
Print Assumptions output_local.
