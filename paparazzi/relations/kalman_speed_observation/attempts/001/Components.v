From Stdlib Require Import Bool.
From compcert Require Import Globalenvs Ctypes Csyntax.
From FiveKalmanSpeedProblem Require Import Spec.
Eval vm_compute in match Genv.init_mem S.prog with Some _=>true|_=>false end.
Eval vm_compute in match setup_measurement with Some _=>true|_=>false end.
