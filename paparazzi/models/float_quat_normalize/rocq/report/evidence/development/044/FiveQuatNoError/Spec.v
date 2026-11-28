From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatNormalize.proof Require Import Obligations.
Import ListNotations.
Open Scope Z_scope.

Definition ValidQuaternion (args : list val) (m : mem) : Prop :=
  exists b ofs (qi qx qy qz : float32),
    args = [Vptr b ofs] /\
    Ptrofs.unsigned ofs + 16 <= Ptrofs.modulus /\
    Mem.range_perm m b (Ptrofs.unsigned ofs) (Ptrofs.unsigned ofs + 16) Cur Writable /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs) = Some (Vsingle qi) /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs + 4) = Some (Vsingle qx) /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs + 8) = Some (Vsingle qy) /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs + 12) = Some (Vsingle qz).

Definition NoError : Prop :=
  FiveQuatNormalize.proof.Obligations.no_error_goal ValidQuaternion.
