From Stdlib Require Import List.
From compcert Require Import Values Memory Events Ctypes Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDFiltered Require Import Spec.
Inductive total(ge:Csem.genv)(Q:val->mem->Prop):Csem.state->Prop:=
|final:forall v m,Q v m->total ge Q(Returnstate v Kstop m)
|next:forall s,SourceControl s->(exists t n,Csem.step ge s t n)->
 (forall t n,Csem.step ge s t n->total ge Q n)->total ge Q s.
Lemma current:forall ge Q s,total ge Q s->SourceControl s.
Proof. intros;inversion H;subst;[exact I|assumption]. Qed.
Lemma every_prefix:forall ge Q s t n,total ge Q s->star Csem.step ge s t n->SourceControl n.
Proof. intros ge Q s t n T PATH;revert T;induction PATH;intros T;[apply current with(ge:=ge)(Q:=Q);exact T|];inversion T;subst;[exfalso;eapply Total.final_nostep;eauto|eapply IHPATH;eauto]. Qed.
Lemma forget:forall ge Q s,total ge Q s->Total.total ge Q s.
Proof. intros ge Q s T;induction T;[constructor;assumption|apply Total.total_next;assumption]. Qed.
