From Stdlib Require Import List ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Csem Smallstep.
From Flocq Require Import IEEE754.Binary.
From FiveCrazyfliePID Require Import Execution.
Import ListNotations.
Local Open Scope Z_scope.
Definition real32(f:float32):R:=B2R 24 128 f.
Definition finite32(f:float32):Prop:=is_finite 24 128 f=true.
Definition h:float32:=Float32.of_bits(Int.repr 1006632960).
Definition li:float32:=Float32.of_bits(Int.repr 1115684864).
Definition lu:float32:=Float32.of_bits(Int.repr 1132462080).
Definition Snapshot:=nat->float32.
Definition base(p:ptrofs):Z:=Ptrofs.unsigned p.
Definition float_offset(j:nat):Z:=4*Z.of_nat j.
Record PidMemory(m:mem)(b:block)(p:ptrofs)(s:Snapshot):Prop:={
 pid_offset:0<=base p /\ base p+96<=Ptrofs.max_unsigned;
 pid_load:forall j,(j<23)%nat->Mem.load Mfloat32 m b(base p+float_offset j)=Some(Vsingle(s j));
 pid_write:forall j,(j<23)%nat->Mem.valid_access m Mfloat32 b(base p+float_offset j) Writable;
 pid_enable:Mem.load Mbool m b(base p+92)=Some(Vint Int.zero);
 pid_enable_write:Mem.valid_access m Mbool b(base p+92) Writable
}.
Definition Bounded(x:float32)(limit:R):Prop:=finite32 x /\ (Rabs(real32 x)<=limit)%R.
Definition Domain(s:Snapshot)(measured:float32):Prop:=
 Bounded(s 0%nat)16 /\ Bounded(s 2%nat)16 /\ Bounded(s 3%nat)64 /\
 (forall j,In j[5%nat;6%nat;7%nat;8%nat]->Bounded(s j)16) /\
 s 13%nat=li /\ s 14%nat=lu /\ s 15%nat=h /\
 (forall j,(j<23)%nat->finite32(s j)) /\Bounded measured 16.
Definition Precondition(args:list val)(m:mem):Prop:=
 exists b p s measured,args=[Vptr b p;Vsingle measured;Vint Int.zero] /\
 PidMemory m b p s /\Domain s measured.
Definition dirty:list Z:=[4;8;12;16;36;40;44;48].
Definition footprint(offsets:list Z)(z:Z):Prop:=exists off,In off offsets /\off<=z<off+4.
Definition Frame(m mf:mem)(b:block)(p:ptrofs)(offsets:list Z):Prop:=
 forall bb z,Mem.valid_block m bb ->(bb<>b \/~footprint offsets(z-base p))->
 Mem.loadbytes mf bb z 1=Mem.loadbytes m bb z 1.
Definition Returns(args:list val)(m:mem)(v:val)(mf:mem):Prop:=
 exists t,star Csem.step Execution.ge(Execution.entry args m)t(Returnstate v Kstop mf).
Definition clip32(L x:float32):float32:=
 if Float32.cmp Clt x(Float32.neg L)then Float32.neg L else
 if Float32.cmp Cgt x L then L else x.
Definition error(s:Snapshot)(y:float32):float32:=Float32.sub(s 0%nat)y.
Definition derivative(s:Snapshot)(y:float32):float32:=Float32.div(Float32.neg(Float32.sub y(s 2%nat)))(s 15%nat).
Definition integral(s:Snapshot)(y:float32):float32:=
 clip32(s 13%nat)(Float32.add(s 3%nat)(Float32.mul(error s y)(s 15%nat))).
Definition outP(s:Snapshot)(y:float32):float32:=Float32.mul(s 5%nat)(error s y).
Definition outD(s:Snapshot)(y:float32):float32:=Float32.mul(s 7%nat)(derivative s y).
Definition outI(s:Snapshot)(y:float32):float32:=Float32.mul(s 6%nat)(integral s y).
Definition outFF(s:Snapshot):float32:=Float32.mul(s 8%nat)(s 0%nat).
Definition output(s:Snapshot)(y:float32):float32:=
 clip32(s 14%nat)(Float32.add(Float32.add(Float32.add(Float32.add Float32.zero(outP s y))(outD s y))(outI s y))(outFF s)).
Definition updated(s:Snapshot)(y:float32)(j:nat):float32:=
 match j with 1%nat=>error s y|2%nat=>y|3%nat=>integral s y|4%nat=>derivative s y|
 9%nat=>outP s y|10%nat=>outI s y|11%nat=>outD s y|12%nat=>outFF s|_=>s j end.
Definition CallSummary:Prop:=forall b p s y m,
 PidMemory m b p s->Domain s y->exists mf,
 Returns[Vptr b p;Vsingle y;Vint Int.zero]m(Vsingle(output s y))mf /\
 PidMemory mf b p(updated s y) /\Frame m mf b p dirty.

Definition EveryCallSummary:Prop:=forall b p s y m,
 PidMemory m b p s->Domain s y->forall v mf,
 Returns[Vptr b p;Vsingle y;Vint Int.zero]m v mf->
 v=Vsingle(output s y) /\PidMemory mf b p(updated s y) /\Frame m mf b p dirty.
