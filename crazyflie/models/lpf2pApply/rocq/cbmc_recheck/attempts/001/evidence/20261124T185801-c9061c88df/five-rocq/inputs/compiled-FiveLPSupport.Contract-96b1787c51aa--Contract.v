From Stdlib Require Import List ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Csem Smallstep.
From FivePIDSupport Require Import Contract.
From FiveCrazyflieLPF2P Require Import Execution.
Import ListNotations.
Local Open Scope Z_scope.
Record LPMemory(m:mem)(b:block)(p:ptrofs)(s:Snapshot):Prop:={
 lp_offset:0<=base p /\ base p+28<=Ptrofs.max_unsigned;
 lp_load:forall j,(j<7)%nat->Mem.load Mfloat32 m b(base p+float_offset j)=Some(Vsingle(s j));
 lp_write:forall j,(j<7)%nat->Mem.valid_access m Mfloat32 b(base p+float_offset j) Writable
}.
Definition Coefficients(s:Snapshot):Prop:=
 (47/50<= -real32(s 0%nat)<=189/200)%R /\
 (83/250<=real32(s 1%nat)<=167/500)%R /\
 (3/32<=real32(s 2%nat)<=1/8)%R /\
 (3/16<=real32(s 3%nat)<=1/4)%R /\
 (3/32<=real32(s 4%nat)<=1/8)%R /\
 (forall j,(j<5)%nat->finite32(s j)).
Definition LPDomain(s:Snapshot)(sample:float32):Prop:=
 Coefficients s /\ Bounded(s 5%nat)262144 /\ Bounded(s 6%nat)262144 /\Bounded sample 4096.
Definition LPPrecondition(args:list val)(m:mem):Prop:=
 exists b p s x,args=[Vptr b p;Vsingle x]/\LPMemory m b p s/\LPDomain s x.
Definition raw(s:Snapshot)(x:float32):float32:=
 Float32.sub(Float32.sub x(Float32.mul(s 5%nat)(s 0%nat)))(Float32.mul(s 6%nat)(s 1%nat)).
Definition lp_output(s:Snapshot)(x:float32):float32:=
 Float32.add(Float32.add(Float32.mul(raw s x)(s 2%nat))(Float32.mul(s 5%nat)(s 3%nat)))(Float32.mul(s 6%nat)(s 4%nat)).
Definition lp_updated(s:Snapshot)(x:float32)(j:nat):float32:=match j with 5%nat=>raw s x|6%nat=>s 5%nat|_=>s j end.
Definition lp_dirty:list Z:=[20;24].
Definition LPReturns(args:list val)(m:mem)(v:val)(mf:mem):Prop:=
 exists t,star Csem.step FiveCrazyflieLPF2P.Execution.ge(FiveCrazyflieLPF2P.Execution.entry args m)t(Returnstate v Kstop mf).
Definition LPCallSummary:Prop:=forall b p s x m,
 LPMemory m b p s->LPDomain s x->exists mf,
 LPReturns[Vptr b p;Vsingle x]m(Vsingle(lp_output s x))mf/\LPMemory mf b p(lp_updated s x)/\Frame m mf b p lp_dirty.
Definition LPEveryCallSummary:Prop:=forall b p s x m,
 LPMemory m b p s->LPDomain s x->forall v mf,
 LPReturns[Vptr b p;Vsingle x]m v mf->v=Vsingle(lp_output s x)/\LPMemory mf b p(lp_updated s x)/\Frame m mf b p lp_dirty.
