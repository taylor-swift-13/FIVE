From Stdlib Require Import List ZArith.
From compcert Require Import Integers Floats AST Values Memory Ctypes Csem.
From FivePaparazziGetTransportDelay Require Import Source.
Import ListNotations.
Local Open Scope Z_scope.
Definition ge : Csem.genv := Csem.globalenv Source.prog.
Definition TD := Tstruct Source._TransportDelay noattr.
Definition FloatArray (m:mem)(b:block)(o:Z) : Prop :=
 forall i,0<=i<20 -> exists f:float32,Mem.load Mfloat32 m b(o+4*i)=Some(Vsingle f).
Definition Ring(w d:Z) : Prop := 0<=w<20 /\ 0<=d<=20.
Definition SafeRing(w d:Z) : Prop := Ring w d /\ (w<>0 \/ d<>20).
Definition Memory(m:mem)(b:block)(ofs:ptrofs)(w d:Z):Prop :=
 Ptrofs.unsigned ofs+84<=Ptrofs.modulus /\
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs)=Some(Vint(Int.repr d)) /\
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+1)=Some(Vint(Int.repr w)) /\
 FloatArray m b(Ptrofs.unsigned ofs+4).
Definition initialized_precondition(args:list val)(m:mem):Prop :=
 exists b ofs w d,args=[Vptr b ofs] /\ Ring w d /\ Memory m b ofs w d.
Definition safe_precondition(args:list val)(m:mem):Prop :=
 exists b ofs w d,args=[Vptr b ofs] /\ SafeRing w d /\ Memory m b ofs w d.
Definition robust_precondition(args:list val)(m:mem):Prop :=
 exists b ofs w d,args=[Vptr b ofs] /\ 0<=w<20 /\ 0<=d<=19 /\ Memory m b ofs w d.
Definition entry(args:list val)(m:mem):Csem.state :=
 Callstate(Internal Source.f_get_transport_delay)args Kstop m.
