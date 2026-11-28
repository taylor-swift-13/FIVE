From Stdlib Require Import Reals ZArith Lia Lra Psatz.
From Flocq.Core Require Import Core.
From Flocq.Prop Require Import Relative.
From Flocq.IEEE754 Require Import Binary.
From compcert Require Import Coqlib Integers Floats.
From FivePIDSupport Require Import Contract FloatClass Constrain.
Open Scope R_scope.
Local Instance prec24 : Prec_gt_0 24 := eq_refl.

Definition RN (x : R) : R := round radix2 (FLT_exp (-149) 24) ZnearestE x.
Definition u : R := bpow radix2 (-24).
Definition eta : R := bpow radix2 (-150).

Lemma RN_error : forall x, Rabs (RN x - x) <= u * Rabs x + eta.
Proof.
  intro x.
  destruct (error_N_FLT radix2 (-149) 24 ltac:(lia) (fun z => negb (Z.even z)) x)
    as [e [d [He [Hd [Hed Hr]]]]].
  change (RN x = x * (1 + e) + d) in Hr.
  assert (Hu : /2 * bpow radix2 (-24 + 1) = u).
  { rewrite bpow_plus. change (/2 * (u * 2) = u). field. }
  assert (Hdeta : /2 * bpow radix2 (-149) = eta).
  { unfold eta. change (-149)%Z with ((-150)+1)%Z.
    rewrite bpow_plus. change (/2 * (bpow radix2 (-150) * 2) = bpow radix2 (-150)). field. }
  change (Rabs e <= /2 * bpow radix2 (-24 + 1)) in He.
  rewrite Hu in He. rewrite Hdeta in Hd.
  rewrite Hr. replace (x * (1 + e) + d - x) with (x * e + d) by ring.
  eapply Rle_trans; [apply Rabs_triang|].
  rewrite Rabs_mult. pose proof (Rabs_pos x); nra.
Qed.

Lemma RN_le : forall x y, x <= y -> RN x <= RN y.
Proof. intros x y H. unfold RN. apply round_le; auto with typeclass_instances. Qed.

Lemma RN_fix_generic : forall x,
  generic_format radix2 (FLT_exp (-149) 24) x -> RN x = x.
Proof. intros x H. unfold RN. apply round_generic; auto with typeclass_instances. Qed.

Lemma RN_abs_bound_pow : forall x k, (-149 <= k)%Z ->
  Rabs x <= bpow radix2 k -> Rabs (RN x) <= bpow radix2 k.
Proof.
  intros x k Hk Hx. unfold RN.
  apply abs_round_le_generic; auto with typeclass_instances.
  apply generic_format_bpow. unfold FLT_exp. lia.
Qed.

Lemma RN_safe : forall x, Rabs x <= 1048576 ->
  Rlt_bool (Rabs (RN x)) (bpow radix2 128) = true.
Proof.
 intros x HX;apply Rlt_bool_true;eapply Rle_lt_trans.
 - apply RN_abs_bound_pow with(k:=20%Z);[lia|exact HX].
 - change 1048576 with(bpow radix2 20);apply bpow_lt;lia.
Qed.

Lemma u_value : u = /16777216.
Proof. reflexivity. Qed.
Lemma eta_value : eta = /1427247692705959881058285969449495136382746624.
Proof. reflexivity. Qed.

Lemma add_finite_real : forall x y, finite32 x -> finite32 y ->
  Rabs (real32 x + real32 y) <= 1048576 ->
  finite32 (Float32.add x y) /\ real32 (Float32.add x y) = RN (real32 x + real32 y).
Proof.
  intros x y Fx Fy Hxy.
  pose proof (Bplus_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y Fx Fy) as H.
  pose proof (RN_safe _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; assumption.
Qed.

Lemma sub_finite_real : forall x y, finite32 x -> finite32 y ->
  Rabs (real32 x - real32 y) <= 1048576 ->
  finite32 (Float32.sub x y) /\ real32 (Float32.sub x y) = RN (real32 x - real32 y).
Proof.
  intros x y Fx Fy Hxy.
  pose proof (Bminus_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y Fx Fy) as H.
  pose proof (RN_safe _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; assumption.
Qed.

Lemma mul_finite_real : forall x y, finite32 x -> finite32 y ->
  Rabs (real32 x * real32 y) <= 1048576 ->
  finite32 (Float32.mul x y) /\ real32 (Float32.mul x y) = RN (real32 x * real32 y).
Proof.
  intros x y Fx Fy Hxy.
  pose proof (Bmult_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y) as H.
  pose proof (RN_safe _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; [|exact Hr].
  unfold finite32 in Fx,Fy. rewrite Fx,Fy in Hf. exact Hf.
Qed.

Lemma div_finite_real : forall x y, finite32 x -> finite32 y -> real32 y <> 0 ->
  Rabs (real32 x / real32 y) <= 1048576 ->
  finite32 (Float32.div x y) /\ real32 (Float32.div x y) = RN (real32 x / real32 y).
Proof.
  intros x y Fx Fy Hy Hxy.
  pose proof (Bdiv_correct 24 128 eq_refl eq_refl Float32.binop_nan BinarySingleNaN.mode_NE x y Hy) as H.
  pose proof (RN_safe _ Hxy) as Hb.
  unfold RN, real32 in Hb.
  change (FLT_exp (-149) 24) with (SpecFloat.fexp 24 128) in Hb.
  change ZnearestE with (BinarySingleNaN.round_mode BinarySingleNaN.mode_NE) in Hb.
  rewrite Hb in H.
  destruct H as [Hr [Hf Hs]]. split; [|exact Hr].
  unfold finite32 in Fx. rewrite Fx in Hf. exact Hf.
Qed.

Local Transparent Float32.neg Float32.of_bits Float32.zero.
Lemma neg_finite:forall x,finite32 x->finite32(Float32.neg x).
Proof. intros;unfold finite32,Float32.neg;rewrite is_finite_Bopp;exact H. Qed.
Lemma neg_real:forall x,real32(Float32.neg x)= -real32 x.
Proof. intros;unfold real32,Float32.neg;apply B2R_Bopp. Qed.
Lemma h_finite:finite32 h. Proof. vm_compute;reflexivity. Qed.
Lemma li_finite:finite32 li. Proof. vm_compute;reflexivity. Qed.
Lemma lu_finite:finite32 lu. Proof. vm_compute;reflexivity. Qed.
Lemma zero_finite:finite32 Float32.zero. Proof. reflexivity. Qed.
Lemma h_real:real32 h= /128. Proof. change(8388608 * /1073741824 = /128);field. Qed.
Lemma li_real:real32 li=64. Proof. change(8388608 * /131072=64);field. Qed.
Lemma lu_real:real32 lu=256. Proof. change(8388608 * /32768=256);field. Qed.
Lemma zero_real:real32 Float32.zero=0. Proof. reflexivity. Qed.
Lemma abs_pair:forall x y A B,Rabs x<=A->Rabs y<=B->Rabs(x+y)<=A+B.
Proof. intros;eapply Rle_trans;[apply Rabs_triang|];lra. Qed.
Lemma abs_diff:forall x y A B,Rabs x<=A->Rabs y<=B->Rabs(x-y)<=A+B.
Proof. intros;unfold Rminus;apply abs_pair;[assumption|rewrite Rabs_Ropp;assumption]. Qed.
Lemma bound_add:forall x y A B k,Bounded x A->Bounded y B->(-149<=k)%Z->A+B<=bpow radix2 k->bpow radix2 k<=1048576->
 Bounded(Float32.add x y)(bpow radix2 k).
Proof.
 intros x y A B k[FX BX][FY BY]K SUM SAFE.
 assert(RANGE:Rabs(real32 x+real32 y)<=bpow radix2 k)by(eapply Rle_trans;[eapply abs_pair;eauto|exact SUM]).
 destruct(add_finite_real x y FX FY ltac:(lra))as[FV EV];split;[exact FV|rewrite EV;apply RN_abs_bound_pow;assumption].
Qed.
Lemma bound_sub:forall x y A B k,Bounded x A->Bounded y B->(-149<=k)%Z->A+B<=bpow radix2 k->bpow radix2 k<=1048576->
 Bounded(Float32.sub x y)(bpow radix2 k).
Proof.
 intros x y A B k[FX BX][FY BY]K SUM SAFE.
 assert(RANGE:Rabs(real32 x-real32 y)<=bpow radix2 k)by(eapply Rle_trans;[eapply abs_diff;eauto|exact SUM]).
 destruct(sub_finite_real x y FX FY ltac:(lra))as[FV EV];split;[exact FV|rewrite EV;apply RN_abs_bound_pow;assumption].
Qed.
Lemma bound_mul:forall x y A B k,Bounded x A->Bounded y B->(-149<=k)%Z->A*B<=bpow radix2 k->bpow radix2 k<=1048576->
 Bounded(Float32.mul x y)(bpow radix2 k).
Proof.
 intros x y A B k[FX BX][FY BY]K PROD SAFE.
 assert(RANGE:Rabs(real32 x*real32 y)<=bpow radix2 k).
 { rewrite Rabs_mult;eapply Rle_trans with(r2:=A*B);[apply Rmult_le_compat;try apply Rabs_pos;assumption|exact PROD]. }
 destruct(mul_finite_real x y FX FY ltac:(lra))as[FV EV];split;[exact FV|rewrite EV;apply RN_abs_bound_pow;assumption].
Qed.
Lemma bound_neg:forall x A,Bounded x A->Bounded(Float32.neg x)A.
Proof. intros x A[F B];split;[apply neg_finite;exact F|rewrite neg_real,Rabs_Ropp;exact B]. Qed.
Lemma bound_h:Bounded h(/128).
Proof. split;[exact h_finite|rewrite h_real,Rabs_pos_eq;lra]. Qed.
Lemma bound_zero:Bounded Float32.zero 0.
Proof. split;[exact zero_finite|rewrite zero_real,Rabs_R0;lra]. Qed.
Lemma bound_clip:forall x L A,finite32 x->finite32 L->real32 L=A->0<A->Bounded(clip32 L x)A.
Proof.
 intros x L A FX FL LA POS.
 rewrite <-(constrain_clip_exact x L FX FL(neg_finite L FL)ltac:(lra)(neg_real L)).
 split;[apply constrained_finite;auto using neg_finite|].
 rewrite constrained_real by auto using neg_finite;rewrite neg_real,LA.
 apply Rabs_le;split.
 - apply Rmin_glb;[lra|apply Rmax_l].
 - apply Rmin_l.
Qed.
Definition delta(s:Snapshot)(y:float32):float32:=Float32.neg(Float32.sub y(s 2%nat)).
Definition integral_step(s:Snapshot)(y:float32):float32:=Float32.mul(error s y)(s 15%nat).
Definition integral_raw(s:Snapshot)(y:float32):float32:=Float32.add(s 3%nat)(integral_step s y).
Definition sumP(s:Snapshot)(y:float32):float32:=Float32.add Float32.zero(outP s y).
Definition sumPD(s:Snapshot)(y:float32):float32:=Float32.add(sumP s y)(outD s y).
Definition sumPDI(s:Snapshot)(y:float32):float32:=Float32.add(sumPD s y)(outI s y).
Definition sumPDIF(s:Snapshot)(y:float32):float32:=Float32.add(sumPDI s y)(outFF s).
Record Numerical(s:Snapshot)(y:float32):Prop:={
 num_error:Bounded(error s y)32;num_delta:Bounded(delta s y)32;
 num_derivative:Bounded(derivative s y)4096;num_step:Bounded(integral_step s y)(/4);
 num_rawI:Bounded(integral_raw s y)128;num_integral:Bounded(integral s y)64;
 num_P:Bounded(outP s y)512;num_D:Bounded(outD s y)65536;num_I:Bounded(outI s y)1024;num_FF:Bounded(outFF s)256;
 num_sumP:Bounded(sumP s y)512;num_sumPD:Bounded(sumPD s y)131072;
 num_sumPDI:Bounded(sumPDI s y)262144;num_sumPDIF:Bounded(sumPDIF s y)524288;
 num_output:Bounded(output s y)256
}.
Theorem domain_numerical:forall s y,Domain s y->Numerical s y.
Proof.
 intros s y[DES[PRE[INT[GAINS[LI[LU[DT[FINITE MEAS]]]]]]]].
 assert(KP:Bounded(s 5%nat)16)by(apply GAINS;simpl;auto).
 assert(KI:Bounded(s 6%nat)16)by(apply GAINS;simpl;auto).
 assert(KD:Bounded(s 7%nat)16)by(apply GAINS;simpl;auto).
 assert(KFF:Bounded(s 8%nat)16)by(apply GAINS;simpl;auto).
 assert(ERR:Bounded(error s y)32).
 { unfold error;change 32 with(bpow radix2 5);eapply bound_sub;[exact DES|exact MEAS|lia|change(16+16<=32);lra|change(32<=1048576);lra]. }
 assert(DELT:Bounded(delta s y)32).
 { unfold delta;apply bound_neg;change 32 with(bpow radix2 5);eapply bound_sub;[exact MEAS|exact PRE|lia|change(16+16<=32);lra|change(32<=1048576);lra]. }
 assert(DER:Bounded(derivative s y)4096).
 { unfold derivative;fold(delta s y);rewrite DT.
   destruct DELT as[FD BD].
   assert(BQ:Rabs(real32(delta s y)/real32 h)<=4096).
   { rewrite h_real;unfold Rdiv;rewrite Rabs_mult,Rabs_inv;rewrite(Rabs_pos_eq(/128))by lra;field_simplify;lra. }
   destruct(div_finite_real _ _ FD h_finite ltac:(rewrite h_real;lra)ltac:(lra))as[FV EV].
   split;[exact FV|rewrite EV;change 4096 with(bpow radix2 12);apply RN_abs_bound_pow;[lia|exact BQ]]. }
 assert(STEP:Bounded(integral_step s y)(/4)).
 { unfold integral_step;rewrite DT;change(/4)with(bpow radix2(-2));eapply bound_mul;[exact ERR|exact bound_h|lia|change(32*/128<=/4);lra|change(/4<=1048576);lra]. }
 assert(RAW:Bounded(integral_raw s y)128).
 { unfold integral_raw;change 128 with(bpow radix2 7);eapply bound_add;[exact INT|exact STEP|lia|change(64+/4<=128);lra|change(128<=1048576);lra]. }
 assert(INTEG:Bounded(integral s y)64).
 { unfold integral;fold(integral_step s y);fold(integral_raw s y);rewrite LI;apply bound_clip;[exact(proj1 RAW)|exact li_finite|exact li_real|lra]. }
 assert(P:Bounded(outP s y)512).
 { unfold outP;change 512 with(bpow radix2 9);eapply bound_mul;[exact KP|exact ERR|lia|change(16*32<=512);lra|change(512<=1048576);lra]. }
 assert(D:Bounded(outD s y)65536).
 { unfold outD;change 65536 with(bpow radix2 16);eapply bound_mul;[exact KD|exact DER|lia|change(16*4096<=65536);lra|change(65536<=1048576);lra]. }
 assert(I:Bounded(outI s y)1024).
 { unfold outI;change 1024 with(bpow radix2 10);eapply bound_mul;[exact KI|exact INTEG|lia|change(16*64<=1024);lra|change(1024<=1048576);lra]. }
 assert(FF:Bounded(outFF s)256).
 { unfold outFF;change 256 with(bpow radix2 8);eapply bound_mul;[exact KFF|exact DES|lia|change(16*16<=256);lra|change(256<=1048576);lra]. }
 assert(SP:Bounded(sumP s y)512).
 { unfold sumP;change 512 with(bpow radix2 9);eapply bound_add;[exact bound_zero|exact P|lia|change(0+512<=512);lra|change(512<=1048576);lra]. }
 assert(SPD:Bounded(sumPD s y)131072).
 { unfold sumPD;change 131072 with(bpow radix2 17);eapply bound_add;[exact SP|exact D|lia|change(512+65536<=131072);lra|change(131072<=1048576);lra]. }
 assert(SPDI:Bounded(sumPDI s y)262144).
 { unfold sumPDI;change 262144 with(bpow radix2 18);eapply bound_add;[exact SPD|exact I|lia|change(131072+1024<=262144);lra|change(262144<=1048576);lra]. }
 assert(SPDIF:Bounded(sumPDIF s y)524288).
 { unfold sumPDIF;change 524288 with(bpow radix2 19);eapply bound_add;[exact SPDI|exact FF|lia|change(262144+256<=524288);lra|change(524288<=1048576);lra]. }
 constructor;try assumption.
 unfold output;fold(sumP s y);fold(sumPD s y);fold(sumPDI s y);fold(sumPDIF s y);rewrite LU.
 apply bound_clip;[exact(proj1 SPDIF)|exact lu_finite|exact lu_real|lra].
Qed.
Print Assumptions domain_numerical.
