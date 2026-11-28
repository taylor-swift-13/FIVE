From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Floats Values Memory Globalenvs Ctypes.
From PidPositionRunPos Require Import Source Execution.
From PidPositionTranslationSupport Require Import MemoryLayout.
From PidPositionTranslationProblem Require Import Spec.
From PidMeasurementProblem Require Import Spec.
Import ListNotations.
Open Scope Z_scope.
Module P:=PidPositionRunPos.Source.

Definition integral_limit:Z:=1429*65536.
Definition SymmetricInput(m:mem)(gh ret:block)(r kp ki:Z)(ix:int):Prop:=
 InputGood m gh ret /\
 load_path Mint32 m gh gh_type[P._ref;P._pos;P._x]=Some(Vint(Int.repr r)) /\
 load_path Mint32 m gh gh_type[P._ref;P._pos;P._y]=Some(Vint(Int.repr r)) /\
 load_global Mint32 m P._state state_type[P._ned_pos_i;P._x]=Some(Vint Int.zero) /\
 load_global Mint32 m P._state state_type[P._ned_pos_i;P._y]=Some(Vint Int.zero) /\
 (forall axis,In axis[P._x;P._y] ->
 load_path Mint32 m gh gh_type[P._ref;P._speed;axis]=Some(Vint Int.zero) /\
 load_path Mint32 m gh gh_type[P._ref;P._accel;axis]=Some(Vint Int.zero) /\
 load_global Mint32 m P._state state_type[P._ned_speed_i;axis]=Some(Vint Int.zero)) /\
 load_global Mint32 m P._guidance_pid pid_type[P._kp]=Some(Vint(Int.repr kp)) /\
 load_global Mint32 m P._guidance_pid pid_type[P._kd]=Some(Vint Int.zero) /\
 load_global Mint32 m P._guidance_pid pid_type[P._ki]=Some(Vint(Int.repr ki)) /\
 load_global Mint32 m P._guidance_pid pid_type[P._kv]=Some(Vint Int.zero) /\
 load_global Mint32 m P._guidance_pid pid_type[P._ka]=Some(Vint Int.zero) /\
 load_global Mfloat32 m P._guidance_h gh_type[P._sp;P._heading]=Some(Vsingle Float32.zero) /\
 load_global Mint32 m P._guidance_pid_trim_att_integrator vec_type[P._x]=Some(Vint ix) /\
 load_global Mint32 m P._guidance_pid_trim_att_integrator vec_type[P._y]=Some(Vint ix) /\
 load_global Mint8unsigned m P._state state_type[P._ned_to_body_orientation;P._status]=Some(Vint(Int.repr 2)) /\
 load_global Mint32 m P._state state_type[P._ned_to_body_orientation;P._eulers_i;P._psi]=Some(Vint Int.zero).

Definition OrientationReady(m:mem):Prop:=
 load_global Mint8unsigned m P._state state_type[P._ned_to_body_orientation;P._status]=Some(Vint(Int.repr 2)) /\
 load_global Mint32 m P._state state_type[P._ned_to_body_orientation;P._eulers_i;P._psi]=Some(Vint Int.zero).

(** Consecutive original Csem calls; no environment step, future-input
    premise, or assumed normal return is part of the initial state. *)
Inductive RepeatedCalls(gh ret:block):nat->mem->mem->Prop:=
| repeat_zero:forall m,RepeatedCalls gh ret O m m
| repeat_step:forall n m a b,RepeatedCalls gh ret n m a ->
    NormalCall gh ret true a b ->RepeatedCalls gh ret (S n) m b.
