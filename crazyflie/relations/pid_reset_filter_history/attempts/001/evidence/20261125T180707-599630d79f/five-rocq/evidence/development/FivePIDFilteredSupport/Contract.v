From Stdlib Require Import List ZArith Reals.
From compcert Require Import Integers Floats AST Values Memory Memdata Csem Smallstep.
From FivePIDSupport Require Import Contract.
From FiveLPSupport Require Import Contract.
From FiveCrazyfliePID Require Import Execution.
Import ListNotations.
Local Open Scope Z_scope.
Record PidMemory(m:mem)(b:block)(p:ptrofs)(s:Snapshot):Prop:={
 pid_offset:0<=base p /\ base p+96<=Ptrofs.max_unsigned;
 pid_load:forall j,(j<23)%nat->Mem.load Mfloat32 m b(base p+float_offset j)=Some(Vsingle(s j));
 pid_write:forall j,(j<23)%nat->Mem.valid_access m Mfloat32 b(base p+float_offset j) Writable;
 pid_enable:Mem.load Mbool m b(base p+92)=Some(Vint Int.one);
 pid_enable_write:Mem.valid_access m Mbool b(base p+92) Writable
}.
Definition dirty:list Z:=[4;8;12;16;36;40;44;48;84;88].
Definition filter_view(s:Snapshot):Snapshot:=fun j=>s(16+j)%nat.
Definition FDomain(s:Snapshot)(y:float32):Prop:=
 FivePIDSupport.Contract.Domain s y/\Coefficients(filter_view s)/\Bounded(s 21%nat)262144/\Bounded(s 22%nat)262144.
Definition Precondition(args:list val)(m:mem):Prop:=exists b p s y,
 args=[Vptr b p;Vsingle y;Vint Int.zero]/\PidMemory m b p s/\FDomain s y.
Definition filtered_derivative(s:Snapshot)(y:float32):float32:=lp_output(filter_view s)(derivative s y).
Definition filtered_outD(s:Snapshot)(y:float32):float32:=Float32.mul(s 7%nat)(filtered_derivative s y).
Definition filtered_output(s:Snapshot)(y:float32):float32:=clip32(s 14%nat)(Float32.add(Float32.add(Float32.add(Float32.add Float32.zero(outP s y))(filtered_outD s y))(outI s y))(outFF s)).
Definition filtered_updated(s:Snapshot)(y:float32)(j:nat):float32:=match j with
 |4%nat=>filtered_derivative s y|11%nat=>filtered_outD s y
 |21%nat=>raw(filter_view s)(derivative s y)|22%nat=>s 21%nat|_=>updated s y j end.
