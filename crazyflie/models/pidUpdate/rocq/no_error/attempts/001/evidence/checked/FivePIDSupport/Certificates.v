From Stdlib Require Import Classical List.
From compcert Require Import Values Memory Events Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveGuidanceAllOrder Require Import PhaseComposition.
Definition Certificate(ge:Csem.genv)(P Q:Csem.state->Prop):Prop:=
 (forall s,P s->Q s\/exists t next,Csem.step ge s t next/\P next) /\
 (forall s t next,P s->~Q s->Csem.step ge s t next->P next).
Lemma exact_certificate:forall ge P target,
 PhaseComposition.certificate ge P target->Certificate ge P(fun s=>s=target).
Proof. intros;exact H. Qed.
Lemma compose:forall ge P Q R D,
 Certificate ge P Q->Certificate ge R D->
 (forall s,Q s->R s)->Certificate ge(fun s=>P s\/R s)D.
Proof.
 intros ge P Q R D[PP PC][RP RC]ENTER;split.
 - intros s[PS|RS].
   + destruct(PP s PS)as[QS|[t[next[STEP PN]]]].
     * destruct(RP s(ENTER s QS))as[DS|[t[next[STEP RN]]]];[auto|].
       right;exists t,next;split;auto.
     * right;exists t,next;split;auto.
   + destruct(RP s RS)as[DS|[t[next[STEP RN]]]];[auto|].
     right;exists t,next;split;auto.
 - intros s t next[PS|RS]ND STEP.
   + destruct(classic(Q s))as[QS|NQ].
     * right;eapply RC;[apply ENTER;exact QS|exact ND|exact STEP].
     * left;eapply PC;eauto.
   + right;eapply RC;eauto.
Qed.
Lemma normal_terminal:forall ge v m t next,
 ~Csem.step ge(Returnstate v Kstop m)t next.
Proof. intros ge v m t next[ES|SS];[inversion ES|inversion SS]. Qed.
Lemma reachable:forall ge P Q initial,
 Certificate ge P Q->P initial->
 (forall s,Q s->exists v m,s=Returnstate v Kstop m)->
 forall t next,star Csem.step ge initial t next->P next.
Proof.
 intros ge P Q initial[PROG CLOSED]PI TERM t next PATH;revert PI.
 induction PATH;intros PI;[exact PI|apply IHPATH].
 destruct(classic(Q s1))as[Q1|NQ1].
 - destruct(TERM s1 Q1)as[v[m EQ]];subst s1;exfalso;eapply normal_terminal;exact H.
 - eapply CLOSED;eauto.
Qed.
Theorem no_error:forall ge P Q initial,
 Certificate ge P Q->P initial->
 (forall s,Q s->exists v m,s=Returnstate v Kstop m)->
 Obligations.no_error ge initial.
Proof.
 intros ge P Q initial CERT PI TERM t reached PATH[NR STOP].
 pose proof(reachable ge P Q initial CERT PI TERM t reached PATH)as PR.
 destruct(proj1 CERT reached PR)as[QR|[tr[next[STEP PN]]]].
 - apply NR;apply TERM;exact QR.
 - exact(STOP tr next STEP).
Qed.
Theorem return_exists:forall ge P Q initial,
 Certificate ge P Q->P initial->Acc(successor ge)initial->
 exists reached,Q reached.
Proof.
 intros ge P Q initial[PROG CLOSED]PI ACC;revert PI.
 induction ACC as[s ACC IH];intros PI.
 destruct(PROG s PI)as[QS|[t[next[STEP PN]]]].
 - exists s;exact QS.
 - apply(IH next);[exists t;exact STEP|exact PN].
Qed.
Theorem every_return:forall ge P Q initial,
 Certificate ge P Q->P initial->
 (forall s,Q s->exists v m,s=Returnstate v Kstop m)->
 forall t v mf,star Csem.step ge initial t(Returnstate v Kstop mf)->Q(Returnstate v Kstop mf).
Proof.
 intros ge P Q initial CERT PI TERM t v mf PATH.
 pose proof(reachable ge P Q initial CERT PI TERM t(Returnstate v Kstop mf)PATH)as PR.
 destruct(proj1 CERT _ PR)as[QR|[tr[next[STEP PN]]]];[exact QR|].
 exfalso;eapply normal_terminal;exact STEP.
Qed.
Print Assumptions no_error.
Print Assumptions return_exists.
Print Assumptions every_return.
