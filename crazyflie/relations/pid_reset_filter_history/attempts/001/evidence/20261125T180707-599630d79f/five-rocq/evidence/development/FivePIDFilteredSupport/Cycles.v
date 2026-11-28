From Stdlib Require Import List Reals ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Integers Floats AST Values Memory Csem Smallstep.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Contract Memory Chain Roundoff.
From FivePIDReal Require Import Spec.
From FivePIDFiltered Require Import Spec.
From FivePIDFilteredSupport Require Import Contract Memory Chain Reference FilterError Output.
Import FivePIDFilteredSupport.Contract FivePIDFilteredSupport.Memory.
Module C:=FivePIDFilteredSupport.Contract.
Import ListNotations.
Local Open Scope Z_scope.
Definition ValidBlocks(m mf:mem):Prop:=forall bb,Mem.valid_block m bb->Mem.valid_block mf bb.
Lemma frame_trans:forall m0 m1 m2 b p offsets,
 ValidBlocks m0 m1->Frame m0 m1 b p offsets->Frame m1 m2 b p offsets->Frame m0 m2 b p offsets.
Proof. intros m0 m1 m2 b p offsets V F G bb z VB OUT;rewrite G by auto;apply F;auto. Qed.
Lemma frame_enlarge:forall m mf b p,Frame m mf b p C.dirty->Frame m mf b p(0::C.dirty).
Proof. intros m mf b p F bb z VB OUT;apply F;[exact VB|];destruct OUT as[NE|NO];[left;exact NE|right;intros[off[IN R]];apply NO;exists off;split;[right;exact IN|exact R]]. Qed.
Lemma desired_store:forall m b p s r,C.PidMemory m b p s->exists ms,
 Mem.store Mfloat32 m b(base p)(Vsingle r)=Some ms /\C.PidMemory ms b p(set_desired s r).
Proof.
 intros m b p s r MEM;destruct(FivePIDFilteredSupport.Memory.pid_store m b p s 0%nat r ltac:(lia)MEM)as[ms[ST INIT]].
 change(Mem.store Mfloat32 m b(base p+0)(Vsingle r)=Some ms)in ST;rewrite Z.add_0_r in ST.
 exists ms;split;[exact ST|].
 replace(set_desired s r)with(put s 0%nat r);[exact INIT|apply functional_extensionality;intros[|j];reflexivity].
Qed.
Lemma desired_store_post:forall m ms b p s r,C.PidMemory m b p s->
 Mem.store Mfloat32 m b(base p)(Vsingle r)=Some ms->C.PidMemory ms b p(set_desired s r).
Proof. intros;destruct(desired_store _ _ _ _ r H)as[mf[ST POST]];rewrite H0 in ST;inversion ST;subst;exact POST. Qed.
Fixpoint actual_values(s:Snapshot)(r y:nat->float32)(n:nat):list val:=
 match n with O=>[]|S k=>actual_values s r y k++[Vsingle(filtered_output(set_desired(actual_state s r y k)(r k))(y k))]end.
Lemma actual_values_length:forall s r y n,List.length(actual_values s r y n)=n.
Proof. intros s r y n;induction n;cbn[actual_values];[reflexivity|rewrite app_length,IHn;cbn;lia]. Qed.
Lemma actual_values_nth:forall s r y n k,(k<n)%nat->
 nth_error(actual_values s r y n)k=Some(Vsingle(filtered_output(set_desired(actual_state s r y k)(r k))(y k))).
Proof.
 intros s r y n;induction n as[|n IH];intros k K;[lia|].
 cbn[actual_values];destruct(Nat.lt_ge_cases k n)as[LT|GE].
 - rewrite nth_error_app1 by(rewrite actual_values_length;exact LT);apply IH;exact LT.
 - assert(k=n)by lia;subst k;rewrite nth_error_app2 by(rewrite actual_values_length;lia);rewrite actual_values_length,Nat.sub_diag;reflexivity.
Qed.
Theorem driver_summary:forall b p r y n m0 mf values,Driver b p r y n m0 mf values->
 forall s,Admissible s r y->C.PidMemory m0 b p s->
 C.PidMemory mf b p(actual_state s r y n) /\values=actual_values s r y n /\
 Frame m0 mf b p(0::C.dirty) /\ValidBlocks m0 mf.
Proof.
 intros b p r y n m0 mf values RUN;induction RUN as[m|n m0 m1 ms mf values v RUN IH STORE CALL];intros s ADM INIT.
 - split;[exact INIT|];split;[reflexivity|];split;[apply FivePIDSupport.Memory.frame_refl|intros bb V;exact V].
 - destruct(IH s ADM INIT)as[READY[VALUES[FRAME VALID]]].
   pose proof(desired_store_post _ _ _ _ _ _ READY STORE)as INPUT.
   pose proof(FivePIDFilteredSupport.Chain.pid_call_total b p _ _ ms INPUT(actual_domain s r y ADM n))as TOTAL.
   destruct CALL as[t PATH].
   pose proof(Total.total_result _ _ _ _ _ _ TOTAL PATH)as[VALUE[OBJECT[CALLFRAME CALLVALID]]].
   split;[exact OBJECT|];split;[subst v;cbn[actual_values];rewrite VALUES;reflexivity|].
   assert(VS:ValidBlocks m0 ms)by(intros bb VB;eapply Mem.store_valid_block_1;[exact STORE|apply VALID;exact VB]).
   split.
   + eapply frame_trans;[exact VS| |apply frame_enlarge;exact CALLFRAME].
     eapply frame_store with(j:=0%nat);[exact FRAME|cbn;auto|replace(base p+float_offset 0%nat)with(base p)by(unfold float_offset;lia);exact STORE].
   + intros bb VB;apply CALLVALID;apply VS;exact VB.
Qed.
Theorem driver_exists:forall s r y b p m0,Admissible s r y->C.PidMemory m0 b p s->forall n,
 exists mf,Driver b p r y n m0 mf(actual_values s r y n) /\C.PidMemory mf b p(actual_state s r y n).
Proof.
 intros s r y b p m0 ADM INIT n;induction n as[|n IH].
 - exists m0;split;[constructor|exact INIT].
 - destruct IH as[m1[RUN READY]].
   destruct(desired_store _ _ _ _ (r n)READY)as[ms[STORE INPUT]].
   destruct(FivePIDSupport.Chain.total_return_exists _ _ _(FivePIDFilteredSupport.Chain.pid_call_total b p _ _ ms INPUT(actual_domain s r y ADM n)))as[v[mf[t[PATH[VALUE[OBJECT[FRAME VALID]]]]]]].
   exists mf;split;[|exact OBJECT].
   cbn[actual_values];rewrite <-VALUE;eapply driver_succ;[exact RUN|exact STORE|exists t;exact PATH].
Qed.
Theorem summary_observed:forall s r y n b p m0 mf,
 Admissible s r y->C.PidMemory mf b p(actual_state s r y n)->Frame m0 mf b p(0::C.dirty)->ValidBlocks m0 mf->
 Observed s r y n b p m0 mf(actual_values s r y n).
Proof.
 intros s r y n b p m0 mf ADM MEM FRAME VALID.
 unfold Observed;refine(conj MEM(conj FRAME(conj VALID(conj(actual_values_length s r y n)(conj(Reference.actual_integral_bound s r y ADM n)(conj(Reference.integral_envelope s r y ADM n)_)))))).
 destruct(Reference.actual_delays s r y ADM n)as[D1 D2];split;[exact D1|];split;[exact D2|].
 split;[apply FilterError.state_error;exact ADM|];split;[apply FilterError.state_uniform;exact ADM|].
 intros k K;split;[apply actual_values_nth;exact K|];split.
 - exact(FivePIDFilteredSupport.Numerics.num_output _ _(FivePIDFilteredSupport.Numerics.filtered_numerical _ _(Reference.actual_domain s r y ADM k))).
 - split;[apply FilterError.output_error;exact ADM|];split;[apply FilterError.output_uniform;exact ADM|apply FivePIDFilteredSupport.Output.output_envelope;exact ADM].
Qed.
Theorem every_execution:EveryExecution.
Proof.
 intros s r y b p m0 ADM INIT n mf values RUN.
 destruct(driver_summary _ _ _ _ _ _ _ _ RUN s ADM INIT)as[OBJECT[VALUE[FRAME VALID]]];subst values.
 apply summary_observed;assumption.
Qed.
Theorem execution_exists:ExecutionExists.
Proof.
 intros s r y b p m0 ADM INIT n;destruct(driver_exists _ _ _ _ _ _ ADM INIT n)as[mf[RUN OBJECT]].
 exists mf,(actual_values s r y n);split;[exact RUN|eapply every_execution;eauto].
Qed.
Print Assumptions every_execution.
Print Assumptions execution_exists.
