From Stdlib Require Import Bool String.
From compcert Require Import Values Memory Csem Ctypes AST.
From FiveKalmanSpeedProblem Require Import Spec.
Eval vm_compute in match init_run with Some(Returnstate _ Kstop _)=>true|_=>false end.
Eval vm_compute in match prefix_run with Some s=>prefix_observation s|_=>false end.
Eval vm_compute in match prefix_run with Some(Callstate (External ef _ _ _) _ _ _)=>Some ef|_=>None end.
