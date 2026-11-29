From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveRmatIntegrate.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition FloatObject(count:nat)(perm:permission)(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+4*Z.of_nat count<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+4*Z.of_nat count)Cur perm /\
 forall i:nat,(i<count)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition Matrix:=FloatObject 9 Writable.
Definition Rates:=FloatObject 3 Readable.
Definition ValidInputs(args:list val)(m:mem):Prop:=exists rm omega dt,
 args=[rm;omega;Vsingle dt] /\ Matrix rm m /\ Rates omega m.
Definition NoError:Prop:=FiveRmatIntegrate.proof.Obligations.no_error_goal ValidInputs.
