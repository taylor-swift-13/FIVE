From Stdlib Require Import Reals Lia Lra Psatz.
From compcert Require Import Floats.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract Numerics.
From FiveLPReal Require Import Spec.
From FiveLPRealSupport Require Import Linear LocalError Dynamics Errors.
Open Scope R_scope.
Lemma weighted_abs:forall a x B E,Rabs a<=B->Rabs x<=E->Rabs(a*x)<=B*E.
Proof. intros;rewrite Rabs_mult;pose proof(Rabs_pos a);pose proof(Rabs_pos x);nra. Qed.
Theorem actual_output_bound:forall initial input,Admissible initial input->forall k,Bounded(actual_output initial input k)142336.
Proof. intros initial input ADM k;apply num_output;apply lp_numerical;apply working_domain;[apply actual_working;exact ADM|exact(proj2(proj2(proj2 ADM)) k)]. Qed.
Theorem output_error:forall initial input,Admissible initial input->forall k,
 Rabs(real32(actual_output initial input k)-ideal_output initial input k)<=output_envelope k.
Proof.
 intros initial input ADM k.
 set(s:=actual_state initial input k).
 pose proof(actual_working initial input ADM k)as W.
 pose proof(output_local s(input k)(working_domain s(input k)W(proj2(proj2(proj2 ADM))k)))as LOCAL.
 pose proof(state_error initial input ADM k)as OLD.
 pose proof(state_error initial input ADM(S k))as NEW.
 destruct(norm_coords _ _ OLD)as[O1 O2];destruct(norm_coords _ _ NEW)as[N1 N2].
 change(Rabs(real32(s 5%nat)-fst(reference_state initial input k))<=state_envelope delta_state k)in O1.
 change(Rabs(real32(s 6%nat)-snd(reference_state initial input k))<=state_envelope delta_state k)in O2.
 change(Rabs(real32(raw s(input k))-fst(reference_step initial(reference_state initial input k)(real32(input k))))<=state_envelope delta_state(S k))in N1.
 destruct(lp_coeff_bounds s(proj1 W))as[A1[A2[B0[B1 B2]]]].
 pose proof(weighted_abs _ _ _ _(proj2 B0)N1)as T0.
 pose proof(weighted_abs _ _ _ _(proj2 B1)O1)as T1.
 pose proof(weighted_abs _ _ _ _(proj2 B2)O2)as T2.
 pose proof(abs_pair _ _ _ _ T0 T1)as T01;pose proof(abs_pair _ _ _ _ T01 T2)as TRANSPORT.
 assert(C2:real32(s 2%nat)=real32(initial 2%nat))by(unfold s;rewrite actual_coefficient by lia;reflexivity).
 assert(C3:real32(s 3%nat)=real32(initial 3%nat))by(unfold s;rewrite actual_coefficient by lia;reflexivity).
 assert(C4:real32(s 4%nat)=real32(initial 4%nat))by(unfold s;rewrite actual_coefficient by lia;reflexivity).
 unfold real_components in LOCAL.
 unfold actual_output,ideal_output,reference_output;fold s.
 eapply Rle_trans with(r2:=delta_output+((1/8)*state_envelope delta_state(S k)+(1/4)*state_envelope delta_state k+(1/8)*state_envelope delta_state k)).
 - replace(real32(lp_output s(input k))-(real32(initial 2%nat)*fst(reference_step initial(reference_state initial input k)(real32(input k)))+real32(initial 3%nat)*fst(reference_state initial input k)+real32(initial 4%nat)*snd(reference_state initial input k)))with
 ((real32(lp_output s(input k))-(real32(raw s(input k))*real32(s 2%nat)+real32(s 5%nat)*real32(s 3%nat)+real32(s 6%nat)*real32(s 4%nat)))+
 (real32(s 2%nat)*(real32(raw s(input k))-fst(reference_step initial(reference_state initial input k)(real32(input k))))+real32(s 3%nat)*(real32(s 5%nat)-fst(reference_state initial input k))+real32(s 4%nat)*(real32(s 6%nat)-snd(reference_state initial input k)))))by(rewrite C2,C3,C4;ring).
   apply abs_pair;assumption.
 - unfold output_envelope;lra.
Qed.
Theorem output_uniform:forall initial input,Admissible initial input->forall k,
 Rabs(real32(actual_output initial input k)-ideal_output initial input k)<=35/32.
Proof.
 intros initial input ADM k;eapply Rle_trans;[apply output_error;exact ADM|].
 pose proof(envelope_range delta_state k ltac:(unfold delta_state;lra));pose proof(envelope_range delta_state(S k)ltac:(unfold delta_state;lra));unfold output_envelope,delta_state,delta_output in *;lra.
Qed.
