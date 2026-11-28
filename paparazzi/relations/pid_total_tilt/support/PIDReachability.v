
From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Values Memory.
From PidPositionRunPos Require Import Source Execution.
From PidPositionTranslationSupport Require Import MemoryLayout.
From PidPositionTranslationProblem Require Import Spec.
From PidPositionTranslationAttempt002 Require Import NormalReturn MainGoals.
From PidMeasurementAttempt001 Require Import IntegerBounds.
From PidAlternatingAttempt001 Require Import Witness.
From PidTotalTiltSupport Require Import PIDDefinitions PIDWitness PIDSemantic PIDDriver.
Import ListNotations.
Open Scope Z_scope.
Module P:=PidPositionRunPos.Source.

Definition integral_after(n:nat)(r kp ki:Z):Z:=
 Z.min(Z.of_nat n*(ki*(kp*r/64)))integral_limit.
Definition command_after(n:nat)(r kp ki:Z):Z:=
 zclamp 3216(zclamp 1429(kp*r/64)+integral_after n r kp ki/65536).

Lemma nonnegative_increment:forall r kp ki,
 0<=r ->0<=kp ->0<=ki ->0<=ki*(kp*r/64).
Proof. intros;apply Z.mul_nonneg_nonneg;[assumption|apply Z.div_pos;nia]. Qed.
Lemma integral_after_bounds:forall n r kp ki,
 0<=r ->0<=kp ->0<=ki ->0<=integral_after n r kp ki<=integral_limit.
Proof.
 intros n r kp ki RR KP KI;unfold integral_after.
 pose proof(nonnegative_increment r kp ki RR KP KI)as Q.
 pose proof(Nat2Z.is_nonneg n)as N;split.
 - apply Z.min_glb;[nia|unfold integral_limit;lia].
 - apply Z.le_min_r.
Qed.
Lemma min_capped_add:forall a q,
 0<=q ->Z.min(Z.min a integral_limit+q)integral_limit=Z.min(a+q)integral_limit.
Proof.
 intros a q Q;destruct(Z_le_gt_dec a integral_limit).
 - rewrite(Z.min_l a integral_limit)by lia;reflexivity.
 - rewrite(Z.min_r a integral_limit)by lia.
   rewrite(Z.min_r(integral_limit+q)integral_limit)by lia.
   rewrite(Z.min_r(a+q)integral_limit)by lia;reflexivity.
Qed.
Lemma nonnegative_clamp:forall x,0<=x ->zclamp integral_limit x=Z.min x integral_limit.
Proof.
 intros x X;unfold zclamp;rewrite Z.min_comm;apply Z.max_r.
 pose proof(Z.min_glb x integral_limit 0 X ltac:(unfold integral_limit;lia));unfold integral_limit in *;lia.
Qed.
Lemma integral_after_step:forall n r kp ki,
 0<=r ->0<=kp ->0<=ki ->
 positive_step r kp ki(integral_after n r kp ki)=integral_after(S n)r kp ki.
Proof.
 intros n r kp ki RR KP KI.
 pose proof(nonnegative_increment r kp ki RR KP KI)as Q.
 pose proof(integral_after_bounds n r kp ki RR KP KI)as B.
 unfold positive_step;rewrite nonnegative_clamp by lia.
 unfold integral_after;rewrite min_capped_add by exact Q.
 rewrite Nat2Z.inj_succ;f_equal;ring.
Qed.
Lemma integral_after_zero:forall r kp ki,integral_after O r kp ki=0.
Proof. intros;unfold integral_after;change(Z.min 0 integral_limit=0);apply Z.min_l;unfold integral_limit;lia. Qed.

Theorem symmetric_calls_invariant:forall r kp ki gh ret n m mf,
 0<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->PrivateBlocks gh ret ->
 SymmetricInput m gh ret r kp ki Int.zero ->Mem.range_perm m gh 0 84 Cur Writable ->
 RepeatedCalls gh ret n m mf ->
 exists iy,SymmetricInput mf gh ret r kp ki iy /\Mem.range_perm mf gh 0 84 Cur Writable /\
 Int.signed iy=integral_after n r kp ki.
Proof.
 intros r kp ki gh ret n m mf RR KP KI PRIVATE INPUT WG RUN.
 revert INPUT WG;induction RUN as[m|n m a b RUN IH CALL];intros INPUT WG.
 - exists Int.zero;split;[exact INPUT|];split;[exact WG|].
   rewrite integral_after_zero;exact Int.signed_zero.
 - destruct(IH INPUT WG)as(ix&AI&AW&AS).
   destruct(symmetric_returned_input a b gh ret r kp ki ix ltac:(lia)KP KI AI AW PRIVATE CALL)
   as(iy&BI&BW).
   destruct(symmetric_integral_exact a b gh ret r kp ki ix ltac:(lia)KP KI AI CALL)
   as(j&JL&JY&JS).
   assert(IY:load_global Mint32 b P._guidance_pid_trim_att_integrator vec_type[P._x]=Some(Vint iy)).
   { unfold SymmetricInput in BI;tauto. }
   assert(EQ:iy=j)by(congruence);subst iy.
   exists j;split;[exact BI|];split;[exact BW|].
   rewrite JS,AS;change(positive_step r kp ki(integral_after n r kp ki)=integral_after(S n)r kp ki).
   apply integral_after_step;lia.
Qed.

Theorem symmetric_calls_exist:forall r kp ki gh ret,
 0<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->PrivateBlocks gh ret ->
 forall n m ix,SymmetricInput m gh ret r kp ki ix ->Mem.range_perm m gh 0 84 Cur Writable ->
 exists mf iy,RepeatedCalls gh ret n m mf /\SymmetricInput mf gh ret r kp ki iy /\
 Mem.range_perm mf gh 0 84 Cur Writable.
Proof.
 intros r kp ki gh ret RR KP KI PRIVATE n;induction n as[|n IH];intros m ix INPUT WG.
 - exists m,ix;split;[constructor|];split;assumption.
 - destruct(IH m ix INPUT WG)as(a&ia&RUN&AI&AW).
   destruct(original_entry_normal_return a gh ret true(symmetric_good _ _ _ _ _ _ _ AI))as(b&CALL).
   destruct(symmetric_returned_input a b gh ret r kp ki ia ltac:(lia)KP KI AI AW PRIVATE CALL)
   as(ib&BI&BW).
   exists b,ib;split;[eapply repeat_step;[exact RUN|exact CALL]|];split;assumption.
Qed.

(** Every natural horizon is obtained by induction on actual CompCert calls.
    Numeric arithmetic is symbolic in r, kp, ki and n. *)
Theorem symbolic_reachable_observation:forall r kp ki n,
 0<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->
 exists gh ret m a mf ix,
 SymmetricInput m gh ret r kp ki Int.zero /\
 RepeatedCalls gh ret n m a /\SymmetricInput a gh ret r kp ki ix /\
 Int.signed ix=integral_after n r kp ki /\
 NormalCall gh ret true a mf /\RepeatedCalls gh ret(S n)m mf /\OrientationReady mf /\
 (forall axis,In axis[P._x;P._y] ->
 PIDAxisObservation axis ret mf(integral_after(S n)r kp ki)(command_after(S n)r kp ki)).
Proof.
 intros r kp ki n RR KP KI.
 destruct(symmetric_initial_exists r kp ki RR KP KI)as(gh&ret&m&INPUT&WG&PRIVATE).
 destruct(symmetric_calls_exist r kp ki gh ret RR KP KI PRIVATE n m Int.zero INPUT WG)
 as(a&ia&RUN&AI&AW).
 destruct(symmetric_calls_invariant r kp ki gh ret n m a RR KP KI PRIVATE INPUT WG RUN)
 as(ix&AX&WX&SX).
 destruct(original_entry_normal_return a gh ret true(symmetric_good _ _ _ _ _ _ _ AX))as(mf&CALL).
 destruct(symmetric_returned_input a mf gh ret r kp ki ix ltac:(lia)KP KI AX WX PRIVATE CALL)as(iy&FI&FW).
 exists gh,ret,m,a,mf,ix;split;[exact INPUT|];split;[exact RUN|];split;[exact AX|].
 split;[exact SX|];split;[exact CALL|];split;[eapply repeat_step;[exact RUN|exact CALL]|].
 split;[exact(symmetric_orientation_ready _ _ _ _ _ _ _ FI)|].
 intros axis IN.
 pose proof(symmetric_axis_observation axis a mf gh ret r kp ki ix IN ltac:(lia)KP KI AX CALL)as OBS.
 rewrite SX in OBS;unfold symmetric_command in OBS.
 rewrite(integral_after_step n r kp ki ltac:(lia)ltac:(lia)ltac:(lia))in OBS.
 exact OBS.
Qed.

Theorem reachable_joint_saturation:
 exists gh ret m mf,
 SymmetricInput m gh ret 2048 64 1 Int.zero /\
 RepeatedCalls gh ret 45728 m mf /\OrientationReady mf /\
 (forall axis,In axis[P._x;P._y] ->PIDAxisObservation axis ret mf integral_limit 2858).
Proof.
 destruct(symbolic_reachable_observation 2048 64 1 45727 ltac:(lia)ltac:(lia)ltac:(lia))
 as(gh&ret&m&a&mf&ix&INPUT&RUN&AI&SX&CALL&HISTORY&READY&OBS).
 exists gh,ret,m,mf;split;[exact INPUT|];split;[exact HISTORY|];split;[exact READY|].
 intros axis IN;specialize(OBS axis IN).
 assert(I:integral_after 45728 2048 64 1=integral_limit)by(vm_compute;reflexivity).
 assert(C:command_after 45728 2048 64 1=2858)by(vm_compute;reflexivity).
 change(PIDAxisObservation axis ret mf(integral_after 45728 2048 64 1)(command_after 45728 2048 64 1))in OBS.
 rewrite I,C in OBS;exact OBS.
Qed.
Print Assumptions symmetric_calls_invariant.
Print Assumptions symmetric_calls_exist.
Print Assumptions symbolic_reachable_observation.
Print Assumptions reachable_joint_saturation.
