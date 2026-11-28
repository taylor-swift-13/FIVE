From Stdlib Require Import Arith Lia Reals Lra Psatz.
From compcert Require Import Floats.
From FivePIDSupport Require Import Contract.
From FiveLPSupport Require Import Contract.
From FiveLPReal Require Import Spec.
From FiveLPRealSupport Require Import Linear LocalError Dynamics.
Open Scope R_scope.
Lemma norm_zero:norm(0,0)=0.
Proof. unfold norm;cbn[fst snd];rewrite Rabs_R0;apply Rmax_left;lra. Qed.
Lemma block_zero:forall d,block_envelope d 0=0.
Proof. intros;unfold block_envelope;cbn[pow];ring. Qed.
Lemma block_next:forall d m,block_envelope d(S m)=(7/8)*block_envelope d m+3*d.
Proof. intros;unfold block_envelope;cbn[pow];field. Qed.
Lemma block_range:forall d m,0<=d->0<=block_envelope d m<=24*d.
Proof.
 intros d m D;assert(P:0<=(7/8)^m<=1)by(induction m;cbn[pow];nra).
 unfold block_envelope;split.
 - apply Rmult_le_pos;lra.
 - pose proof(Rmult_le_pos d((7/8)^m)D(proj1 P));nra.
Qed.
Lemma envelope_range:forall d n,0<=d->0<=state_envelope d n<=34*d.
Proof.
 intros d n D;unfold state_envelope;pose proof(block_range d(Nat.div n 3)D);destruct(Nat.modulo n 3)as[|[|r]];cbv beta iota zeta;lra.
Qed.
Section GENERIC.
Variables(p q d:R)(v:nat->Vec)(rho:nat->R).
Hypothesis BOX:Box p q.
Hypothesis D:0<=d.
Hypothesis ZERO:v 0%nat=(0,0).
Hypothesis REC:forall n,v(S n)=add(A p q(v n))(embed(rho n)).
Hypothesis NOISE:forall n,Rabs(rho n)<=d.
Lemma error_blocks:forall m,norm(v(3*m)%nat)<=block_envelope d m.
Proof.
 induction m as[|m IH].
 - change(norm(v 0%nat)<=block_envelope d 0);rewrite ZERO,norm_zero,block_zero;lra.
 - replace(3*S m)%nat with(S(S(S(3*m))))%nat by lia;rewrite !REC.
   eapply Rle_trans;[apply step3_bound;exact BOX|].
   pose proof(NOISE(3*m)%nat);pose proof(NOISE(S(3*m))%nat);pose proof(NOISE(S(S(3*m)))%nat);rewrite block_next;lra.
Qed.
Theorem error_envelope:forall n,norm(v n)<=state_envelope d n.
Proof.
 intro n;unfold state_envelope;remember(Nat.div n 3)as m eqn:DIV;pose proof(error_blocks m)as BLOCK.
 pose proof(Nat.div_mod n 3 ltac:(lia))as EQ;rewrite <-DIV in EQ;pose proof(Nat.mod_upper_bound n 3 ltac:(lia))as REM.
 destruct(Nat.modulo n 3)as[|[|[|r]]]eqn:PHASE;try lia.
 - replace n with(3*m)%nat by lia;exact BLOCK.
 - replace n with(S(3*m))%nat by lia;rewrite REC;eapply Rle_trans;[apply step1_bound;exact BOX|];pose proof(NOISE(3*m)%nat);lra.
 - replace n with(S(S(3*m)))%nat by lia;rewrite !REC;eapply Rle_trans;[apply step2_bound;exact BOX|];pose proof(NOISE(3*m)%nat);pose proof(NOISE(S(3*m))%nat);lra.
Qed.
End GENERIC.
Definition error_state(initial:Snapshot)(input:nat->float32)(n:nat):Vec:=sub(actual_vector(actual_state initial input n))(reference_state initial input n).
Lemma reference_forced:forall s v x,reference_step s v x=add(A(pcoef s)(qcoef s)v)(embed x).
Proof. intros s[a b]x;cbv[reference_step add A embed fst snd];apply f_equal2;ring. Qed.
Lemma subtract_forced:forall p q c r x e,
 sub(add(A p q c)(embed(x+e)))(add(A p q r)(embed x))=add(A p q(sub c r))(embed e).
Proof. intros p q[a b][c f]x e;cbv[sub add A embed fst snd];apply f_equal2;ring. Qed.
Lemma error_zero:forall initial input,error_state initial input 0%nat=(0,0).
Proof. intros;cbv[error_state actual_state reference_state sub fst snd];apply f_equal2;ring. Qed.
Lemma actual_p:forall initial input n,pcoef(actual_state initial input n)=pcoef initial.
Proof. intros;unfold pcoef;rewrite actual_coefficient by lia;reflexivity. Qed.
Lemma actual_q:forall initial input n,qcoef(actual_state initial input n)=qcoef initial.
Proof. intros;unfold qcoef;rewrite actual_coefficient by lia;reflexivity. Qed.
Theorem error_recursion:forall initial input n,
 error_state initial input(S n)=add(A(pcoef initial)(qcoef initial)(error_state initial input n))(embed(noise(actual_state initial input n)(input n))).
Proof.
 intros initial input n;unfold error_state.
 change(sub(actual_vector(lp_updated(actual_state initial input n)(input n)))(reference_step initial(reference_state initial input n)(real32(input n)))=add(A(pcoef initial)(qcoef initial)(sub(actual_vector(actual_state initial input n))(reference_state initial input n)))(embed(noise(actual_state initial input n)(input n)))).
 rewrite state_equation,actual_p,actual_q,reference_forced;apply subtract_forced.
Qed.
Theorem state_error:forall initial input,Admissible initial input->forall n,
 distance(actual_vector(actual_state initial input n))(reference_state initial input n)<=state_envelope delta_state n.
Proof.
 intros initial input ADM n;change(norm(error_state initial input n)<=state_envelope delta_state n).
 eapply error_envelope with(p:=pcoef initial)(q:=qcoef initial)(rho:=fun n=>noise(actual_state initial input n)(input n)).
 - apply source_box;exact(proj1 ADM).
 - unfold delta_state;lra.
 - apply error_zero.
 - apply error_recursion.
 - apply all_noise_bounded;exact ADM.
Qed.
Theorem state_uniform:forall initial input,Admissible initial input->forall n,
 distance(actual_vector(actual_state initial input n))(reference_state initial input n)<=17/8.
Proof. intros initial input ADM n;eapply Rle_trans;[apply state_error;exact ADM|];pose proof(envelope_range delta_state n ltac:(unfold delta_state;lra));unfold delta_state in *;lra. Qed.
Lemma reference_norm:forall c r,norm r<=norm c+norm(sub c r).
Proof.
 intros c r;destruct(norm_components c)as[C1 C2];destruct(norm_components(sub c r))as[E1 E2];apply norm_bound.
 - cbn[sub fst snd]in E1;pose proof(Rabs_triang(fst c)(-(fst c-fst r)))as T;rewrite Rabs_Ropp in T;replace(fst c+-(fst c-fst r))with(fst r)in T by ring;lra.
 - cbn[sub fst snd]in E2;pose proof(Rabs_triang(snd c)(-(snd c-snd r)))as T;rewrite Rabs_Ropp in T;replace(snd c+-(snd c-snd r))with(snd r)in T by ring;lra.
Qed.
Theorem real_state_bounded:forall initial input,Admissible initial input->forall n,norm(reference_state initial input n)<=262144+17/8.
Proof.
 intros initial input ADM n;pose proof(reference_norm(actual_vector(actual_state initial input n))(reference_state initial input n)).
 pose proof(working_norm _ _ (actual_working initial input ADM n)).
 pose proof(state_uniform initial input ADM n);change(norm(sub(actual_vector(actual_state initial input n))(reference_state initial input n))<=17/8)in H1;lra.
Qed.
