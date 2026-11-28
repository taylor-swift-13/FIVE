From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveShared.compcert_libc Require Import Library.
From FivePaparazziUpdateMedianFilterF.proof Require Import Obligations.
Import ListNotations.
Open Scope Z_scope.

(** Version 2: initialization is required only for raw cells actually read
    before an overwrite. Scratch and inactive raw cells stay unrestricted. *)
Definition typed_arguments (args:list val) (m:mem) : Prop :=
  exists b ofs new_sample index size,
    args = [Vptr b ofs; Vsingle new_sample] /\
    Ptrofs.unsigned ofs mod 4 = 0 /\
    Ptrofs.unsigned ofs + 108 <= Ptrofs.modulus /\
    Mem.range_perm m b (Ptrofs.unsigned ofs) (Ptrofs.unsigned ofs+108) Cur Writable /\
    Mem.load Mint8unsigned m b (Ptrofs.unsigned ofs+104) = Some (Vint index) /\
    Mem.load Mint8unsigned m b (Ptrofs.unsigned ofs+105) = Some (Vint size) /\
    1 <= Int.unsigned size <= 13 /\
    0 <= Int.unsigned index < Int.unsigned size /\
    (forall k:Z, 0 <= k < Int.unsigned size -> k <> Int.unsigned index ->
      exists f:float32, Mem.load Mfloat32 m b (Ptrofs.unsigned ofs+4*k) = Some (Vsingle f)).

(** All reachable original Csem states, with the exact standard byte-copy
    external environment. No CBMC result is assumed. *)
Definition Goal : Prop := forall _ : Library.environment,
  FivePaparazziUpdateMedianFilterF.proof.Obligations.no_error_goal typed_arguments.
