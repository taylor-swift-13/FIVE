From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatInvComp.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Quaternion(pointer:val)(m:mem):Prop:=
 exists b p(a c d f:float32),pointer=Vptr b p /\
 Ptrofs.unsigned p+16<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+16)Cur Writable /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle a) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4)=Some(Vsingle c) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+8)=Some(Vsingle d) /\
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+12)=Some(Vsingle f).
Definition ValidInputs(args:list val)(m:mem):Prop:=
 exists output left right,args=[output;left;right] /\
 Quaternion output m /\ Quaternion left m /\ Quaternion right m.
Definition NoError:Prop:=FiveQuatInvComp.proof.Obligations.no_error_goal ValidInputs.
