From Stdlib Require Import Reals ZArith Lia Lra Psatz.
From compcert Require Import Floats Integers.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract Numerics.
From FiveLPReal Require Import Spec.
Open Scope R_scope.
Lemma unit_positive:0<=u/\0<=eta/\eta<=u.
Proof. rewrite u_value,eta_value;repeat split;lra. Qed.
Lemma add_error:forall x y A B,Bounded x A->Bounded y B->A+B<=1048576->Rabs(real32(Float32.add x y)-(real32 x+real32 y))<=u*(A+B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE;pose proof(abs_pair _ _ _ _ BX BY)as RANGE.
 destruct(add_finite_real x y FX FY ltac:(lra))as[F E];rewrite E;eapply Rle_trans;[apply RN_error|];destruct unit_positive as[U _];nra.
Qed.
Lemma sub_error:forall x y A B,Bounded x A->Bounded y B->A+B<=1048576->Rabs(real32(Float32.sub x y)-(real32 x-real32 y))<=u*(A+B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE;pose proof(abs_diff _ _ _ _ BX BY)as RANGE.
 destruct(sub_finite_real x y FX FY ltac:(lra))as[F E];rewrite E;eapply Rle_trans;[apply RN_error|];destruct unit_positive as[U _];nra.
Qed.
Lemma mul_error:forall x y A B,Bounded x A->Bounded y B->A*B<=1048576->Rabs(real32(Float32.mul x y)-real32 x*real32 y)<=u*(A*B)+eta.
Proof.
 intros x y A B[FX BX][FY BY]SAFE.
 assert(RANGE:Rabs(real32 x*real32 y)<=A*B)by(rewrite Rabs_mult;pose proof(Rabs_pos(real32 x));pose proof(Rabs_pos(real32 y));nra).
 destruct(mul_finite_real x y FX FY ltac:(lra))as[F E];rewrite E;eapply Rle_trans;[apply RN_error|];destruct unit_positive as[U _];nra.
Qed.
Lemma abs_four:forall a b c d A B C D,Rabs a<=A->Rabs b<=B->Rabs c<=C->Rabs d<=D->Rabs(a+b-c-d)<=A+B+C+D.
Proof. intros a b c d A B C D HA HB HC HD;pose proof(abs_pair _ _ _ _ HA HB)as AB;pose proof(abs_diff _ _ _ _ AB HC)as ABC;exact(abs_diff _ _ _ _ ABC HD). Qed.
Lemma abs_five:forall a b c d e A B C D E,Rabs a<=A->Rabs b<=B->Rabs c<=C->Rabs d<=D->Rabs e<=E->Rabs(a+b+c+d+e)<=A+B+C+D+E.
Proof. intros a b c d e A B C D E HA HB HC HD HE;pose proof(abs_pair _ _ _ _ HA HB)as AB;pose proof(abs_pair _ _ _ _ AB HC)as ABC;pose proof(abs_pair _ _ _ _ ABC HD)as ABCD;exact(abs_pair _ _ _ _ ABCD HE). Qed.
Theorem state_local:forall s x,LPDomain s x->
 Rabs(real32(raw s x)-fst(reference_step s(actual_vector s)(real32 x)))<=delta_state.
Proof.
 intros s x DOM;pose proof(lp_numerical s x DOM)as NUM;destruct DOM as[CO[D1[D2 X]]];destruct(lp_coeff_bounds s CO)as[A1[A2[B0[B1 B2]]]].
 pose proof(mul_error(s 5%nat)(s 0%nat)262144(189/200)D1 A1 ltac:(lra))as E1.
 pose proof(sub_error x(m1 s)4096 253952 X(num_m1 _ _ NUM)ltac:(lra))as E2.
 pose proof(mul_error(s 6%nat)(s 1%nat)262144(167/500)D2 A2 ltac:(lra))as E3.
 pose proof(sub_error(first s x)(m2 s)262144 90112(num_first _ _ NUM)(num_m2 _ _ NUM)ltac:(lra))as E4.
 unfold reference_step,pcoef,qcoef,actual_vector;cbn[fst snd].
 eapply Rle_trans with(r2:=(u*(262144+90112)+eta)+(u*(4096+253952)+eta)+(u*(262144*(189/200))+eta)+(u*(262144*(167/500))+eta)).
 - replace(real32(raw s x)-(real32 x+-real32(s 0%nat)*real32(s 5%nat)-real32(s 1%nat)*real32(s 6%nat)))with
 ((real32(raw s x)-(real32(first s x)-real32(m2 s)))+(real32(first s x)-(real32 x-real32(m1 s)))-(real32(m1 s)-real32(s 5%nat)*real32(s 0%nat))-(real32(m2 s)-real32(s 6%nat)*real32(s 1%nat)))by ring.
   apply abs_four;[exact E4|exact E2|exact E1|exact E3].
 - unfold delta_state;rewrite u_value,eta_value;lra.
Qed.
Definition real_components(s:Snapshot)(x:float32):R:=
 real32(raw s x)*real32(s 2%nat)+real32(s 5%nat)*real32(s 3%nat)+real32(s 6%nat)*real32(s 4%nat).
Theorem output_local:forall s x,LPDomain s x->Rabs(real32(lp_output s x)-real_components s x)<=delta_output.
Proof.
 intros s x DOM;pose proof(lp_numerical s x DOM)as NUM;destruct DOM as[CO[D1[D2 X]]];destruct(lp_coeff_bounds s CO)as[A1[A2[B0[B1 B2]]]].
 pose proof(mul_error(raw s x)(s 2%nat)352256(1/8)(num_raw _ _ NUM)B0 ltac:(lra))as E0.
 pose proof(mul_error(s 5%nat)(s 3%nat)262144(1/4)D1 B1 ltac:(lra))as E1.
 pose proof(mul_error(s 6%nat)(s 4%nat)262144(1/8)D2 B2 ltac:(lra))as E2.
 pose proof(add_error(y0 s x)(y1 s)44032 65536(num_y0 _ _ NUM)(num_y1 _ _ NUM)ltac:(lra))as E3.
 pose proof(add_error(partial s x)(y2 s)109568 32768(num_partial _ _ NUM)(num_y2 _ _ NUM)ltac:(lra))as E4.
 unfold real_components.
 eapply Rle_trans with(r2:=(u*(109568+32768)+eta)+(u*(44032+65536)+eta)+(u*(352256*(1/8))+eta)+(u*(262144*(1/4))+eta)+(u*(262144*(1/8))+eta)).
 - replace(real32(lp_output s x)-(real32(raw s x)*real32(s 2%nat)+real32(s 5%nat)*real32(s 3%nat)+real32(s 6%nat)*real32(s 4%nat)))with
 ((real32(lp_output s x)-(real32(partial s x)+real32(y2 s)))+(real32(partial s x)-(real32(y0 s x)+real32(y1 s)))+(real32(y0 s x)-real32(raw s x)*real32(s 2%nat))+(real32(y1 s)-real32(s 5%nat)*real32(s 3%nat))+(real32(y2 s)-real32(s 6%nat)*real32(s 4%nat)))by ring.
   apply abs_five;[exact E4|exact E3|exact E0|exact E1|exact E2].
 - unfold delta_output;rewrite u_value,eta_value;lra.
Qed.
