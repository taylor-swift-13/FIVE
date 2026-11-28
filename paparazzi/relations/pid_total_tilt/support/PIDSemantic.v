
From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Floats Values Memory Globalenvs Ctypes.
From PidPositionRunPos Require Import Source Execution.
From PidPositionTranslationSupport Require Import MemoryLayout.
From PidPositionTranslationProblem Require Import Spec.
From PidPositionTranslationCore Require Import CoreSemantics FlightSemantics ControllerPrefix.
From PidMeasurementAttempt001 Require Import IntegerBounds MachineArithmetic RobustnessArithmetic SemanticBridge.
From PidMeasurementProblem Require Import Spec.
From PidAlternatingAttempt001 Require Import Semantic.
From PidTotalTiltSupport Require Import PIDDefinitions.
Import ListNotations.
Open Scope Z_scope.
Module P:=PidPositionRunPos.Source.

Lemma symmetric_read_axis:forall axis m gh ret r kp ki ix,
 In axis[P._x;P._y] ->SymmetricInput m gh ret r kp ki ix ->
 ReadAxis axis gh m(fixed_gains kp ki)(fixed_sample r ix).
Proof.
 intros axis m gh ret r kp ki ix AX
 (GOOD&RX&RY&PX&PY&AXES&KP&KD&KI&KV&KA&HEAD&IX&IY&OSTAT&OYAW).
 destruct(AXES axis AX)as(SPEED&ACCEL&VEL).
 unfold ReadAxis,fixed_gains,fixed_sample;cbn.
 destruct AX as[<-|[<-|[]]];repeat(first[assumption|split]).
Qed.
Lemma symmetric_good:forall m gh ret r kp ki ix,
 SymmetricInput m gh ret r kp ki ix ->InputGood m gh ret.
Proof. intros;exact(proj1 H). Qed.
Lemma symmetric_orientation_ready:forall m gh ret r kp ki ix,
 SymmetricInput m gh ret r kp ki ix ->OrientationReady m.
Proof. intros;unfold SymmetricInput in H;unfold OrientationReady;tauto. Qed.

Lemma symmetric_position:forall axis m gh ret r kp ki ix,
 In axis[P._x;P._y] ->-4096<=r<=4096 ->SymmetricInput m gh ret r kp ki ix ->
 Int.signed(mpe(fixed_sample r ix))=r.
Proof.
 intros axis m gh ret r kp ki ix AX RR INPUT.
 pose proof(symmetric_good _ _ _ _ _ _ _ INPUT)as GOOD.
 pose proof(symmetric_read_axis _ _ _ _ _ _ _ _ AX INPUT)as READ.
 pose proof(read_axis_position_exact axis gh ret m _ _ AX GOOD READ)as PE.
 change(Int.signed(mpe(fixed_sample r ix))=
 position_error(Int.signed(Int.repr r))(Int.signed Int.zero))in PE.
 rewrite PE;unfold position_error;change(zclamp 4096(Int.signed(Int.repr r)-Int.signed Int.zero)=r).
 rewrite signed_repr_small by lia;rewrite Int.signed_zero,Z.sub_0_r.
 apply zclamp_identity;exact RR.
Qed.

Theorem symmetric_integral_exact:forall m mf gh ret r kp ki ix,
 -4096<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->
 SymmetricInput m gh ret r kp ki ix ->NormalCall gh ret true m mf ->
 exists iy,
 load_global Mint32 mf P._guidance_pid_trim_att_integrator vec_type[P._x]=Some(Vint iy) /\
 load_global Mint32 mf P._guidance_pid_trim_att_integrator vec_type[P._y]=Some(Vint iy) /\
 Int.signed iy=zclamp integral_limit(Int.signed ix+ki*(kp*r/64)).
Proof.
 intros m mf gh ret r kp ki ix RR KP KI INPUT CALL.
 pose proof(symmetric_good _ _ _ _ _ _ _ INPUT)as GOOD.
 pose proof(symmetric_read_axis P._x _ _ _ _ _ _ _ ltac:(cbn;auto)INPUT)as RX.
 pose proof(symmetric_read_axis P._y _ _ _ _ _ _ _ ltac:(cbn;auto)INPUT)as RY.
 pose proof(read_axis_bounds P._x gh ret m _ _ ltac:(cbn;auto) GOOD RX)as BOUNDS.
 pose proof(normal_axis_observation P._x gh ret m mf _ _ ltac:(cbn;auto) GOOD RX CALL)as(LX&_).
 pose proof(normal_axis_observation P._y gh ret m mf _ _ ltac:(cbn;auto) GOOD RY CALL)as(LY&_).
 exists(mi(fixed_gains kp ki)(fixed_sample r ix));split;[exact LX|];split;[exact LY|].
 unfold mi;rewrite(integral_machine_exact _ _ _ _ _ _ _ _ _ _ BOUNDS).
 pose proof(symmetric_position P._x m gh ret r kp ki ix ltac:(cbn;auto)RR INPUT)as POS.
 change(integral_z(Int.signed(Int.repr kp))0(Int.signed(Int.repr ki))
 (Int.signed(mpe(fixed_sample r ix)))(Int.signed(mse(fixed_sample r ix)))(Int.signed ix)=
 zclamp integral_limit(Int.signed ix+ki*(kp*r/64))).
 rewrite !signed_repr_small by lia;unfold integral_z,pd_z;rewrite POS.
 change(zclamp integral_limit(Int.signed ix+ki*(kp*r/64+0))=
 zclamp integral_limit(Int.signed ix+ki*(kp*r/64))).
 rewrite Z.add_0_r;reflexivity.
Qed.
Print Assumptions symmetric_integral_exact.

From compcert Require Import Cop Csyntaxdefs.
From PidPositionTranslationAttempt002 Require Import CoreInputs NormalReturn MainGoals.
From PidPositionTranslationCore Require Import FactoryMemory.

Definition PIDAxisObservation(axis:ident)(ret:block)(m:mem)(integral command:Z):Prop:=
 exists i c,
 load_path Mint32 m ret sp_type[P._type]=Some(Vint(Int.repr 2)) /\
 load_path Mint32 m ret sp_type[P._format]=Some(Vint Int.zero) /\
 load_global Mint32 m P._guidance_pid_trim_att_integrator vec_type[axis]=Some(Vint i) /\
 load_global Mint32 m P._guidance_pid pid_type[P._cmd_earth;axis]=Some(Vint c) /\
 load_path Mint32 m ret sp_type[P._sp;P._ltp_i;P._vect;axis]=Some(Vint c) /\
 load_path Mint32 m ret sp_type[P._sp;P._ltp_i;P._heading]=Some(Vint Int.zero) /\
 Int.signed i=integral /\Int.signed c=command.

Lemma symmetric_return_tags_heading:forall m mf gh ret r kp ki ix,
 SymmetricInput m gh ret r kp ki ix ->NormalCall gh ret true m mf ->
 load_path Mint32 mf ret sp_type[P._type]=Some(Vint(Int.repr 2)) /\
 load_path Mint32 mf ret sp_type[P._format]=Some(Vint Int.zero) /\
 load_path Mint32 mf ret sp_type[P._sp;P._ltp_i;P._heading]=Some(Vint Int.zero).
Proof.
 intros m mf gh ret r kp ki ix INPUT CALL.
 pose proof(symmetric_good _ _ _ _ _ _ _ INPUT)as GOOD.
 destruct(inputgood_core_initial_data m gh ret GOOD)as[D _].
 assert(HEAD:load_global Mfloat32 m P._guidance_h gh_type[P._sp;P._heading]=Some(Vsingle Float32.zero)).
 { unfold SymmetricInput in INPUT;tauto. }
 unfold load_global in HEAD;rewrite(cid_heading_symbol _ _ D)in HEAD.
 change(Mem.load Mfloat32 m(cid_heading _ _ D)28=Some(Vsingle Float32.zero))in HEAD.
 rewrite(cid_heading_load _ _ D)in HEAD;injection HEAD as HZERO.
 pose proof(cid_heading_cast _ _ D m)as CAST;rewrite HZERO in CAST.
 assert(ZCAST:sem_cast(Vsingle(Float32.mul Float32.zero(Float32.of_int(Int.repr 4096))))tfloat tint m=Some(Vint Int.zero))by(vm_compute;reflexivity).
 rewrite ZCAST in CAST;injection CAST as BITS.
 destruct(original_entry_normal_result m gh ret true D GOOD)
 as(out&rx&ry&px&py&sx&sy&vx&vy&sb&NC&STATE&RX&RY&PX&PY&SX&SY&VX&VY&ACTIVE&REST).
 assert(EQ:mf=out)by(eapply original_entry_all_normal_memories_unique;[exact GOOD|exact CALL|exact NC]);subst mf.
 unfold active_fields in ACTIVE;rewrite<-BITS in ACTIVE.
 destruct ACTIVE as(T&F&X&Y&H&REST0);repeat split;assumption.
Qed.

Definition positive_step(r kp ki old:Z):Z:=zclamp integral_limit(old+ki*(kp*r/64)).
Definition symmetric_command(r kp ki old:Z):Z:=
 zclamp 3216(zclamp 1429(kp*r/64)+positive_step r kp ki old/65536).

Theorem symmetric_axis_observation:forall axis m mf gh ret r kp ki ix,
 In axis[P._x;P._y] ->-4096<=r<=4096 ->0<=kp<=100 ->0<=ki<=100 ->
 SymmetricInput m gh ret r kp ki ix ->NormalCall gh ret true m mf ->
 PIDAxisObservation axis ret mf(positive_step r kp ki(Int.signed ix))
 (symmetric_command r kp ki(Int.signed ix)).
Proof.
 intros axis m mf gh ret r kp ki ix AX RR KP KI INPUT CALL.
 pose proof(symmetric_good _ _ _ _ _ _ _ INPUT)as GOOD.
 pose proof(symmetric_read_axis axis _ _ _ _ _ _ _ AX INPUT)as READ.
 pose proof(read_axis_bounds axis gh ret m _ _ AX GOOD READ)as BOUNDS.
 pose proof(normal_axis_observation axis gh ret m mf _ _ AX GOOD READ CALL)as(IL&CL&RL).
 pose proof(axis_machine_exact _ _ _ _ _ _ _ _ _ _ BOUNDS)as[MI MC].
 fold(mi(fixed_gains kp ki)(fixed_sample r ix))in MI.
 fold(mc(fixed_gains kp ki)(fixed_sample r ix))in MC.
 pose proof(symmetric_position axis m gh ret r kp ki ix AX RR INPUT)as POS.
 assert(IE:Int.signed(mi(fixed_gains kp ki)(fixed_sample r ix))=positive_step r kp ki(Int.signed ix)).
 { rewrite MI;change(integral_z(Int.signed(Int.repr kp))0(Int.signed(Int.repr ki))
 (Int.signed(mpe(fixed_sample r ix)))(Int.signed(mse(fixed_sample r ix)))(Int.signed ix)=positive_step r kp ki(Int.signed ix)).
   rewrite !signed_repr_small by lia;unfold integral_z,pd_z,positive_step;rewrite POS.
   change(zclamp integral_limit(Int.signed ix+ki*(kp*r/64+0))=zclamp integral_limit(Int.signed ix+ki*(kp*r/64)));rewrite Z.add_0_r;reflexivity. }
 assert(CE:Int.signed(mc(fixed_gains kp ki)(fixed_sample r ix))=symmetric_command r kp ki(Int.signed ix)).
 { rewrite MC;change(command_z(Int.signed(Int.repr kp))0(Int.signed(Int.repr ki))0 0
 (Int.signed(mpe(fixed_sample r ix)))(Int.signed(mse(fixed_sample r ix)))0 0(Int.signed ix)=symmetric_command r kp ki(Int.signed ix)).
   rewrite !signed_repr_small by lia;unfold command_z,ff_z,pd_z,integral_z,symmetric_command,positive_step;rewrite POS.
   change(zclamp 3216(zclamp 1429(kp*r/64+0+0+0)+
      zclamp integral_limit(Int.signed ix+ki*(kp*r/64+0))/65536)=zclamp 3216(zclamp 1429(kp*r/64)+zclamp integral_limit(Int.signed ix+ki*(kp*r/64))/65536)).
   rewrite !Z.add_0_r;reflexivity. }
 pose proof(symmetric_return_tags_heading m mf gh ret r kp ki ix INPUT CALL)as(T&F&H).
 exists(mi(fixed_gains kp ki)(fixed_sample r ix)),(mc(fixed_gains kp ki)(fixed_sample r ix)).
 repeat split;assumption.
Qed.
Print Assumptions symmetric_axis_observation.
