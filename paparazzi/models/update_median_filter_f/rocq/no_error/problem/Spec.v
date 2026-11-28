From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveShared.compcert_libc Require Import Library.
From FivePaparazziUpdateMedianFilterF.proof Require Import Obligations.
Import ListNotations.
Open Scope Z_scope.

(** Caller ownership/initialization only; numeric samples include every
    binary32 bit pattern, NaN and infinities. No sortedness assumption. *)
Definition typed_arguments (args:list val) (m:mem) : Prop :=
  exists b ofs new_sample index size,
    args = [Vptr b ofs; Vsingle new_sample] /\
    Ptrofs.unsigned ofs + 108 <= Ptrofs.modulus /\
    Mem.range_perm m b (Ptrofs.unsigned ofs) (Ptrofs.unsigned ofs+108) Cur Writable /\
    Mem.load Mint8unsigned m b (Ptrofs.unsigned ofs+104) = Some (Vint index) /\
    Mem.load Mint8unsigned m b (Ptrofs.unsigned ofs+105) = Some (Vint size) /\
    1 <= Int.unsigned size <= 13 /\
    0 <= Int.unsigned index < Int.unsigned size /\
    (forall i:Z, 0 <= i < 26 ->
      exists f:float32, Mem.load Mfloat32 m b (Ptrofs.unsigned ofs+4*i) = Some (Vsingle f)).

(** Exact C-library byte-copy environment from the existing checked adapter.
    This is an explicit external environment trust condition, never the
    requested result or a CBMC fact. It does not trim the execution model. *)
Definition Goal : Prop := forall _ : Library.environment,
  FivePaparazziUpdateMedianFilterF.proof.Obligations.no_error_goal typed_arguments.
