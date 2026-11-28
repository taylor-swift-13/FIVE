From Stdlib Require Import Bool.
From compcert Require Import Csem.
From FiveKalmanSpeedProblem Require Import Spec.
From FiveKalmanSpeedSupport Require Import Replay.
Eval vm_compute in match Replay.drive E.ge 100 return_stop init_start with Some _=>true|_=>false end.
