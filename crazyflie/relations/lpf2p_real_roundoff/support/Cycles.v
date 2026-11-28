From Stdlib Require Import List Reals ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Memory Chain.
From FiveLPSupport Require Import Contract Chain.
From FiveLPReal Require Import Spec.
From FiveLPRealSupport Require Import Linear Dynamics Errors Output.
Import ListNotations.
Local Open Scope Z_scope.
Definition ValidBlocks(m mf:mem):Prop:=forall bb,Mem.valid_block m bb->Mem.valid_block mf bb.
Lemma frame_trans:forall m0 m1 m2 b p,
 ValidBlocks m0 m1->Frame m0 m1 b p lp_dirty->Frame m1 m2 b p lp_dirty->Frame m0 m2 b p lp_dirty.
Proof. intros m0 m1 m2 b p V F G bb z VB OUT;rewrite G by auto;apply F;auto. Qed.
Fixpoint actual_values(initial:Snapshot)(input:nat->float32)(n:nat):list val:=
 match n with O=>[]|S k=>actual_values initial input k++[Vsingle(actual_output initial input k)]end.
Lemma actual_values_length:forall s input n,length(actual_values s input n)=n.
Proof. intros s input n;induction n;cbn[actual_values];[reflexivity|rewrite app_length,IHn;cbn;lia]. Qed.
Lemma actual_values_nth:forall s input n k,(k<n)%nat->nth_error(actual_values s input n)k=Some(Vsingle(actual_output s input k)).
Proof.
 intros s input n;induction n as[|n IH];intros k K;[lia|].
 cbn[actual_values];destruct(Nat.lt_ge_cases k n)as[LT|GE].
 - rewrite nth_error_app1 by(rewrite actual_values_length;exact LT);apply IH;exact LT.
 - assert(k=n)by lia;subst k;rewrite nth_error_app2 by(rewrite actual_values_length;lia);rewrite actual_values_length,Nat.sub_diag;reflexivity.
Qed.
Lemma actual_domain:forall s input,Admissible s input->forall n,LPDomain(actual_state s input n)(input n).
Proof. intros s input ADM n;apply working_domain;[apply actual_working;exact ADM|exact(proj2(proj2(proj2 ADM))n)]. Qed.
Theorem driver_summary:forall b p input n m0 values mf,Driver b p input n m0 values mf->forall s,
 Admissible s input->LPMemory m0 b p s->
 LPMemory mf b p(actual_state s input n)/\values=actual_values s input n/\Frame m0 mf b p lp_dirty/\ValidBlocks m0 mf.
Proof.
 intros b p input n m0 values mf RUN;induction RUN as[m|n m0 before outputs v after RUN IH CALL];intros s ADM INIT.
 - split;[exact INIT|];split;[reflexivity|];split;[apply Memory.frame_refl|intros bb V;exact V].
 - destruct(IH s ADM INIT)as[READY[VALUES[FRAME VALID]]].
   pose proof(lp_call_total b p _ _ before READY(actual_domain s input ADM n))as TOTAL.
   destruct CALL as[t PATH].
   pose proof(Total.total_result _ _ _ _ _ _ TOTAL PATH)as[VALUE[OBJECT[CALLFRAME CALLVALID]]].
   split;[exact OBJECT|];split;[subst v;cbn[actual_values];rewrite VALUES;reflexivity|].
   split;[eapply frame_trans;eauto|intros bb VB;apply CALLVALID;apply VALID;exact VB].
Qed.
Theorem driver_exists:forall s input b p m0,Admissible s input->LPMemory m0 b p s->forall n,
 exists mf,Driver b p input n m0(actual_values s input n)mf/\LPMemory mf b p(actual_state s input n).
Proof.
 intros s input b p m0 ADM INIT n;induction n as[|n IH].
 - exists m0;split;[constructor|exact INIT].
 - destruct IH as[before[RUN READY]].
   destruct(FivePIDSupport.Chain.total_return_exists _ _ _(lp_call_total b p _ _ before READY(actual_domain s input ADM n)))as[v[mf[t[PATH[VALUE[OBJECT[FRAME VALID]]]]]]].
   exists mf;split;[|exact OBJECT].
   cbn[actual_values];unfold actual_output;rewrite <-VALUE;eapply driver_step;[exact RUN|exists t;exact PATH].
Qed.
Theorem summary_observed:forall s input n b p m0 values mf,
 Admissible s input->LPMemory mf b p(actual_state s input n)->values=actual_values s input n->
 Frame m0 mf b p lp_dirty->ValidBlocks m0 mf->Observed s input b p n m0 values mf.
Proof.
 intros s input n b p m0 values mf ADM MEM VALUES FRAME VALID;subst values.
 pose proof(actual_working s input ADM n)as[CO[D1 D2]].
 unfold Observed;refine(conj MEM(conj FRAME(conj VALID(conj (actual_values_length s input n)(conj D1(conj D2 _)))))).
 split;[apply state_error;exact ADM|];split;[apply state_uniform;exact ADM|];split;[apply real_state_bounded;exact ADM|].
 intros k K;split;[apply actual_values_nth;exact K|];split;[apply actual_output_bound;exact ADM|];split;[apply output_error;exact ADM|apply output_uniform;exact ADM].
Qed.
Theorem every_execution:EveryExecution.
Proof.
 intros s input b p m0 ADM INIT n values mf RUN.
 destruct(driver_summary _ _ _ _ _ _ _ RUN s ADM INIT)as[MEM[VALUES[FRAME VALID]]];eapply summary_observed;eauto.
Qed.
Theorem execution_exists:ExecutionExists.
Proof.
 intros s input b p m0 ADM INIT n;destruct(driver_exists _ _ _ _ _ ADM INIT n)as[mf[RUN MEM]].
 exists(actual_values s input n),mf;split;[exact RUN|eapply every_execution;eauto].
Qed.
Print Assumptions every_execution.
Print Assumptions execution_exists.
