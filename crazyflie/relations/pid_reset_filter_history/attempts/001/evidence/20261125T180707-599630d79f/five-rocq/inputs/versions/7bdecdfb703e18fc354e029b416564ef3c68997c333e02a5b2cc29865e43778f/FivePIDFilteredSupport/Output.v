From Stdlib Require Import List Reals ZArith Lia Lra Psatz.
From compcert Require Import Integers Floats.
From FivePIDSupport Require Import Contract Roundoff.
From FivePIDReal Require Import Spec.
From FivePIDRealSupport Require Import LocalError.
From FivePIDFilteredSupport Require Import Contract Numerics LocalError Reference FilterError.
From FivePIDFiltered Require Import Spec.
Import ListNotations.
Open Scope R_scope.
Module O:=FivePIDReal.Spec.
Module F:=FivePIDFiltered.Spec.
Theorem output_envelope:forall s r y,F.Admissible s r y->forall n,
 Rabs(real32(filtered_output(O.set_desired(F.actual_state s r y n)(r n))(y n))-F.UReference s r y n)<=F.OutputEnvelope s(S n).
Proof.
 intros s r y ADM n;pose proof(actual_domain s r y ADM n)as DOM.
 pose proof(FivePIDFilteredSupport.LocalError.output_local _ _ DOM)as LOC.
 pose proof(integral_envelope s r y ADM(S n))as IE;pose proof(FilterError.output_uniform s r y ADM n)as DE.
 change(Rabs(real32(integral(O.set_desired(F.actual_state s r y n)(r n))(y n))-O.IReference s r y(S n))<=O.IEnvelope(S n))in IE.
 assert(ARGS:Rabs(O.C 256(filtered_components(O.set_desired(F.actual_state s r y n)(r n))(y n))-F.UReference s r y n)<=Rabs(real32(s 6%nat))*O.IEnvelope(S n)+Rabs(real32(s 7%nat))*(1137/1024)).
 { unfold F.UReference;eapply Rle_trans;[apply C_lipschitz;lra|].
   unfold filtered_components,real_error;cbn[O.set_desired].
   rewrite !Reference.actual_readonly by(simpl;auto 10).
   replace(real32(s 5%nat)*(real32(r n)-real32(y n))+real32(s 7%nat)*real32(filtered_derivative(O.set_desired(F.actual_state s r y n)(r n))(y n))+real32(s 6%nat)*real32(integral(O.set_desired(F.actual_state s r y n)(r n))(y n))+real32(s 8%nat)*real32(r n)-(real32(s 5%nat)*(real32(r n)-real32(y n))+real32(s 7%nat)*F.FReference s y n+real32(s 6%nat)*O.IReference s r y(S n)+real32(s 8%nat)*real32(r n)))with
   (real32(s 6%nat)*(real32(integral(O.set_desired(F.actual_state s r y n)(r n))(y n))-O.IReference s r y(S n))+real32(s 7%nat)*(real32(filtered_derivative(O.set_desired(F.actual_state s r y n)(r n))(y n))-F.FReference s y n))by ring.
   eapply Rle_trans;[apply Rabs_triang|];rewrite !Rabs_mult;apply Rplus_le_compat;apply Rmult_le_compat_l;try apply Rabs_pos;assumption. }
 unfold F.OutputEnvelope;apply Rmin_glb.
 - pose proof(FivePIDFilteredSupport.Numerics.num_output _ _(filtered_numerical _ _ DOM))as[FIN B].
   assert(R:Rabs(F.UReference s r y n)<=256)by(unfold F.UReference;apply C_range;lra).
   pose proof(abs_diff _ _ _ _ B R);lra.
 - pose proof(abs_trans_error _ _ _ _ _ LOC ARGS);lra.
Qed.
