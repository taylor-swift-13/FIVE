From Stdlib Require Import Reals Lra Psatz.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract.
From FiveLPReal Require Import Spec.
Open Scope R_scope.
Definition add(v w:Vec):Vec:=(fst v+fst w,snd v+snd w).
Definition sub(v w:Vec):Vec:=(fst v-fst w,snd v-snd w).
Definition embed(x:R):Vec:=(x,0).
Definition A(p q:R)(v:Vec):Vec:=(p*fst v-q*snd v,fst v).
Definition Box(p q:R):Prop:=47/50<=p<=189/200/\83/250<=q<=167/500.
Lemma source_box:forall s,Coefficients s->Box(pcoef s)(qcoef s).
Proof. intros s[P[Q REST]];unfold Box,pcoef,qcoef;auto. Qed.
Lemma norm_components:forall v,fst v<=fst v/\Rabs(fst v)<=norm v/\Rabs(snd v)<=norm v.
Proof. intros;repeat split;try lra;unfold norm;auto using Rmax_l,Rmax_r. Qed.
Lemma norm_nonneg:forall v,0<=norm v.
Proof. intro v;pose proof(Rabs_pos(fst v));pose proof(Rmax_l(Rabs(fst v))(Rabs(snd v)));unfold norm;lra. Qed.
Lemma norm_bound:forall v B,Rabs(fst v)<=B->Rabs(snd v)<=B->norm v<=B.
Proof. intros;unfold norm;apply Rmax_lub;assumption. Qed.
Lemma norm_coords:forall v B,norm v<=B->Rabs(fst v)<=B/\Rabs(snd v)<=B.
Proof. intros v B H;pose proof(Rmax_l(Rabs(fst v))(Rabs(snd v)));pose proof(Rmax_r(Rabs(fst v))(Rabs(snd v)));unfold norm in H;split;lra. Qed.
Lemma norm_add:forall v w,norm(add v w)<=norm v+norm w.
Proof. intros v w;apply norm_bound;cbn[add fst snd];destruct(norm_components v)as[_[V1 V2]];destruct(norm_components w)as[_[W1 W2]];eapply abs_pair;eauto. Qed.
Lemma norm_embed:forall x,norm(embed x)=Rabs x.
Proof. intros;unfold norm,embed;cbn[fst snd];rewrite Rabs_R0;apply Rmax_left;apply Rabs_pos. Qed.
Lemma abs_linear:forall a b v L,Rabs a+Rabs b<=L->Rabs(a*fst v+b*snd v)<=L*norm v.
Proof.
 intros a b v L H;destruct(norm_components v)as[_[V1 V2]];pose proof(norm_nonneg v)as NN.
 eapply Rle_trans;[apply Rabs_triang|];rewrite !Rabs_mult.
 pose proof(Rmult_le_compat_l(Rabs a)_ _(Rabs_pos a)V1)as P.
 pose proof(Rmult_le_compat_l(Rabs b)_ _(Rabs_pos b)V2)as Q.
 pose proof(Rmult_le_compat_r(norm v)_ _ NN H)as C;nra.
Qed.
Lemma norm_A:forall p q v,Box p q->norm(A p q v)<=(13/10)*norm v.
Proof.
 intros p q v[P Q];apply norm_bound;cbn[A fst snd].
 - replace(p*fst v-q*snd v)with(p*fst v+(-q)*snd v)by ring;apply abs_linear;rewrite Rabs_Ropp,!(Rabs_pos_eq)by lra;lra.
 - destruct(norm_components v)as[_[H _]];pose proof(norm_nonneg v);lra.
Qed.
Lemma norm_A2:forall p q v,Box p q->norm(A p q(A p q v))<=(13/10)*norm v.
Proof.
 intros p q v[P Q].
 assert(P2L:(47/50)*(47/50)<=p*p)by(apply Rmult_le_compat;lra).
 assert(P2U:p*p<=(189/200)*(189/200))by(apply Rmult_le_compat;lra).
 assert(PQU:p*q<=(189/200)*(167/500))by(apply Rmult_le_compat;lra).
 assert(PQ:0<=p*q)by(apply Rmult_le_pos;lra).
 apply norm_bound;cbn[A fst snd].
 - replace(p*(p*fst v-q*snd v)-q*fst v)with((p*p-q)*fst v+(-(p*q))*snd v)by ring.
   apply abs_linear;rewrite Rabs_Ropp,!(Rabs_pos_eq)by lra;lra.
 - replace(p*fst v-q*snd v)with(p*fst v+(-q)*snd v)by ring.
   apply abs_linear;rewrite Rabs_Ropp,!(Rabs_pos_eq)by lra;lra.
Qed.
Lemma norm_A3:forall p q v,Box p q->norm(A p q(A p q(A p q v)))<=(7/8)*norm v.
Proof.
 intros p q v[P Q].
 assert(P2L:(47/50)*(47/50)<=p*p)by(apply Rmult_le_compat;lra).
 assert(P2U:p*p<=(189/200)*(189/200))by(apply Rmult_le_compat;lra).
 assert(PP:0<=p*p)by nra.
 assert(P3U:p*p*p<=(189/200)*(189/200)*(189/200))by(apply Rmult_le_compat;try lra;exact P2U).
 assert(QPP:q*(p*p)<=(167/500)*((189/200)*(189/200)))by(apply Rmult_le_compat;lra).
 assert(PQL:(47/50)*(83/250)<=p*q)by(apply Rmult_le_compat;lra).
 assert(Q2L:(83/250)*(83/250)<=q*q)by(apply Rmult_le_compat;lra).
 assert(RPOS:0<=p*p*p-2*p*q).
 { replace(p*p*p-2*p*q)with(p*(p*p-2*q))by ring;apply Rmult_le_pos;lra. }
 assert(QPOS:0<=q*(p*p-q))by(apply Rmult_le_pos;lra).
 assert(PQPOS:0<=p*q)by(apply Rmult_le_pos;lra).
 assert(LOW:(83/250)*(1-189/200)<=q*(1-p))by(apply Rmult_le_compat;lra).
 apply norm_bound;cbn[A fst snd].
 - replace(p*(p*(p*fst v-q*snd v)-q*fst v)-q*(p*fst v-q*snd v))with((p*p*p-2*p*q)*fst v+(-(q*(p*p-q)))*snd v)by ring.
   apply abs_linear;rewrite Rabs_Ropp,!(Rabs_pos_eq)by lra;nra.
 - replace(p*(p*fst v-q*snd v)-q*fst v)with((p*p-q)*fst v+(-(p*q))*snd v)by ring.
   apply abs_linear;rewrite Rabs_Ropp,!(Rabs_pos_eq)by lra;nra.
Qed.
Lemma norm_A_embed:forall p q x,Box p q->norm(A p q(embed x))<=Rabs x.
Proof.
 intros p q x[P Q];apply norm_bound;cbn[A embed fst snd].
 - replace(p*x-q*0)with(p*x)by ring;rewrite Rabs_mult,(Rabs_pos_eq p)by lra;pose proof(Rabs_pos x);nra.
 - apply Rle_refl.
Qed.
Lemma norm_A2_embed:forall p q x,Box p q->norm(A p q(A p q(embed x)))<=Rabs x.
Proof.
 intros p q x[P Q].
 assert(P2L:(47/50)*(47/50)<=p*p)by(apply Rmult_le_compat;lra).
 assert(P2U:p*p<=(189/200)*(189/200))by(apply Rmult_le_compat;lra).
 apply norm_bound;cbn[A embed fst snd].
 - replace(p*(p*x-q*0)-q*x)with((p*p-q)*x)by ring;rewrite Rabs_mult,(Rabs_pos_eq(p*p-q))by lra;pose proof(Rabs_pos x);nra.
 - replace(p*x-q*0)with(p*x)by ring;rewrite Rabs_mult,(Rabs_pos_eq p)by lra;pose proof(Rabs_pos x);nra.
Qed.
Lemma A_add:forall p q v w,A p q(add v w)=add(A p q v)(A p q w).
Proof. intros p q[x y][z t];cbv[A add fst snd];f_equal;ring. Qed.
Lemma A_sub:forall p q v w,A p q(sub v w)=sub(A p q v)(A p q w).
Proof. intros p q[x y][z t];cbv[A sub fst snd];f_equal;ring. Qed.
Lemma step1_bound:forall p q v w,Box p q->norm(add(A p q v)(embed w))<=(13/10)*norm v+Rabs w.
Proof. intros;pose proof(norm_add(A p q v)(embed w));rewrite norm_embed in H0;pose proof(norm_A p q v H);lra. Qed.
Lemma step2_bound:forall p q v w1 w2,Box p q->norm(add(A p q(add(A p q v)(embed w1)))(embed w2))<=(13/10)*norm v+Rabs w1+Rabs w2.
Proof.
 intros p q v w1 w2 BOX;rewrite A_add.
 pose proof(norm_add(add(A p q(A p q v))(A p q(embed w1)))(embed w2))as H1.
 pose proof(norm_add(A p q(A p q v))(A p q(embed w1)))as H2.
 rewrite norm_embed in H1;pose proof(norm_A2 p q v BOX);pose proof(norm_A_embed p q w1 BOX);lra.
Qed.
Lemma step3_bound:forall p q v w1 w2 w3,Box p q->
 norm(add(A p q(add(A p q(add(A p q v)(embed w1)))(embed w2)))(embed w3))<=(7/8)*norm v+Rabs w1+Rabs w2+Rabs w3.
Proof.
 intros p q v w1 w2 w3 BOX;rewrite !A_add.
 pose proof(norm_add(add(add(A p q(A p q(A p q v)))(A p q(A p q(embed w1))))(A p q(embed w2)))(embed w3))as H1.
 pose proof(norm_add(add(A p q(A p q(A p q v)))(A p q(A p q(embed w1))))(A p q(embed w2)))as H2.
 pose proof(norm_add(A p q(A p q(A p q v)))(A p q(A p q(embed w1))))as H3.
 rewrite norm_embed in H1;pose proof(norm_A3 p q v BOX);pose proof(norm_A2_embed p q w1 BOX);pose proof(norm_A_embed p q w2 BOX);lra.
Qed.
