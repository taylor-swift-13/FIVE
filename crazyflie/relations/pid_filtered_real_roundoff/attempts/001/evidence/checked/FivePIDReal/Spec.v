From Stdlib Require Import List Reals ZArith.
From compcert Require Import Integers Floats AST Values Memory Csem Smallstep.
From FivePIDSupport Require Import Contract.
Import ListNotations.
Local Open Scope R_scope.
Definition C(L x:R):R:=if Req_EM_T L 0 then x else Rmax(-L)(Rmin L x).
Definition deltaI:R:=1/131072.
Definition deltaU:R:=1/16.
Definition IEnvelope(n:nat):R:=Rmin 128(INR n*deltaI).
Definition set_desired(s:Snapshot)(r:float32):Snapshot:=fun j=>match j with O=>r|_=>s j end.
Fixpoint actual_state(s:Snapshot)(r y:nat->float32)(n:nat):Snapshot:=
 match n with O=>s|S k=>updated(set_desired(actual_state s r y k)(r k))(y k)end.
Fixpoint IReference(s:Snapshot)(r y:nat->float32)(n:nat):R:=
 match n with O=>real32(s 3%nat)|S k=>C 64(IReference s r y k+real32 h*(real32(r k)-real32(y k)))end.
Definition previous(s:Snapshot)(y:nat->float32)(k:nat):R:=
 match k with O=>real32(s 2%nat)|S j=>real32(y j)end.
Definition UReference(s:Snapshot)(r y:nat->float32)(k:nat):R:=
 C 256(real32(s 5%nat)*(real32(r k)-real32(y k))+
 real32(s 7%nat)*(-(real32(y k)-previous s y k)/real32 h)+
 real32(s 6%nat)*IReference s r y(S k)+real32(s 8%nat)*real32(r k)).
Definition Admissible(s:Snapshot)(r y:nat->float32):Prop:=
 Domain s(y O) /\forall k,Bounded(r k)16 /\Bounded(y k)16.
Inductive Driver(b:block)(p:ptrofs)(r y:nat->float32):nat->mem->mem->list val->Prop:=
|driver_zero:forall m,Driver b p r y O m m []
|driver_succ:forall n m0 m1 ms mf values v,
 Driver b p r y n m0 m1 values ->
 Mem.store Mfloat32 m1 b(base p)(Vsingle(r n))=Some ms ->
 Returns[Vptr b p;Vsingle(y n);Vint Int.zero]ms v mf ->
 Driver b p r y(S n)m0 mf(values++[v]).
Definition Observed(s:Snapshot)(r y:nat->float32)(n:nat)(b:block)(p:ptrofs)
 (m0 mf:mem)(values:list val):Prop:=
 length values=n /\Frame m0 mf b p(0%Z::dirty) /\
 (exists i,Mem.load Mfloat32 mf b(base p+12)%Z=Some(Vsingle i) /\finite32 i /\
 Rabs(real32 i-IReference s r y n)<=IEnvelope n) /\
 forall k,(k<n)%nat->exists u,nth_error values k=Some(Vsingle u) /\finite32 u /\
 Rabs(real32 u-UReference s r y k)<=Rmin 512(Rabs(real32(s 6%nat))*IEnvelope(S k)+deltaU).
Definition ExecutionExists:Prop:=forall s r y b p m0,
 Admissible s r y->PidMemory m0 b p s->forall n,
 exists mf values,Driver b p r y n m0 mf values /\Observed s r y n b p m0 mf values.
Definition EveryExecution:Prop:=forall s r y b p m0,
 Admissible s r y->PidMemory m0 b p s->forall n mf values,
 Driver b p r y n m0 mf values->Observed s r y n b p m0 mf values.
Definition Nonvacuity:Prop:=exists s r y b p m,
 Admissible s r y /\PidMemory m b p s.
