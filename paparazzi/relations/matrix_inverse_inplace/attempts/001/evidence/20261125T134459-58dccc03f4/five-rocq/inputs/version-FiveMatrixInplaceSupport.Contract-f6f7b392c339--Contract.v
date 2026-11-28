From Stdlib Require Import List ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem Smallstep.
From Flocq Require Import IEEE754.Binary.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Definition F(w:Z):float32:=Float32.of_bits(Int.repr w).
Definition input(i:Z):float32:=if Z.eq_dec i 0 then F 1073741824 else if Z.eq_dec i 3 then F 1082130432 else F 0.
Definition output(alias:bool)(i:Z):float32:=if Z.eq_dec i 0 then F 1056964608 else if Z.eq_dec i 3 then F(if alias then 1031798784 else 1048576000)else F 2147483648.
Definition d:float32:=F 1090519040.
Definition update(f:Z->float32)(i:Z)(x:float32):Z->float32:=fun j=>if Z.eq_dec j i then x else f j.
Fixpoint snapshot(alias:bool)(n:nat):Z->float32:=match n with O=>input|S k=>if alias then update(snapshot alias k)(Z.of_nat k)(output alias(Z.of_nat k))else input end.
Definition outputs(alias:bool):list(Z*float32):=[(0,output alias 0);(1,output alias 1);(2,output alias 2);(3,output alias 3)].
Definition encoded(alias:bool):list memval:=encode_val Mfloat32(Vsingle(output alias 0))++encode_val Mfloat32(Vsingle(output alias 1))++encode_val Mfloat32(Vsingle(output alias 2))++encode_val Mfloat32(Vsingle(output alias 3)).
Definition words(alias:bool):list Z:=[1056964608;2147483648;2147483648;if alias then 1031798784 else 1048576000].
Definition link(alias:bool)(bo bi:block)(po pi:ptrofs):Prop:=if alias then bo=bi/\po=pi else bo<>bi.
Definition Pre(alias:bool)(m:mem)(bo bi:block)(po pi:ptrofs):Prop:=link alias bo bi po pi/\WriteRegion m bo po 4/\Reads m bi pi 4 input.
Definition Returns(args:list val)(m:mem)(v:val)(mf:mem):Prop:=exists t,star Csem.step FivePprzFloatMatInv2d.Execution.ge(FivePprzFloatMatInv2d.Execution.entry args m)t(Returnstate v Kstop mf).
Definition Post(alias:bool)(m mf:mem)(bo:block)(po:ptrofs):Prop:=WriteRegion mf bo po 4/\Reads mf bo po 4(output alias)/\FiveInv2Case.Contract.Frame m mf bo po/\(forall b,Mem.valid_block m b->Mem.valid_block mf b)/\(forall ch b z p,Mem.valid_block m b->Mem.valid_access m ch b z p->Mem.valid_access mf ch b z p)/\Mem.loadbytes mf bo(Ptrofs.unsigned po)16=Some(encoded alias).
Definition finite32(f:float32):Prop:=is_finite 24 128 f=true.
Definition real32(f:float32):R:=B2R 24 128 f.
