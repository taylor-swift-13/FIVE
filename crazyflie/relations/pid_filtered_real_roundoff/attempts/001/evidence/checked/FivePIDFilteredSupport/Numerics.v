From Stdlib Require Import Reals ZArith Lia Lra Psatz FunctionalExtensionality.
From Flocq.Core Require Import Core.
From Flocq.IEEE754 Require Import Binary.
From compcert Require Import Floats Integers.
From FivePIDSupport Require Import Contract Roundoff Memory.
From FiveLPSupport Require Import Contract Numerics.
From FivePIDFilteredSupport Require Import Contract FilterCall.
Open Scope R_scope.
Local Instance prec24:Prec_gt_0 24:=eq_refl.
Lemma RN_safe_large : forall x, Rabs x <= 16777216 ->
  Rlt_bool (Rabs (RN x)) (bpow radix2 128) = true.
Proof.
 intros x HX;apply Rlt_bool_true;eapply Rle_lt_trans.
 - apply RN_abs_bound_pow with(k:=24%Z);[lia|exact HX].
 - change 16777216 with(bpow radix2 24);apply bpow_lt;lia.
Qed.

Lemma add_finite_real_large : forall x y, finite32 x -> finite32 y ->
  Rabs (real32 x + real32 y) <= 16777216 ->
  finite32 (Float32.add x y) /\ real32 (Float32.add x y) = RN (real32 x + real32 y).
Proof.
  intros x y Fx Fy Hxy.
  pose proof (Bplus_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y Fx Fy) as H.
  pose proof (RN_safe_large _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; assumption.
Qed.

Lemma sub_finite_real_large : forall x y, finite32 x -> finite32 y ->
  Rabs (real32 x - real32 y) <= 16777216 ->
  finite32 (Float32.sub x y) /\ real32 (Float32.sub x y) = RN (real32 x - real32 y).
Proof.
  intros x y Fx Fy Hxy.
  pose proof (Bminus_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y Fx Fy) as H.
  pose proof (RN_safe_large _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; assumption.
Qed.

Lemma mul_finite_real_large : forall x y, finite32 x -> finite32 y ->
  Rabs (real32 x * real32 y) <= 16777216 ->
  finite32 (Float32.mul x y) /\ real32 (Float32.mul x y) = RN (real32 x * real32 y).
Proof.
  intros x y Fx Fy Hxy.
  pose proof (Bmult_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y) as H.
  pose proof (RN_safe_large _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; [|exact Hr].
  unfold finite32 in Fx,Fy. rewrite Fx,Fy in Hf. exact Hf.
Qed.

Lemma mul_exact_bound_large:forall x y A B C,
 Bounded x A->Bounded y B->A*B<=C->C<=16777216->
 generic_format radix2(FLT_exp(-149)24)C->Bounded(Float32.mul x y)C.
Proof.
 intros x y A B C[FX BX][FY BY]P SAFE GEN.
 assert(RANGE:Rabs(real32 x*real32 y)<=C).
 { rewrite Rabs_mult;pose proof(Rabs_pos(real32 x));pose proof(Rabs_pos(real32 y));nra. }
 destruct(mul_finite_real_large x y FX FY ltac:(lra))as[F E];split;[exact F|rewrite E;apply RN_abs_bound_exact;assumption].
Qed.
Lemma add_exact_bound_large:forall x y A B C,
 Bounded x A->Bounded y B->A+B<=C->C<=16777216->
 generic_format radix2(FLT_exp(-149)24)C->Bounded(Float32.add x y)C.
Proof.
 intros x y A B C[FX BX][FY BY]P SAFE GEN.
 assert(RANGE:Rabs(real32 x+real32 y)<=C)by(eapply Rle_trans with(r2:=A+B);[apply abs_pair;assumption|exact P]).
 destruct(add_finite_real_large x y FX FY ltac:(lra))as[F E];split;[exact F|rewrite E;apply RN_abs_bound_exact;assumption].
Qed.
Lemma filter_view_put_low:forall s j v,(j<16)%nat->filter_view(put s j v)=filter_view s.
Proof. intros s j v J;apply functional_extensionality;intro k;unfold filter_view,put;destruct(Nat.eq_dec(16+k)%nat j);[lia|reflexivity]. Qed.
Lemma filter_domain:forall s y,FDomain s y->LPDomain(filter_view s)(derivative s y).
Proof. intros s y[D[CO[B1 B2]]];exact(conj CO(conj B1(conj B2(num_derivative _ _(domain_numerical _ _ D))))). Qed.
Definition sumPD(s:Snapshot)(y:float32):float32:=Float32.add(sumP s y)(filtered_outD s y).
Definition sumPDI(s:Snapshot)(y:float32):float32:=Float32.add(sumPD s y)(outI s y).
Definition sumPDIF(s:Snapshot)(y:float32):float32:=Float32.add(sumPDI s y)(outFF s).
Record FilteredNumerical(s:Snapshot)(y:float32):Prop:={
 num_filter:Bounded(filtered_derivative s y)142336;
 num_D:Bounded(filtered_outD s y)2277376;
 num_PD:Bounded(sumPD s y)2277888;
 num_PDI:Bounded(sumPDI s y)2278912;
 num_PDIF:Bounded(sumPDIF s y)2279168;
 num_output:Bounded(filtered_output s y)256
}.
Theorem filtered_numerical:forall s y,FDomain s y->FilteredNumerical s y.
Proof.
 intros s y DOM;pose proof(proj1 DOM)as D;pose proof(domain_numerical s y D)as N.
 pose proof(lp_numerical _ _(filter_domain s y DOM))as LP.
 pose proof(FiveLPSupport.Numerics.num_output _ _ LP)as F.
 pose proof(proj1(proj2(proj2(proj2 D)))7%nat ltac:(cbn;auto))as KD.
 assert(DD:Bounded(filtered_outD s y)2277376).
 { unfold filtered_outD;eapply mul_exact_bound_large;[exact KD|exact F|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 2277376));apply generic_integer;lia]. }
 assert(PD:Bounded(sumPD s y)2277888).
 { unfold sumPD;eapply add_exact_bound_large;[exact(num_sumP _ _ N)|exact DD|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 2277888));apply generic_integer;lia]. }
 assert(PDI:Bounded(sumPDI s y)2278912).
 { unfold sumPDI;eapply add_exact_bound_large;[exact PD|exact(num_I _ _ N)|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 2278912));apply generic_integer;lia]. }
 assert(ALL:Bounded(sumPDIF s y)2279168).
 { unfold sumPDIF;eapply add_exact_bound_large;[exact PDI|exact(num_FF _ _ N)|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 2279168));apply generic_integer;lia]. }
 constructor;try assumption.
 unfold filtered_output;fold(sumP s y);fold(sumPD s y);fold(sumPDI s y);fold(sumPDIF s y).
 destruct D as[DES[PRE[INT[GAINS[LI[LU[DT[FINITE MEAS]]]]]]]];rewrite LU;eapply bound_clip;[exact(proj1 ALL)|exact lu_finite|exact lu_real|lra].
Qed.
Lemma after_filter_put_low:forall s j v x,(j<16)%nat->FilterCall.after_filter(put s j v)x=put(FilterCall.after_filter s x)j v.
Proof.
 intros s j v x J;apply functional_extensionality;intro k;unfold FilterCall.after_filter;rewrite filter_view_put_low by exact J;unfold put.
 do 23(destruct k as[|k];[first[reflexivity|destruct(Nat.eq_dec 21%nat j);[lia|];first[reflexivity|destruct(Nat.eq_dec 22%nat j);[lia|reflexivity]]]|]);reflexivity.
Qed.
