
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


From PidTotalTiltSupport Require Import PIDReachability.

Definition goal_all_normal_axis_observations : forall axis m mf gh ret r kp ki ix,
 In axis[P._x;P._y] ->-4096<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->
 SymmetricInput m gh ret r kp ki ix ->NormalCall gh ret true m mf ->
 PIDAxisObservation axis ret mf(positive_step r kp ki(Int.signed ix))
 (symmetric_command r kp ki(Int.signed ix)) := PidTotalTiltSupport.PIDSemantic.symmetric_axis_observation.
Print Assumptions goal_all_normal_axis_observations.

Definition goal_any_call_history_invariant : forall r kp ki gh ret n m mf,
 0<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->PrivateBlocks gh ret ->
 SymmetricInput m gh ret r kp ki Int.zero ->Mem.range_perm m gh 0 84 Cur Writable ->
 RepeatedCalls gh ret n m mf ->
 exists iy,SymmetricInput mf gh ret r kp ki iy /\Mem.range_perm mf gh 0 84 Cur Writable /\
 Int.signed iy=integral_after n r kp ki := PidTotalTiltSupport.PIDReachability.symmetric_calls_invariant.
Print Assumptions goal_any_call_history_invariant.

Definition goal_arbitrary_horizon_execution : forall r kp ki gh ret,
 0<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->PrivateBlocks gh ret ->
 forall n m ix,SymmetricInput m gh ret r kp ki ix ->Mem.range_perm m gh 0 84 Cur Writable ->
 exists mf iy,RepeatedCalls gh ret n m mf /\SymmetricInput mf gh ret r kp ki iy /\
 Mem.range_perm mf gh 0 84 Cur Writable := PidTotalTiltSupport.PIDReachability.symmetric_calls_exist.
Print Assumptions goal_arbitrary_horizon_execution.

Definition goal_symbolic_reachable_family : forall r kp ki n,
 0<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->
 exists gh ret m a mf ix,
 SymmetricInput m gh ret r kp ki Int.zero /\
 RepeatedCalls gh ret n m a /\SymmetricInput a gh ret r kp ki ix /\
 Int.signed ix=integral_after n r kp ki /\
 NormalCall gh ret true a mf /\RepeatedCalls gh ret(S n)m mf /\OrientationReady mf /\
 (forall axis,In axis[P._x;P._y] ->
 PIDAxisObservation axis ret mf(integral_after(S n)r kp ki)(command_after(S n)r kp ki)) := PidTotalTiltSupport.PIDReachability.symbolic_reachable_observation.
Print Assumptions goal_symbolic_reachable_family.

Definition goal_reachable_joint_saturation : exists gh ret m mf,
 SymmetricInput m gh ret 2048 64 1 Int.zero /\
 RepeatedCalls gh ret 45728 m mf /\OrientationReady mf /\
 (forall axis,In axis[P._x;P._y] ->PIDAxisObservation axis ret mf integral_limit 2858) := PidTotalTiltSupport.PIDReachability.reachable_joint_saturation.
Print Assumptions goal_reachable_joint_saturation.
