From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveRmatCompInv.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Matrix(perm:permission)(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+36<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+36)Cur perm /\
 forall i:nat,(i<9)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists out a b,
 args=[out;a;b] /\ Matrix Writable out m /\ Matrix Readable a m /\ Matrix Readable b m.
Definition NoError:Prop:=FiveRmatCompInv.proof.Obligations.no_error_goal ValidInputs.
