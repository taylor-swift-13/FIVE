From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From Flocq Require Import Binary.
Import ListNotations. Open Scope Z_scope.
Definition N:Z:=65536.
Definition ZeroArray(pointer:val)(m:mem):Prop:=
 exists b p,pointer=Vptr b p /\ Ptrofs.unsigned p+4*N<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+4*N)Cur Readable /\
 (forall i,0<=i<N->Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*i)=Some(Vsingle Float32.zero)).
Definition ValidInputs(args:list val)(m:mem):Prop:=
 exists pointer,args=[pointer;Vint(Int.repr N)]/\ZeroArray pointer m.
Definition ActualResult:float32:=
 Float32.sub(Float32.div Float32.zero(Float32.of_intu(Int.repr N)))
 (Float32.div(Float32.mul Float32.zero Float32.zero)(Float32.of_intu(Int.mul(Int.repr N)(Int.repr N)))).
Definition IsNaN(x:float32):bool:=Binary.is_nan 24 128 x.
Lemma actual_nan:IsNaN ActualResult=true.
Proof. vm_compute;reflexivity. Qed.
Lemma actual_not_zero:ActualResult<>Float32.zero.
Proof. intro EQ;pose proof actual_nan;rewrite EQ in H;vm_compute in H;discriminate. Qed.
