From Stdlib Require Import List ZArith Reals Lia.
From compcert Require Import AST Integers Values Memory Memdata Events Globalenvs Ctypes Csem Smallstep.
From FiveGuidanceEntry Require Import BigstepSupport.
Require PidPositionTranslationSupport.MemoryLayout.
Require PidPositionRunPos.Source.
From PidTotalTiltSupport Require Import PIDDefinitions PIDSemantic PIDReachability AttitudeInitialMemory AttitudeEntry TotalTiltGeometry ReferenceLimiter.
From PidTotalTiltProblem Require Import Spec.
Import ListNotations.
Open Scope Z_scope.

Lemma pid_ready_handoff:forall pm ret am bo bs sb tb,
 OrientationReady pm ->
 (forall axis,In axis[PS._x;PS._y] ->PIDAxisObservation axis ret pm integral_limit 2858) ->
 attitude_ready am bo bs sb tb ->Handoff pm ret am bs sb.
Proof.
 intros pm ret am bo bs sb tb ORI OBS READY.
 destruct(OBS PS._x ltac:(cbn;auto))as(ix&cx&TX&FX&IX&CX&RX&HX&SIX&SCX).
 destruct(OBS PS._y ltac:(cbn;auto))as(iy&cy&TY&FY&IY&CY&RY&HY&SIY&SCY).
 assert(BX:cx=Int.repr 2858)by(rewrite<-(Int.repr_signed cx),SCX;reflexivity).
 assert(BY:cy=Int.repr 2858)by(rewrite<-(Int.repr_signed cy),SCY;reflexivity).
 rewrite BX in RX;rewrite BY in RY.
 destruct ORI as[STATUS YAW].
 constructor;unfold SameInt.
 - exists(Int.repr 2);split;[exact TX|exact(ready_tag _ _ _ _ _ READY)].
 - exists Int.zero;split;[exact FX|exact(ready_format _ _ _ _ _ READY)].
 - exists(Int.repr 2858);split;[exact RX|exact(ready_x _ _ _ _ _ READY)].
 - exists(Int.repr 2858);split;[exact RY|exact(ready_y _ _ _ _ _ READY)].
 - exists Int.zero;split;[exact HX|exact(ready_heading _ _ _ _ _ READY)].
 - exists(Int.repr 2);split;[exact STATUS|exact(ready_status _ _ _ _ _ READY)].
 - exists Int.zero;split;[exact YAW|exact(ready_yaw _ _ _ _ _ READY)].
Qed.

Theorem proved_actual_pipeline_counterexample:ActualPipelineCounterexample.
Proof.
 destruct reachable_joint_saturation as(gh&ret&pm0&pmf&INPUT&RUN&ORI&OBS).
 destruct actual_attitude_memory_exists as(ai0&ai1&ai2&am&bo&bs&sb&tb&INIT&ALLOC0&ALLOC1&SETUP&READY&SETUPFRAME).
 destruct(actual_entry_csem am bo bs sb tb READY)as(mf&CSEM&BYTES&PHI&THETA&PSI&KEEP&FRAME).
 exists pm0,pmf,gh,ret,am,bo,bs,sb,tb,mf,(Int.repr 2857),(Int.repr(-2858)),Int.zero.
 split;[unfold PIDRun;exact(conj INPUT(conj RUN(conj ORI OBS)))|].
 split.
 - exists ai0,ai1,ai2;exact(conj INIT(conj ALLOC0(conj ALLOC1(conj SETUP READY)))).
 - split;[exact(pid_ready_handoff pmf ret am bo bs sb tb ORI OBS READY)|].
   split;[exact CSEM|];split;[exact BYTES|].
   split;[exact(conj PHI(conj THETA PSI))|].
   split;[reflexivity|];split;[reflexivity|];split;[reflexivity|].
   split.
   + unfold TiltOfEulerBits.
     assert(PC:Int.signed(Int.repr 2857)=2857)by(apply Int.signed_repr;change(-2147483648<=2857<=2147483647);lia).
     assert(TC:Int.signed(Int.repr(-2858))= -2858)by(apply Int.signed_repr;change(-2147483648<= -2858<=2147483647);lia).
     rewrite PC,TC.
     exact actual_euler_codes_exceed_45.
   + split;assumption.
Qed.

Theorem proved_symbolic_sufficient_tilt_condition:SymbolicSufficientTiltCondition.
Proof.
 intros phi theta alpha HA;split;[exact(total_tilt_limit_iff phi theta alpha HA)|].
 split;[exact(symbolic_sufficient_l1_bound phi theta alpha HA)|].
 intros b HB HPI HC HP HT;exact(symbolic_sufficient_axis_bound phi theta b alpha HA HB HPI HC HP HT).
Qed.

Theorem proved_post_euler_reference_limiter_safety:PostEulerReferenceLimiterSafety.
Proof.
 split;[intros x y;constructor|exact reference_limit_45_actual_witness].
 - exact(l1_limit_envelope 3216 x y ltac:(lia)).
 - exact(reference_limit_45_safe x y).
 - exact(reference_limit_45_preserves_in_envelope x y).
 - exact(l1_limit_never_increases_axis 3216 x y ltac:(lia)).
 - exact(l1_limit_sign_preserving 3216 x y ltac:(lia)).
Qed.
Print Assumptions proved_actual_pipeline_counterexample.
Print Assumptions proved_symbolic_sufficient_tilt_condition.
Print Assumptions proved_post_euler_reference_limiter_safety.
