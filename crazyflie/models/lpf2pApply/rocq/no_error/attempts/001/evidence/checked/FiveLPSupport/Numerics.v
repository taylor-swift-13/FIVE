From Stdlib Require Import Reals ZArith Lia Lra Psatz.
From Flocq.Core Require Import Core.
From Flocq.Prop Require Import Relative.
From compcert Require Import Floats Integers.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract.
Open Scope R_scope.
Local Instance prec24 : Prec_gt_0 24:=eq_refl.
Lemma generic_integer:forall z,(Z.abs z<16777216)%Z->generic_format radix2(FLT_exp(-149)24)(IZR z).
Proof.
 intros z B;apply generic_format_FLT;eapply FLT_spec with(f:=Float radix2 z 0%Z).
 - change(IZR z=IZR z*1);ring.
 - exact B.
 - cbn;lia.
Qed.
Lemma RN_abs_bound_exact:forall x C,generic_format radix2(FLT_exp(-149)24)C->Rabs x<=C->Rabs(RN x)<=C.
Proof. intros x C F B;unfold RN;apply abs_round_le_generic;auto with typeclass_instances. Qed.
Lemma mul_exact_bound:forall x y A B C,
 Bounded x A->Bounded y B->A*B<=C->C<=1048576->
 generic_format radix2(FLT_exp(-149)24)C->Bounded(Float32.mul x y)C.
Proof.
 intros x y A B C[FX BX][FY BY]P SAFE GEN.
 assert(RANGE:Rabs(real32 x*real32 y)<=C).
 { rewrite Rabs_mult;pose proof(Rabs_pos(real32 x));pose proof(Rabs_pos(real32 y));nra. }
 destruct(mul_finite_real x y FX FY ltac:(lra))as[F E];split;[exact F|rewrite E;apply RN_abs_bound_exact;assumption].
Qed.
Lemma add_exact_bound:forall x y A B C,
 Bounded x A->Bounded y B->A+B<=C->C<=1048576->
 generic_format radix2(FLT_exp(-149)24)C->Bounded(Float32.add x y)C.
Proof.
 intros x y A B C[FX BX][FY BY]P SAFE GEN.
 assert(RANGE:Rabs(real32 x+real32 y)<=C)by(eapply Rle_trans with(r2:=A+B);[apply abs_pair;assumption|exact P]).
 destruct(add_finite_real x y FX FY ltac:(lra))as[F E];split;[exact F|rewrite E;apply RN_abs_bound_exact;assumption].
Qed.
Lemma sub_exact_bound:forall x y A B C,
 Bounded x A->Bounded y B->A+B<=C->C<=1048576->
 generic_format radix2(FLT_exp(-149)24)C->Bounded(Float32.sub x y)C.
Proof.
 intros x y A B C[FX BX][FY BY]P SAFE GEN.
 assert(RANGE:Rabs(real32 x-real32 y)<=C)by(eapply Rle_trans with(r2:=A+B);[apply abs_diff;assumption|exact P]).
 destruct(sub_finite_real x y FX FY ltac:(lra))as[F E];split;[exact F|rewrite E;apply RN_abs_bound_exact;assumption].
Qed.
Lemma lp_coeff_bounds:forall s,Coefficients s->
 Bounded(s 0%nat)(189/200)/\Bounded(s 1%nat)(167/500)/\
 Bounded(s 2%nat)(1/8)/\Bounded(s 3%nat)(1/4)/\Bounded(s 4%nat)(1/8).
Proof.
 intros s[A[B[C[D[E F]]]]];repeat split;try(apply F;lia);apply Rabs_le;split;lra.
Qed.
Definition m1(s:Snapshot):float32:=Float32.mul(s 5%nat)(s 0%nat).
Definition m2(s:Snapshot):float32:=Float32.mul(s 6%nat)(s 1%nat).
Definition first(s:Snapshot)(x:float32):float32:=Float32.sub x(m1 s).
Definition y0(s:Snapshot)(x:float32):float32:=Float32.mul(raw s x)(s 2%nat).
Definition y1(s:Snapshot):float32:=Float32.mul(s 5%nat)(s 3%nat).
Definition y2(s:Snapshot):float32:=Float32.mul(s 6%nat)(s 4%nat).
Definition partial(s:Snapshot)(x:float32):float32:=Float32.add(y0 s x)(y1 s).
Record LPNumerical(s:Snapshot)(x:float32):Prop:={
 num_m1:Bounded(m1 s)253952;num_first:Bounded(first s x)262144;
 num_m2:Bounded(m2 s)90112;num_raw:Bounded(raw s x)352256;
 num_y0:Bounded(y0 s x)44032;num_y1:Bounded(y1 s)65536;num_y2:Bounded(y2 s)32768;
 num_partial:Bounded(partial s x)109568;num_output:Bounded(lp_output s x)142336
}.
Theorem lp_numerical:forall s x,LPDomain s x->LPNumerical s x.
Proof.
 intros s x[CO[D1[D2 X]]];destruct(lp_coeff_bounds s CO)as[A1[A2[B0[B1 B2]]]].
 assert(M1:Bounded(m1 s)253952).
 { unfold m1;eapply mul_exact_bound;[exact D1|exact A1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 253952));apply generic_integer;lia]. }
 assert(T1:Bounded(first s x)262144).
 { unfold first;eapply sub_exact_bound;[exact X|exact M1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 262144));apply generic_integer;lia]. }
 assert(M2:Bounded(m2 s)90112).
 { unfold m2;eapply mul_exact_bound;[exact D2|exact A2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 90112));apply generic_integer;lia]. }
 assert(RAW:Bounded(raw s x)352256).
 { unfold raw;fold(m1 s);fold(m2 s);fold(first s x);eapply sub_exact_bound;[exact T1|exact M2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 352256));apply generic_integer;lia]. }
 assert(Y0:Bounded(y0 s x)44032).
 { unfold y0;eapply mul_exact_bound;[exact RAW|exact B0|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 44032));apply generic_integer;lia]. }
 assert(Y1:Bounded(y1 s)65536).
 { unfold y1;eapply mul_exact_bound;[exact D1|exact B1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 65536));apply generic_integer;lia]. }
 assert(Y2:Bounded(y2 s)32768).
 { unfold y2;eapply mul_exact_bound;[exact D2|exact B2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 32768));apply generic_integer;lia]. }
 assert(PART:Bounded(partial s x)109568).
 { unfold partial;eapply add_exact_bound;[exact Y0|exact Y1|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 109568));apply generic_integer;lia]. }
 assert(OUT:Bounded(lp_output s x)142336).
 { unfold lp_output;fold(y0 s x);fold(y1 s);fold(y2 s);fold(partial s x);eapply add_exact_bound;[exact PART|exact Y2|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 142336));apply generic_integer;lia]. }
 constructor;assumption.
Qed.
