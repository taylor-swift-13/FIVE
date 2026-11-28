From Stdlib Require Import Bool List.
From compcert Require Import AST Globalenvs Ctypes Csyntax.
From FiveKalmanSpeedProblem Require Import Spec.
Definition defs := Eval cbn in (AST.prog_defs S.prog).
Definition projected_program : AST.program Csyntax.fundef Ctypes.type := {| AST.prog_defs := defs; AST.prog_public := S.public_idents; AST.prog_main := S._main |}.
Eval vm_compute in List.length defs.
Eval vm_compute in match Genv.init_mem projected_program with Some _=>true|_=>false end.
