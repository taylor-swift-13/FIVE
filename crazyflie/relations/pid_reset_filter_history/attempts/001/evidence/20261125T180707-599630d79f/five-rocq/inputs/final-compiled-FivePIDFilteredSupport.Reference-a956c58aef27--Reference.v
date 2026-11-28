From Stdlib Require Import List Arith Lia Reals Lra Psatz FunctionalExtensionality.
From Flocq.Core Require Import Core.
From compcert Require Import Floats Integers.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract.
From FivePIDReal Require Import Spec.
From FivePIDRealSupport Require Import Reference.
From FiveLPReal Require Import Spec.
From FiveLPRealSupport Require Import Dynamics Errors Output.
From FivePIDFilteredSupport Require Import Contract Numerics LocalError.
From FivePIDFiltered Require Import Spec.
Import ListNotations.
Open Scope R_scope.
Module O:=FivePIDReal.Spec.
Module OR:=FivePIDRealSupport.Reference.
Module L:=FiveLPReal.Spec.
Module D:=FiveLPRealSupport.Dynamics.
Module F:=FivePIDFiltered.Spec.
Definition SameScalar(s t:Snapshot):Prop:=forall j,~In j[4%nat;11%nat;21%nat;22%nat]->s j=t j.
Lemma desired_same:forall s t r,SameScalar s t->SameScalar(O.set_desired s r)(O.set_desired t r).
Proof. intros s t r H[|j]N;[reflexivity|apply H;exact N]. Qed.
Lemma scalar_updated:forall s t y,SameScalar s t->SameScalar(filtered_updated s y)(updated t y).
Proof.
 intros s t y H j NO.
 let finish:=first[solve[exfalso;apply NO;cbn;auto 10]|cbv[filtered_updated updated error integral outP outI outFF];rewrite ?H by(cbn;intuition congruence);reflexivity]in
 do 23(destruct j as[|j];[finish|]);finish.
Qed.
Theorem actual_same:forall s r y n,SameScalar(F.actual_state s r y n)(O.actual_state s r y n).
Proof. intros s r y n;induction n;[intros j N;reflexivity|cbn[F.actual_state O.actual_state];apply scalar_updated;apply desired_same;exact IHn]. Qed.
Lemma derivative_same:forall s t y,SameScalar s t->derivative s y=derivative t y.
Proof. intros s t y H;unfold derivative;rewrite !H by(cbn;intuition congruence);reflexivity. Qed.
Definition derivative_input(s:Snapshot)(r y:nat->float32)(n:nat):float32:=derivative(O.set_desired(O.actual_state s r y n)(r n))(y n).
Lemma actual_derivative_input:forall s r y n,derivative(O.set_desired(F.actual_state s r y n)(r n))(y n)=derivative_input s r y n.
Proof. intros;apply derivative_same;apply desired_same;apply actual_same. Qed.
Lemma filter_desired:forall s r,filter_view(O.set_desired s r)=filter_view s.
Proof. intros;apply functional_extensionality;intro j;reflexivity. Qed.
Lemma filter_updated:forall s y,filter_view(filtered_updated s y)=lp_updated(filter_view s)(derivative s y).
Proof. intros;apply functional_extensionality;intro j;do 7(destruct j as[|j];[reflexivity|]);reflexivity. Qed.
Theorem actual_filter:forall s r y n,filter_view(F.actual_state s r y n)=L.actual_state(filter_view s)(derivative_input s r y)n.
Proof.
 intros s r y n;induction n;[reflexivity|change(filter_view(filtered_updated(O.set_desired(F.actual_state s r y n)(r n))(y n))=lp_updated(L.actual_state(filter_view s)(derivative_input s r y)n)(derivative_input s r y n))].
 rewrite filter_updated,actual_derivative_input,filter_desired,IHn;reflexivity.
Qed.
Theorem lp_admissible:forall s r y,F.Admissible s r y->L.Admissible(filter_view s)(derivative_input s r y).
Proof.
 intros s r y[ADM[CO[B1 B2]]];split;[exact CO|];split;[exact B1|];split;[exact B2|].
 intro n;exact(num_derivative _ _(domain_numerical _ _(OR.actual_domain s r y ADM n))).
Qed.
Theorem actual_integral_bound:forall s r y,F.Admissible s r y->forall n,Bounded(F.actual_state s r y n 3%nat)64.
Proof. intros s r y ADM n;rewrite actual_same by(cbn;intuition congruence);apply OR.actual_integral_bound;exact(proj1 ADM). Qed.
Theorem integral_envelope:forall s r y,F.Admissible s r y->forall n,Rabs(real32(F.actual_state s r y n 3%nat)-O.IReference s r y n)<=O.IEnvelope n.
Proof. intros s r y ADM n;rewrite actual_same by(cbn;intuition congruence);apply OR.integral_envelope;exact(proj1 ADM). Qed.
Theorem actual_delays:forall s r y,F.Admissible s r y->forall n,Bounded(F.actual_state s r y n 21%nat)262144/\Bounded(F.actual_state s r y n 22%nat)262144.
Proof.
 intros s r y ADM n;pose proof(D.actual_working _ _(lp_admissible s r y ADM)n)as[CO[B1 B2]];rewrite<-actual_filter in B1,B2;exact(conj B1 B2).
Qed.
Theorem actual_filter_output:forall s r y n,
 filtered_derivative(O.set_desired(F.actual_state s r y n)(r n))(y n)=L.actual_output(filter_view s)(derivative_input s r y)n.
Proof. intros;unfold filtered_derivative,L.actual_output;rewrite filter_desired,actual_derivative_input,actual_filter;reflexivity. Qed.
Theorem actual_filter_bound:forall s r y,F.Admissible s r y->forall n,
 Bounded(filtered_derivative(O.set_desired(F.actual_state s r y n)(r n))(y n))142336.
Proof. intros s r y ADM n;rewrite actual_filter_output;apply FiveLPRealSupport.Output.actual_output_bound;apply lp_admissible;exact ADM. Qed.
Theorem actual_D_bound:forall s r y,F.Admissible s r y->forall n,
 Bounded(filtered_outD(O.set_desired(F.actual_state s r y n)(r n))(y n))2277376.
Proof.
 intros s r y ADM n;pose proof(OR.actual_domain s r y(proj1 ADM)n)as DOM.
 pose proof(proj1(proj2(proj2(proj2 DOM)))7%nat ltac:(cbn;auto))as KD.
 pose proof(actual_filter_bound s r y ADM n)as FIL.
 unfold filtered_outD;eapply mul_exact_bound_large with(A:=16)(B:=142336);[|exact FIL|lra|lra|change(generic_format radix2(FLT_exp(-149)24)(IZR 2277376));apply FiveLPSupport.Numerics.generic_integer;lia].
 change(Bounded(F.actual_state s r y n 7%nat)16);rewrite actual_same by(cbn;intuition congruence);exact KD.
Qed.
Theorem actual_finite:forall s r y,F.Admissible s r y->forall n j,(j<23)%nat->finite32(F.actual_state s r y n j).
Proof.
 intros s r y ADM[|n]j J.
 - exact(proj1(proj2(proj2(proj2(proj2(proj2(proj2(proj2(proj1(proj1 ADM)))))))))j J).
 - pose proof(OR.actual_invariant s r y(proj1 ADM)(S n))as[PRE[INT[G[LI[LU[DT FIN]]]]]].
   destruct(Nat.eq_dec j 4)as[E4|N4];[subst j;exact(proj1(actual_filter_bound s r y ADM n))|].
   destruct(Nat.eq_dec j 11)as[E11|N11];[subst j;exact(proj1(actual_D_bound s r y ADM n))|].
   destruct(Nat.eq_dec j 21)as[E21|N21];[subst j;exact(proj1(proj1(actual_delays s r y ADM(S n))))|].
   destruct(Nat.eq_dec j 22)as[E22|N22];[subst j;exact(proj1(proj2(actual_delays s r y ADM(S n))))|].
   rewrite actual_same by(cbn;intuition congruence);apply FIN;exact J.
Qed.
Theorem actual_domain:forall s r y,F.Admissible s r y->forall n,FDomain(O.set_desired(F.actual_state s r y n)(r n))(y n).
Proof.
 intros s r y ADM n;pose proof(OR.actual_domain s r y(proj1 ADM)n)as DOM.
 pose proof(desired_same _ _(r n)(actual_same s r y n))as SAME.
 pose proof DOM as[DES[PRE[INT[G[LI[LU[DT[FIN Y]]]]]]]].
 split.
 - split;[exact DES|];split;[rewrite SAME by(cbn;intuition congruence);exact PRE|];split;[rewrite SAME by(cbn;intuition congruence);exact INT|];split.
   + intros j IN;rewrite SAME by(destruct IN as[<-|[<-|[<-|[<-|[]]]]];cbn;intuition congruence);apply G;exact IN.
   + split;[rewrite SAME by(cbn;intuition congruence);exact LI|];split;[rewrite SAME by(cbn;intuition congruence);exact LU|];split;[rewrite SAME by(cbn;intuition congruence);exact DT|];split.
     * intros[|j]J;[exact(proj1 DES)|apply actual_finite;[exact ADM|exact J]].
     * exact Y.
 - pose proof(D.actual_working _ _(lp_admissible s r y ADM)n)as[CO[B1 B2]].
   rewrite<-actual_filter in CO,B1,B2;rewrite filter_desired;exact(conj CO(conj B1 B2)).
Qed.
Theorem actual_readonly:forall s r y n j,In j[5%nat;6%nat;7%nat;8%nat;13%nat;14%nat;15%nat]->F.actual_state s r y n j=s j.
Proof. intros s r y n j IN;rewrite actual_same by(destruct IN as[<-|[<-|[<-|[<-|[<-|[<-|[<-|[]]]]]]]];cbn;intuition congruence);apply OR.actual_readonly;exact IN. Qed.
Theorem actual_previous:forall s r y n,real32(F.actual_state s r y n 2%nat)=O.previous s y n.
Proof. intros;rewrite actual_same by(cbn;intuition congruence);apply OR.actual_previous. Qed.
