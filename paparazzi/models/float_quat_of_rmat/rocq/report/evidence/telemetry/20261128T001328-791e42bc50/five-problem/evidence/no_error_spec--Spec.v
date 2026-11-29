From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatOfRmat.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Quaternion(v:val)(m:mem):Prop:=exists b p(a c d f:float32),
 v=Vptr b p /\ Ptrofs.unsigned p+16<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+16)Cur Writable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+12)=Some(Vsingle f).
Definition Matrix(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+36<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+36)Cur Readable /\
 forall i:nat,(i<9)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists q rm,
 args=[q;rm]/\Quaternion q m/\Matrix rm m.
Definition NoError:Prop:=FiveQuatOfRmat.proof.Obligations.no_error_goal ValidInputs.
