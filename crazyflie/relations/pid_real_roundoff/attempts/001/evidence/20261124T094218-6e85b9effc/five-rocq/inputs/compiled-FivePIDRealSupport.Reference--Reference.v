From Stdlib Require Import List Reals ZArith Lia Lra Psatz.
From compcert Require Import Integers Floats.
From FivePIDSupport Require Import Contract Roundoff.
From FivePIDReal Require Import Spec.
From FivePIDRealSupport Require Import LocalError.
Import ListNotations.
Open Scope R_scope.
Definition Invariant(s:Snapshot):Prop:=
 Bounded(s 2%nat)16 /\Bounded(s 3%nat)64 /\
 (forall j,In j[5%nat;6%nat;7%nat;8%nat]->Bounded(s j)16) /\
 s 13%nat=li /\s 14%nat=lu /\s 15%nat=h /\
 (forall j,(j<23)%nat->finite32(s j)).
Lemma domain_invariant:forall s y,Domain s y->Invariant s.
Proof. unfold Domain,Invariant;tauto. Qed.
Lemma desired_invariant:forall s r,Invariant s->Bounded r 16->Invariant(set_desired s r).
Proof.
 intros s r[P[I[G[L[U[H F]]]]]]R;split;[exact P|];split;[exact I|];split.
 - intros j J;specialize(G j J);destruct J as[<-|[<-|[<-|[<-|[]]]]];exact G.
 - split;[exact L|];split;[exact U|];split;[exact H|];intros j J;destruct j;[exact(proj1 R)|apply F;exact J].
Qed.
Lemma input_domain:forall s r y,Invariant s->Bounded r 16->Bounded y 16->Domain(set_desired s r)y.
Proof. intros s r y INV R Y;split;[exact R|];split;[exact(proj1 INV)|];split;[exact(proj1(proj2 INV))|];destruct(desired_invariant s r INV R)as[P[I[G[L[U[H F]]]]]];exact(conj G(conj L(conj U(conj H(conj F Y))))). Qed.
Lemma updated_finite:forall s y,Domain s y->forall j,(j<23)%nat->finite32(updated s y j).
Proof.
 intros s y DOM;pose proof(domain_numerical s y DOM)as N.
 destruct DOM as[D[P[I[G[L[U[H[F Y]]]]]]]].
 destruct N as[[E EB][DE DEB][DR DRB][ST STB][RAW RAWB][NI NIB][NP NPB][ND NDB][NII NIIB][NFF NFFB][SP SPB][SPD SPDB][SPDI SPDIB][SPDF SPDFB][OUT OUTB]].
 intros j J;do 13(destruct j as[|j];[cbn[updated];first[assumption|exact(proj1 Y)|apply F;lia]|]);cbn[updated];apply F;exact J.
Qed.
Lemma updated_invariant:forall s y,Domain s y->Invariant(updated s y).
Proof.
 intros s y DOM;pose proof(domain_numerical s y DOM)as N;pose proof DOM as INPUT.
 destruct DOM as[D[P[I[G[L[U[H[F Y]]]]]]]].
 split;[exact Y|];split;[exact(num_integral _ _ N)|];split.
 - intros j J;specialize(G j J);destruct J as[<-|[<-|[<-|[<-|[]]]]];exact G.
 - split;[exact L|];split;[exact U|];split;[exact H|].
   apply updated_finite;exact INPUT.
Qed.
Theorem actual_invariant:forall s r y,Admissible s r y->forall n,Invariant(actual_state s r y n).
Proof.
 intros s r y[DOM INPUT]n;induction n as[|n IH].
 - exact(domain_invariant _ _ DOM).
 - cbn[actual_state];apply updated_invariant;apply input_domain;[exact IH|exact(proj1(INPUT n))|exact(proj2(INPUT n))].
Qed.
Theorem actual_domain:forall s r y,Admissible s r y->forall n,Domain(set_desired(actual_state s r y n)(r n))(y n).
Proof. intros s r y ADM n;apply input_domain;[apply actual_invariant;exact ADM|exact(proj1(proj2 ADM n))|exact(proj2(proj2 ADM n))]. Qed.
Lemma actual_readonly:forall s r y n j,In j[5%nat;6%nat;7%nat;8%nat;13%nat;14%nat;15%nat]->actual_state s r y n j=s j.
Proof.
 intros s r y n j J;induction n as[|n IH];[reflexivity|].
 cbn[actual_state];rewrite <-IH;destruct J as[<-|[<-|[<-|[<-|[<-|[<-|[<-|[]]]]]]]];reflexivity.
Qed.
Lemma actual_previous:forall s r y n,real32(actual_state s r y n 2%nat)=previous s y n.
Proof. intros s r y[|n];reflexivity. Qed.
Lemma reference_integral_bound:forall s r y,Admissible s r y->forall n,Rabs(IReference s r y n)<=64.
Proof. intros s r y[DOM INPUT][|n];[exact(proj2(proj1(proj2(proj2 DOM))))|cbn[IReference];apply C_range;lra]. Qed.
Lemma actual_integral_bound:forall s r y,Admissible s r y->forall n,Bounded(actual_state s r y n 3%nat)64.
Proof. intros;exact(proj1(proj2(actual_invariant _ _ _ H n))). Qed.
Theorem integral_accumulated:forall s r y,Admissible s r y->forall n,
 Rabs(real32(actual_state s r y n 3%nat)-IReference s r y n)<=INR n*deltaI.
Proof.
 intros s r y ADM n;induction n as[|n IH].
 - cbn[actual_state IReference INR];rewrite Rminus_diag_eq,Rabs_R0;unfold deltaI;lra.
 - pose proof(integral_local _ _(actual_domain s r y ADM n))as LOC.
   assert(OLD:Rabs(C 64(real32(actual_state s r y n 3%nat)+real32 h*real_error(set_desired(actual_state s r y n)(r n))(y n))-C 64(IReference s r y n+real32 h*(real32(r n)-real32(y n))))<=INR n*deltaI).
   { eapply Rle_trans;[apply C_lipschitz;lra|];unfold real_error;cbn[set_desired];replace(real32(actual_state s r y n 3%nat)+real32 h*(real32(r n)-real32(y n))-(IReference s r y n+real32 h*(real32(r n)-real32(y n))))with(real32(actual_state s r y n 3%nat)-IReference s r y n)by ring;exact IH. }
   pose proof(abs_trans_error _ _ _ _ _ LOC OLD)as B.
   cbn[actual_state updated IReference];rewrite S_INR;cbn[set_desired]in B;nra.
Qed.
Theorem integral_envelope:forall s r y,Admissible s r y->forall n,
 Rabs(real32(actual_state s r y n 3%nat)-IReference s r y n)<=IEnvelope n.
Proof.
 intros s r y ADM n;unfold IEnvelope;apply Rmin_glb.
 - pose proof(abs_diff _ _ _ _(proj2(actual_integral_bound s r y ADM n))(reference_integral_bound s r y ADM n));lra.
 - apply integral_accumulated;exact ADM.
Qed.
Theorem output_envelope:forall s r y,Admissible s r y->forall n,
 Rabs(real32(output(set_desired(actual_state s r y n)(r n))(y n))-UReference s r y n)<=
 Rmin 512(Rabs(real32(s 6%nat))*IEnvelope(S n)+deltaU).
Proof.
 intros s r y ADM n;pose proof(actual_domain s r y ADM n)as DOM.
 pose proof(output_local _ _ DOM)as LOC.
 pose proof(integral_envelope s r y ADM(S n))as IE.
 assert(ARGS:Rabs(C 256(real_components(set_desired(actual_state s r y n)(r n))(y n))-UReference s r y n)<=Rabs(real32(s 6%nat))*IEnvelope(S n)).
 { unfold UReference;eapply Rle_trans;[apply C_lipschitz;lra|].
   unfold real_components,real_error,real_derivative;cbn[set_desired].
   rewrite(actual_previous s r y n).
   rewrite !actual_readonly by(simpl;auto 10).
   replace(real32(s 5%nat)*(real32(r n)-real32(y n))+real32(s 7%nat)*(-(real32(y n)-previous s y n)/real32 h)+real32(s 6%nat)*real32(integral(set_desired(actual_state s r y n)(r n))(y n))+real32(s 8%nat)*real32(r n)-(real32(s 5%nat)*(real32(r n)-real32(y n))+real32(s 7%nat)*(-(real32(y n)-previous s y n)/real32 h)+real32(s 6%nat)*IReference s r y(S n)+real32(s 8%nat)*real32(r n)))with(real32(s 6%nat)*(real32(integral(set_desired(actual_state s r y n)(r n))(y n))-IReference s r y(S n)))by ring.
   rewrite Rabs_mult;apply Rmult_le_compat_l;[apply Rabs_pos|exact IE]. }
 apply Rmin_glb.
 - pose proof(num_output _ _(domain_numerical _ _ DOM))as[FIN B].
   assert(R:Rabs(UReference s r y n)<=256)by(unfold UReference;apply C_range;lra).
   pose proof(abs_diff _ _ _ _ B R);lra.
 - pose proof(abs_trans_error _ _ _ _ _ LOC ARGS);lra.
Qed.
Print Assumptions integral_envelope.
Print Assumptions output_envelope.
