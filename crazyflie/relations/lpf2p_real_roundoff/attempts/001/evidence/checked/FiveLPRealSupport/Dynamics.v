From Stdlib Require Import List Arith Lia Reals Lra Psatz.
From compcert Require Import Floats.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract Numerics.
From FiveLPReal Require Import Spec.
From FiveLPRealSupport Require Import Linear LocalError.
Open Scope R_scope.
Definition Working(s:Snapshot)(B:R):Prop:=Coefficients s/\Bounded(s 5%nat)B/\Bounded(s 6%nat)B.
Definition Well(s:Snapshot):Prop:=Coefficients s/\finite32(s 5%nat)/\finite32(s 6%nat).
Definition noise(s:Snapshot)(x:float32):R:=real32(raw s x)-fst(reference_step s(actual_vector s)(real32 x)).
Lemma update_coefficient:forall s x j,(j<5)%nat->lp_updated s x j=s j.
Proof. intros s x j J;do 5(destruct j as[|j];[reflexivity|]);lia. Qed.
Lemma coefficients_step:forall s x,Coefficients s->Coefficients(lp_updated s x).
Proof.
 intros s x[P[Q[B0[B1[B2 F]]]]];unfold Coefficients;refine(conj P(conj Q(conj B0(conj B1(conj B2 _))))).
 intros j J;rewrite update_coefficient by exact J;apply F;exact J.
Qed.
Lemma working_mono:forall s B C,Working s B->B<=C->Working s C.
Proof. intros s B C[CO[[F1 H1][F2 H2]]]LE;split;[exact CO|split;split;try assumption;lra]. Qed.
Lemma working_norm:forall s B,Working s B->norm(actual_vector s)<=B.
Proof. intros s B[CO[[F1 H1][F2 H2]]];apply norm_bound;cbn[actual_vector fst snd];assumption. Qed.
Lemma working_well:forall s B,Working s B->Well s.
Proof. intros s B[CO[[F1 H1][F2 H2]]];exact(conj CO(conj F1 F2)). Qed.
Lemma well_norm:forall s B,Well s->norm(actual_vector s)<=B->Working s B.
Proof. intros s B[CO[F1 F2]]N;destruct(norm_coords _ _ N)as[N1 N2];split;[exact CO|split;split;try assumption;exact N1||exact N2]. Qed.
Lemma working_domain:forall s x,Working s 262144->Bounded x 4096->LPDomain s x.
Proof. intros s x[CO[D1 D2]]X;exact(conj CO(conj D1(conj D2 X))). Qed.
Lemma well_step:forall s x,Working s 262144->Bounded x 4096->Well(lp_updated s x).
Proof.
 intros s x W X;pose proof(lp_numerical s x(working_domain s x W X))as N.
 destruct W as[CO[[F1 H1]D2]];split;[apply coefficients_step;exact CO|split].
 - exact(proj1(num_raw _ _ N)).
 - exact F1.
Qed.
Lemma noise_bound:forall s x,Working s 262144->Bounded x 4096->Rabs(noise s x)<=delta_state.
Proof. intros s x W X;exact(state_local s x(working_domain s x W X)). Qed.
Lemma state_equation:forall s x,
 actual_vector(lp_updated s x)=add(A(pcoef s)(qcoef s)(actual_vector s))(embed(real32 x+noise s x)).
Proof. intros;cbv[actual_vector lp_updated add A embed noise reference_step pcoef qcoef fst snd];apply f_equal2;ring. Qed.
Lemma forcing_bound:forall s x,Working s 262144->Bounded x 4096->Rabs(real32 x+noise s x)<=4096+delta_state.
Proof. intros s x W X;apply abs_pair;[exact(proj2 X)|apply noise_bound;assumption]. Qed.
Theorem three_step:forall s x0 x1 x2,
 Working s 131072->Bounded x0 4096->Bounded x1 4096->Bounded x2 4096->
 Working(lp_updated s x0)262144/\Working(lp_updated(lp_updated s x0)x1)262144/\
 Working(lp_updated(lp_updated(lp_updated s x0)x1)x2)131072.
Proof.
 intros s x0 x1 x2 W0 X0 X1 X2.
 pose proof(working_mono s 131072 262144 W0 ltac:(lra))as WS0.
 pose proof(working_norm _ _ W0)as N0;pose proof(source_box s(proj1 W0))as BOX.
 set(s1:=lp_updated s x0);set(s2:=lp_updated s1 x1);set(s3:=lp_updated s2 x2).
 assert(E1:actual_vector s1=add(A(pcoef s)(qcoef s)(actual_vector s))(embed(real32 x0+noise s x0)))by exact(state_equation s x0).
 pose proof(forcing_bound s x0 WS0 X0)as F0.
 assert(N1:norm(actual_vector s1)<=(13/10)*norm(actual_vector s)+Rabs(real32 x0+noise s x0)).
 { rewrite E1;apply step1_bound;exact BOX. }
 assert(W1:Working s1 262144).
 { apply well_norm;[apply well_step;assumption|unfold delta_state in F0;lra]. }
 assert(E2:actual_vector s2=add(A(pcoef s)(qcoef s)(actual_vector s1))(embed(real32 x1+noise s1 x1)))by exact(state_equation s1 x1).
 pose proof(forcing_bound s1 x1 W1 X1)as F1.
 assert(N2:norm(actual_vector s2)<=(13/10)*norm(actual_vector s)+Rabs(real32 x0+noise s x0)+Rabs(real32 x1+noise s1 x1)).
 { rewrite E2,E1;apply step2_bound;exact BOX. }
 assert(W2:Working s2 262144).
 { apply well_norm;[apply well_step;assumption|unfold delta_state in F0,F1;lra]. }
 assert(E3:actual_vector s3=add(A(pcoef s)(qcoef s)(actual_vector s2))(embed(real32 x2+noise s2 x2)))by exact(state_equation s2 x2).
 pose proof(forcing_bound s2 x2 W2 X2)as F2.
 assert(N3:norm(actual_vector s3)<=(7/8)*norm(actual_vector s)+Rabs(real32 x0+noise s x0)+Rabs(real32 x1+noise s1 x1)+Rabs(real32 x2+noise s2 x2)).
 { rewrite E3,E2,E1;apply step3_bound;exact BOX. }
 assert(W3:Working s3 131072).
 { apply well_norm;[apply well_step;assumption|unfold delta_state in F0,F1,F2;lra]. }
 exact(conj W1(conj W2 W3)).
Qed.
Lemma actual_state_step:forall initial input n,actual_state initial input(S n)=lp_updated(actual_state initial input n)(input n).
Proof. reflexivity. Qed.
Lemma actual_coefficient:forall initial input n j,(j<5)%nat->actual_state initial input n j=initial j.
Proof. intros initial input n;induction n;intros j J;[reflexivity|rewrite actual_state_step,update_coefficient by exact J;apply IHn;exact J]. Qed.
Theorem block_invariant:forall initial input,Admissible initial input->forall m,Working(actual_state initial input(3*m)%nat)131072.
Proof.
 intros initial input ADM;destruct ADM as[CO[D1[D2 INPUT]]];induction m as[|m IH].
 - exact(conj CO(conj D1 D2)).
 - pose proof(three_step(actual_state initial input(3*m)%nat)(input(3*m)%nat)(input(S(3*m))%nat)(input(S(S(3*m)))%nat)IH(INPUT _)(INPUT _)(INPUT _))as[W1[W2 W3]].
   replace(3*S m)%nat with(S(S(S(3*m))))%nat by lia;rewrite !actual_state_step;exact W3.
Qed.
Theorem actual_working:forall initial input,Admissible initial input->forall n,Working(actual_state initial input n)262144.
Proof.
 intros initial input ADM n;pose proof ADM as[CO[D1[D2 INPUT]]].
 pose proof(block_invariant initial input ADM(Nat.div n 3))as W0.
 pose proof(three_step(actual_state initial input(3*(Nat.div n 3))%nat)(input(3*(Nat.div n 3))%nat)(input(S(3*(Nat.div n 3)))%nat)(input(S(S(3*(Nat.div n 3))))%nat)W0(INPUT _)(INPUT _)(INPUT _))as[W1[W2 W3]].
 pose proof(Nat.div_mod n 3 ltac:(lia))as EQ;pose proof(Nat.mod_upper_bound n 3 ltac:(lia))as REM.
 destruct(Nat.modulo n 3)as[|[|[|r]]]eqn:PHASE;try lia.
 - replace n with(3*(Nat.div n 3))%nat by lia;eapply working_mono;[exact W0|lra].
 - replace n with(S(3*(Nat.div n 3)))%nat by lia;rewrite actual_state_step;exact W1.
 - replace n with(S(S(3*(Nat.div n 3))))%nat by lia;rewrite !actual_state_step;exact W2.
Qed.
Theorem all_noise_bounded:forall initial input,Admissible initial input->forall n,
 Rabs(noise(actual_state initial input n)(input n))<=delta_state.
Proof. intros initial input ADM n;apply noise_bound;[apply actual_working;exact ADM|destruct ADM as[CO[D1[D2 INPUT]]];apply INPUT]. Qed.
