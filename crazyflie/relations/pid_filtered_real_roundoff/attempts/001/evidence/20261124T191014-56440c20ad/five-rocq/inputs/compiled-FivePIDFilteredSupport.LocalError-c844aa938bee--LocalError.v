From Stdlib Require Import Reals ZArith Lia Lra Psatz.
From compcert Require Import Integers Floats.
From FivePIDSupport Require Import Contract FloatClass Constrain Roundoff.
From FivePIDReal Require Import Spec.
From FivePIDRealSupport Require Import LocalError.
From FivePIDFilteredSupport Require Import Contract Numerics.
Open Scope R_scope.
Lemma add_round_error_large:forall x y A B,Bounded x A->Bounded y B->A+B<=16777216->
 Rabs(real32(Float32.add x y)-(real32 x+real32 y))<=u*(A+B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE.
 pose proof(abs_pair _ _ _ _ BX BY)as RANGE.
 destruct(add_finite_real_large x y FX FY ltac:(lra))as[F E];rewrite E.
 eapply Rle_trans;[apply RN_error|];destruct unit_roundoff_positive as[U _];nra.
Qed.
Lemma mul_round_error_large:forall x y A B,Bounded x A->Bounded y B->A*B<=16777216->
 Rabs(real32(Float32.mul x y)-(real32 x*real32 y))<=u*(A*B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE.
 assert(RANGE:Rabs(real32 x*real32 y)<=A*B).
 { rewrite Rabs_mult;pose proof(Rabs_pos(real32 x));pose proof(Rabs_pos(real32 y));nra. }
 destruct(mul_finite_real_large x y FX FY ltac:(lra))as[F E];rewrite E.
 eapply Rle_trans;[apply RN_error|];destruct unit_roundoff_positive as[U _];nra.
Qed.
Lemma rounded_sum_error_large:forall x y a b A B E F,
 Bounded x A->Bounded y B->A+B<=16777216->
 Rabs(real32 x-a)<=E->Rabs(real32 y-b)<=F->
 Rabs(real32(Float32.add x y)-(a+b))<=u*(A+B)+eta+E+F.
Proof.
 intros x y a b A B E F BX BY SAFE EX EY.
 pose proof(add_round_error_large x y A B BX BY SAFE)as ROUND.
 pose proof(abs_add_error _ _ _ _ _ _ EX EY)as ARG.
 pose proof(abs_trans_error _ _ _ _ _ ROUND ARG);lra.
Qed.
Definition filtered_components(s:Snapshot)(y:float32):R:=
 real32(s 5%nat)*real_error s y+real32(s 7%nat)*real32(filtered_derivative s y)+
 real32(s 6%nat)*real32(integral s y)+real32(s 8%nat)*real32(s 0%nat).
Lemma derivative_input_error:forall s y,FivePIDSupport.Contract.Domain s y->Rabs(real32(derivative s y)-real_derivative s y)<=1/1024.
Proof. intros s y D;pose proof(derivative_local s y D);rewrite u_value,eta_value in *;lra. Qed.
Lemma output_local:forall s y,FDomain s y->
 Rabs(real32(filtered_output s y)-C 256(filtered_components s y))<=1.
Proof.
 intros s y DOM;pose proof(proj1 DOM)as SCALAR;pose proof(domain_numerical s y SCALAR)as N;pose proof(filtered_numerical s y DOM)as FN.
 pose proof(error_local s y SCALAR)as ERR;
 destruct SCALAR as[DES[PRE[INT[G[L[U[H[F Y]]]]]]]].
 assert(KP:Bounded(s 5%nat)16)by(apply G;simpl;auto).
 assert(KI:Bounded(s 6%nat)16)by(apply G;simpl;auto).
 assert(KD:Bounded(s 7%nat)16)by(apply G;simpl;auto).
 assert(KFF:Bounded(s 8%nat)16)by(apply G;simpl;auto).
 assert(PE:Rabs(real32(outP s y)-real32(s 5%nat)*real_error s y)<=1024*u+17*eta).
 { pose proof(mul_round_error(s 5%nat)(error s y)16 32 KP(num_error _ _ N)ltac:(lra))as R.
   pose proof(abs_scale_error _ _ _ _ _ (proj2 KP) ERR)as A.
   pose proof(abs_trans_error _ _ _ _ _ R A);unfold outP;nra. }
 assert(DE:Rabs(real32(filtered_outD s y)-real32(s 7%nat)*real32(filtered_derivative s y))<=2277376*u+eta).
 { unfold filtered_outD;pose proof(mul_round_error_large(s 7%nat)(filtered_derivative s y)16 142336 KD(num_filter _ _ FN)ltac:(lra));nra. }
 assert(IE:Rabs(real32(outI s y)-real32(s 6%nat)*real32(integral s y))<=1024*u+eta).
 { unfold outI;pose proof(mul_round_error(s 6%nat)(integral s y)16 64 KI(num_integral _ _ N)ltac:(lra));nra. }
 assert(FE:Rabs(real32(outFF s)-real32(s 8%nat)*real32(s 0%nat))<=256*u+eta).
 { unfold outFF;pose proof(mul_round_error(s 8%nat)(s 0%nat)16 16 KFF DES ltac:(lra));nra. }
 assert(ZE:Rabs(real32 Float32.zero-0)<=0)by(rewrite zero_real,Rminus_diag_eq,Rabs_R0;lra).
 pose proof(rounded_sum_error_large _ _ _ _ _ _ _ _ bound_zero(num_P _ _ N)ltac:(lra)ZE PE)as SP.
 pose proof(rounded_sum_error_large _ _ _ _ _ _ _ _ (num_sumP _ _ N)(Numerics.num_D _ _ FN)ltac:(lra)SP DE)as SPD.
 pose proof(rounded_sum_error_large _ _ _ _ _ _ _ _ (Numerics.num_PD _ _ FN)(num_I _ _ N)ltac:(lra)SPD IE)as SPDI.
 pose proof(rounded_sum_error_large _ _ _ _ _ _ _ _ (Numerics.num_PDI _ _ FN)(num_FF _ _ N)ltac:(lra)SPDI FE)as SPDF.
 assert(RAW:Rabs(real32(Numerics.sumPDIF s y)-filtered_components s y)<=9116160*u+24*eta).
 { unfold filtered_components;replace(real32(s 5%nat)*real_error s y+real32(s 7%nat)*real32(filtered_derivative s y)+real32(s 6%nat)*real32(integral s y)+real32(s 8%nat)*real32(s 0%nat))with(((0+real32(s 5%nat)*real_error s y)+real32(s 7%nat)*real32(filtered_derivative s y))+real32(s 6%nat)*real32(integral s y)+real32(s 8%nat)*real32(s 0%nat))by ring;fold(sumP s y)in SPDF;fold(Numerics.sumPD s y)in SPDF;fold(Numerics.sumPDI s y)in SPDF;fold(Numerics.sumPDIF s y)in SPDF;nra. }
 unfold filtered_output;fold(sumP s y);fold(Numerics.sumPD s y);fold(Numerics.sumPDI s y);fold(Numerics.sumPDIF s y);rewrite U.
 rewrite clip_real with(A:=256)by(auto using lu_finite,lu_real;exact(proj1(Numerics.num_PDIF _ _ FN))||lra).
 eapply Rle_trans;[apply C_lipschitz;lra|];eapply Rle_trans;[exact RAW|].
 destruct unit_roundoff_positive as[UP[EP EU]];rewrite u_value in *;nra.
Qed.
