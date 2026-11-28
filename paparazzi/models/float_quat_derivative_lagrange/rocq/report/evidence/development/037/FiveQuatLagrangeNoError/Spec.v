From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatLagrange.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Quaternion(v:val)(m:mem):Prop:=exists b p(a c d f:float32),
 v=Vptr b p /\ Ptrofs.unsigned p+16<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+16)Cur Writable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+12)=Some(Vsingle f).
Definition Rates(v:val)(m:mem):Prop:=exists b p(a c d:float32),
 v=Vptr b p /\ Ptrofs.unsigned p+12<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+12)Cur Readable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists output rates input,
 args=[output;rates;input]/\Quaternion output m/\Rates rates m/\Quaternion input m.
Definition NoError:Prop:=FiveQuatLagrange.proof.Obligations.no_error_goal ValidInputs.
