From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveKalmanSpeed.proof Require Import Obligations.
Import ListNotations.
Open Scope Z_scope.

(** The execution model is unchanged. These are caller proof conditions only.
    Every numeric value is arbitrary binary32, including NaN, infinity and
    signed zero. All 256 uint8 types are included. Struct-by-value Csem calls
    use a readable source object; the generated entry copies it to a local. *)
Definition initialized_singles (m:mem) (b:block) (ofs:Z) (count:Z) : Prop :=
  forall i:Z, 0 <= i < count ->
    exists f:float32, Mem.load Mfloat32 m b (ofs+4*i) = Some (Vsingle f).

Definition typed_arguments (args:list val) (m:mem) : Prop :=
  exists bk bs ok os ty,
    args = [Vptr bk ok; Vptr bs os; Vint ty] /\
    bk <> bs /\
    Int.unsigned ty < 256 /\
    Ptrofs.unsigned ok + 608 <= Ptrofs.modulus /\
    Ptrofs.unsigned os + 12 <= Ptrofs.modulus /\
    Mem.range_perm m bk (Ptrofs.unsigned ok) (Ptrofs.unsigned ok+608) Cur Writable /\
    Mem.range_perm m bs (Ptrofs.unsigned os) (Ptrofs.unsigned os+12) Cur Readable /\
    initialized_singles m bk (Ptrofs.unsigned ok) 152 /\
    initialized_singles m bs (Ptrofs.unsigned os) 3.

(** All original Csem reachable states, not just an executable strategy.
    This statement binds the current open Csyntax TU. A theorem about the
    original complete C call additionally needs the missing actual external
    bindings and full-call correspondence, recorded in the problem report. *)
Definition Goal : Prop := FiveKalmanSpeed.proof.Obligations.no_error_goal typed_arguments.
