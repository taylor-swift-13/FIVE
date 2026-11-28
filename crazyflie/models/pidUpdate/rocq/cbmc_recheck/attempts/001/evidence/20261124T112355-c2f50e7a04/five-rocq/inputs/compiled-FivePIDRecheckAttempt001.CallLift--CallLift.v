From Stdlib Require Import List.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csem Smallstep.
From FivePIDTerminationSupport Require Import TargetTermination.
From FivePIDRecheck Require Import Spec.
From FivePIDRecheckAttempt001 Require Import Tracked HelperRegions.
Fixpoint append_cont(base k:cont):cont:=match k with
 Kstop=>base|Kdo k=>Kdo(append_cont base k)|Kseq s k=>Kseq s(append_cont base k)|
 Kifthenelse a b k=>Kifthenelse a b(append_cont base k)|Kwhile1 a b k=>Kwhile1 a b(append_cont base k)|
 Kwhile2 a b k=>Kwhile2 a b(append_cont base k)|Kdowhile1 a b k=>Kdowhile1 a b(append_cont base k)|
 Kdowhile2 a b k=>Kdowhile2 a b(append_cont base k)|Kfor2 a b c k=>Kfor2 a b c(append_cont base k)|
 Kfor3 a b c k=>Kfor3 a b c(append_cont base k)|Kfor4 a b c k=>Kfor4 a b c(append_cont base k)|
 Kswitch1 s k=>Kswitch1 s(append_cont base k)|Kswitch2 k=>Kswitch2(append_cont base k)|
 Kreturn k=>Kreturn(append_cont base k)|Kcall f e C ty k=>Kcall f e C ty(append_cont base k)end.
Definition append_state(base:cont)(s:Csem.state):Csem.state:=match s with
 State f code k e m=>State f code(append_cont base k)e m|
 ExprState f a k e m=>ExprState f a(append_cont base k)e m|
 Callstate fd args k m=>Callstate fd args(append_cont base k)m|
 Returnstate v k m=>Returnstate v(append_cont base k)m|Stuckstate=>Stuckstate end.
Lemma append_call_cont:forall base k,is_call_cont base->call_cont(append_cont base k)=append_cont base(call_cont k).
Proof. intros base k BASE;induction k;cbn[append_cont call_cont];try assumption;try reflexivity;destruct base;cbn in BASE;try contradiction;reflexivity. Qed.
Lemma append_is_call:forall base k,is_call_cont base->(is_call_cont(append_cont base k)<->is_call_cont k).
Proof. intros base k BASE;destruct k;cbn[append_cont is_call_cont];tauto. Qed.
Lemma append_control:forall base s,SourceControl(append_state base s)<->SourceControl s.
Proof. intros base s;destruct s;reflexivity. Qed.
Lemma append_estep_inverse:forall ge base s t target,
 estep ge(append_state base s)t target->exists raw,target=append_state base raw/\estep ge s t raw.
Proof.
 intros ge base s t target STEP;destruct s;cbn[append_state]in STEP;inversion STEP;subst.
 all:lazymatch goal with
 | |-exists raw,ExprState ?fn ?a(append_cont ?bs ?k)?e ?m=append_state ?bs raw/\_=>exists(ExprState fn a k e m)
 | |-exists raw,Callstate ?fd ?args(Kcall ?fn ?e ?C ?ty(append_cont ?bs ?k))?m=append_state ?bs raw/\_=>exists(Callstate fd args(Kcall fn e C ty k)m)
 | |-exists raw,Stuckstate=append_state ?bs raw/\_=>exists Stuckstate end.
 all:split;[reflexivity|eauto using Csem.step_lred,Csem.step_rred,Csem.step_call,Csem.step_stuck].
Qed.

Local Hint Constructors Csem.sstep : core.
Lemma append_sstep_inverse:forall base s t target,
 is_call_cont base->source s->(forall v m,s<>Returnstate v Kstop m)->
 sstep Execution.ge(append_state base s)t target->
 exists raw,target=append_state base raw/\sstep Execution.ge s t raw.
Proof.
 intros base s t target BASE SRC NONFINAL STEP.
 destruct s as[f code k e m|f a k e m|fd args k m|v k m|];try destruct k;
 cbn[append_state append_cont]in STEP;cbn[source T.source_state]in SRC;
 repeat match goal with H:_/\_|-_=>destruct H end;
 try(exfalso;eapply NONFINAL;reflexivity).
 all:repeat match goal with CC:T.core_cont ?k|-_=>tryif is_var k then fail else(inversion CC;clear CC;subst)end.
 all:try(destruct base;cbn[is_call_cont]in BASE;try contradiction).
 all:inversion STEP;subst;cbn[T.core_stmt]in *;try contradiction.
 all:eexists;split;[shelve|eauto 12].
 Unshelve.
 all:cbn[append_state append_cont];try reflexivity;
 try(cbn[call_cont];rewrite append_call_cont by(simpl;exact I);reflexivity).
Qed.

Lemma append_estep_forward:forall ge base s t n,
 estep ge s t n->estep ge(append_state base s)t(append_state base n).
Proof. intros ge base s t n STEP;inversion STEP;subst;cbn[append_state append_cont];eauto using Csem.step_lred,Csem.step_rred,Csem.step_call,Csem.step_stuck. Qed.
Lemma append_sstep_forward:forall base s t n,is_call_cont base->source s->
 sstep Execution.ge s t n->sstep Execution.ge(append_state base s)t(append_state base n).
Proof.
 intros base s t n BASE SRC STEP;inversion STEP;subst;cbn[append_state append_cont];
 cbn[source T.source_state T.core_stmt]in SRC;repeat match goal with H:_/\_|-_=>destruct H end;try contradiction.
 all:try(rewrite <-append_call_cont by exact BASE).
 all:try solve[econstructor;eauto].
 all:try solve[eapply step_skip_call;[apply(proj2(append_is_call base k BASE));assumption|assumption]].
Qed.
Lemma append_step_forward:forall base s t n,is_call_cont base->source s->
 Csem.step Execution.ge s t n->Csem.step Execution.ge(append_state base s)t(append_state base n).
Proof. intros base s t n BASE SRC[ES|SS];[left;apply append_estep_forward;exact ES|right;eapply append_sstep_forward;eauto]. Qed.
Lemma append_step_inverse:forall base s t n,is_call_cont base->source s->
 (forall v m,s<>Returnstate v Kstop m)->Csem.step Execution.ge(append_state base s)t n->
 exists raw,n=append_state base raw/\Csem.step Execution.ge s t raw.
Proof.
 intros base s t n BASE SRC NONFINAL[ES|SS].
 - destruct(append_estep_inverse _ _ _ _ _ ES)as[raw[EQ STEP]];exists raw;split;[exact EQ|left;exact STEP].
 - destruct(append_sstep_inverse _ _ _ _ BASE SRC NONFINAL SS)as[raw[EQ STEP]];exists raw;split;[exact EQ|right;exact STEP].
Qed.
Theorem append_tracked:forall Q s,Tracked.total Execution.ge Q s->source s->forall base R,
 is_call_cont base->(forall v m,Q v m->Tracked.total Execution.ge R(Returnstate v base m))->
 Tracked.total Execution.ge R(append_state base s).
Proof.
 intros Q s TOTAL;induction TOTAL as[v m POST|s CONTROL EXISTS NEXT IH];intros SOURCE base R BASE END.
 - cbn[append_state append_cont];apply END;exact POST.
 - assert(NONFINAL:forall v m,s<>Returnstate v Kstop m).
   { intros v m EQ;subst s;destruct EXISTS as[t[n STEP]];eapply Total.final_nostep;exact STEP. }
   apply Tracked.next.
   + apply(proj2(append_control base s));exact CONTROL.
   + destruct EXISTS as[t[n STEP]];exists t,(append_state base n);apply append_step_forward;assumption.
   + intros t n STEP;destruct(append_step_inverse _ _ _ _ BASE SOURCE NONFINAL STEP)as[raw[EQ RAW]];subst n.
     apply(IH t raw RAW);[eapply source_step;eauto|exact BASE|exact END].
Qed.
Print Assumptions append_tracked.
