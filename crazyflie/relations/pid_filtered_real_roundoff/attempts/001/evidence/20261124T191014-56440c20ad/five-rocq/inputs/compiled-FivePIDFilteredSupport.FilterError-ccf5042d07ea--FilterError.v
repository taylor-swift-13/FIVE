From Stdlib Require Import Reals Arith Lia Lra Psatz.
From compcert Require Import Floats.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract Numerics.
From FivePIDReal Require Import Spec.
From FivePIDRealSupport Require Import LocalError Reference.
From FiveLPReal Require Import Spec.
From FiveLPRealSupport Require Import Linear LocalError Dynamics Errors Output.
From FivePIDFilteredSupport Require Import Contract Numerics LocalError Reference.
From FivePIDFiltered Require Import Spec.
Open Scope R_scope.
Module O:=FivePIDReal.Spec.
Module OR:=FivePIDRealSupport.Reference.
Module L:=FiveLPReal.Spec.
Module D:=FiveLPRealSupport.Dynamics.
Module ER:=FiveLPRealSupport.Errors.
Module F:=FivePIDFiltered.Spec.
Definition cstate(s:Snapshot)(r y:nat->float32)(n:nat):Snapshot:=L.actual_state(filter_view s)(derivative_input s r y)n.
Definition rho(s:Snapshot)(r y:nat->float32)(n:nat):R:=D.noise(cstate s r y n)(derivative_input s r y n)+(real32(derivative_input s r y n)-F.DReference s y n).
Lemma input_error:forall s r y,F.Admissible s r y->forall n,Rabs(real32(derivative_input s r y n)-F.DReference s y n)<=1/1024.
Proof.
 intros s r y ADM n;pose proof(FivePIDFilteredSupport.LocalError.derivative_input_error _ _(OR.actual_domain s r y(proj1 ADM)n))as H.
 unfold derivative_input,F.DReference,FivePIDRealSupport.LocalError.real_derivative in *;cbn[O.set_desired]in H;rewrite OR.actual_previous in H;exact H.
Qed.
Lemma noise_bound:forall s r y,F.Admissible s r y->forall n,Rabs(rho s r y n)<=F.delta_combined.
Proof.
 intros s r y ADM n;pose proof(D.all_noise_bounded _ _(lp_admissible s r y ADM)n)as N;pose proof(input_error s r y ADM n)as I.
 unfold rho,cstate;pose proof(abs_pair _ _ _ _ N I);unfold L.delta_state,F.delta_combined in *;lra.
Qed.
Definition error_state(s:Snapshot)(r y:nat->float32)(n:nat):L.Vec:=sub(L.actual_vector(cstate s r y n))(F.FilterReference s y n).
Lemma error_zero:forall s r y,error_state s r y 0%nat=(0,0).
Proof. intros;cbv[error_state cstate L.actual_state F.FilterReference L.actual_vector sub fst snd];apply f_equal2;ring. Qed.
Lemma error_recursion:forall s r y n,error_state s r y(S n)=add(A(L.pcoef(filter_view s))(L.qcoef(filter_view s))(error_state s r y n))(embed(rho s r y n)).
Proof.
 intros s r y n;unfold error_state,cstate.
 change(sub(L.actual_vector(lp_updated(L.actual_state(filter_view s)(derivative_input s r y)n)(derivative_input s r y n)))(L.reference_step(filter_view s)(F.FilterReference s y n)(F.DReference s y n))=add(A(L.pcoef(filter_view s))(L.qcoef(filter_view s))(sub(L.actual_vector(L.actual_state(filter_view s)(derivative_input s r y)n))(F.FilterReference s y n)))(embed(rho s r y n))).
 rewrite D.state_equation,ER.actual_p,ER.actual_q,ER.reference_forced.
 replace(real32(derivative_input s r y n)+D.noise(L.actual_state(filter_view s)(derivative_input s r y)n)(derivative_input s r y n))with(F.DReference s y n+rho s r y n)by(unfold rho,cstate;ring).
 apply ER.subtract_forced.
Qed.
Theorem state_error:forall s r y,F.Admissible s r y->forall n,
 L.distance(L.actual_vector(filter_view(F.actual_state s r y n)))(F.FilterReference s y n)<=L.state_envelope F.delta_combined n.
Proof.
 intros s r y ADM n;rewrite actual_filter;change(L.norm(error_state s r y n)<=L.state_envelope F.delta_combined n).
 eapply ER.error_envelope with(p:=L.pcoef(filter_view s))(q:=L.qcoef(filter_view s))(rho:=rho s r y).
 - apply source_box;exact(proj1(proj2 ADM)).
 - unfold F.delta_combined;lra.
 - apply error_zero.
 - apply error_recursion.
 - apply noise_bound;exact ADM.
Qed.
Theorem state_uniform:forall s r y,F.Admissible s r y->forall n,
 L.distance(L.actual_vector(filter_view(F.actual_state s r y n)))(F.FilterReference s y n)<=1105/512.
Proof. intros s r y ADM n;eapply Rle_trans;[apply state_error;exact ADM|];pose proof(ER.envelope_range F.delta_combined n ltac:(unfold F.delta_combined;lra));unfold F.delta_combined in *;lra. Qed.
Theorem output_error:forall initial r y,F.Admissible initial r y->forall k,
 Rabs(real32(filtered_derivative(O.set_desired(F.actual_state initial r y k)(r k))(y k))-F.FReference initial y k)<=F.FilterEnvelope k.
Proof.
 intros initial r y ADM k;rewrite actual_filter_output.
 set(s:=cstate initial r y k);set(x:=derivative_input initial r y k).
 pose proof(D.actual_working _ _(lp_admissible initial r y ADM)k)as W.
 pose proof(FiveLPRealSupport.LocalError.output_local s x(D.working_domain s x W(proj2(proj2(proj2(lp_admissible initial r y ADM)))k)))as LOCAL.
 pose proof(state_error initial r y ADM k)as OLD;pose proof(state_error initial r y ADM(S k))as NEW.
 rewrite actual_filter in OLD,NEW;destruct(norm_coords _ _ OLD)as[O1 O2];destruct(norm_coords _ _ NEW)as[N1 N2].
 change(Rabs(real32(s 5%nat)-fst(F.FilterReference initial y k))<=L.state_envelope F.delta_combined k)in O1.
 change(Rabs(real32(s 6%nat)-snd(F.FilterReference initial y k))<=L.state_envelope F.delta_combined k)in O2.
 change(Rabs(real32(raw s x)-fst(L.reference_step(filter_view initial)(F.FilterReference initial y k)(F.DReference initial y k))))<=L.state_envelope F.delta_combined(S k))in N1.
 destruct(lp_coeff_bounds s(proj1 W))as[A1[A2[B0[B1 B2]]]].
 pose proof(FiveLPRealSupport.Output.weighted_abs _ _ _ _(proj2 B0)N1)as T0.
 pose proof(FiveLPRealSupport.Output.weighted_abs _ _ _ _(proj2 B1)O1)as T1.
 pose proof(FiveLPRealSupport.Output.weighted_abs _ _ _ _(proj2 B2)O2)as T2.
 pose proof(abs_pair _ _ _ _ T0 T1)as T01;pose proof(abs_pair _ _ _ _ T01 T2)as TRANSPORT.
 assert(C2:real32(s 2%nat)=real32(filter_view initial 2%nat))by(unfold s,cstate;rewrite D.actual_coefficient by lia;reflexivity).
 assert(C3:real32(s 3%nat)=real32(filter_view initial 3%nat))by(unfold s,cstate;rewrite D.actual_coefficient by lia;reflexivity).
 assert(C4:real32(s 4%nat)=real32(filter_view initial 4%nat))by(unfold s,cstate;rewrite D.actual_coefficient by lia;reflexivity).
 unfold FiveLPRealSupport.LocalError.real_components in LOCAL.
 change(Rabs(real32(lp_output s x)-F.FReference initial y k)<=F.FilterEnvelope k).
 unfold F.FReference,L.reference_output.
 eapply Rle_trans with(r2:=L.delta_output+((1/8)*L.state_envelope F.delta_combined(S k)+(1/4)*L.state_envelope F.delta_combined k+(1/8)*L.state_envelope F.delta_combined k)).
 - replace(real32(lp_output s x)-(real32(filter_view initial 2%nat)*fst(L.reference_step(filter_view initial)(F.FilterReference initial y k)(F.DReference initial y k))+real32(filter_view initial 3%nat)*fst(F.FilterReference initial y k)+real32(filter_view initial 4%nat)*snd(F.FilterReference initial y k)))with
 ((real32(lp_output s x)-(real32(raw s x)*real32(s 2%nat)+real32(s 5%nat)*real32(s 3%nat)+real32(s 6%nat)*real32(s 4%nat)))+
 (real32(s 2%nat)*(real32(raw s x)-fst(L.reference_step(filter_view initial)(F.FilterReference initial y k)(F.DReference initial y k))))+real32(s 3%nat)*(real32(s 5%nat)-fst(F.FilterReference initial y k))+real32(s 4%nat)*(real32(s 6%nat)-snd(F.FilterReference initial y k))))by(rewrite C2,C3,C4;ring).
   apply abs_pair;assumption.
 - unfold F.FilterEnvelope,L.delta_output;lra.
Qed.
Theorem output_uniform:forall initial r y,F.Admissible initial r y->forall k,
 Rabs(real32(filtered_derivative(O.set_desired(F.actual_state initial r y k)(r k))(y k))-F.FReference initial y k)<=1137/1024.
Proof.
 intros initial r y ADM k;eapply Rle_trans;[apply output_error;exact ADM|].
 pose proof(ER.envelope_range F.delta_combined k ltac:(unfold F.delta_combined;lra));pose proof(ER.envelope_range F.delta_combined(S k)ltac:(unfold F.delta_combined;lra));unfold F.FilterEnvelope,F.delta_combined in *;lra.
Qed.
