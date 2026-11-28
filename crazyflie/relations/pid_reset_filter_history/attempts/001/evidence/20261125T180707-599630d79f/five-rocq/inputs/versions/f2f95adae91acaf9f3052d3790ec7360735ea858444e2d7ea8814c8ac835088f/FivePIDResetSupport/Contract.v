From Stdlib Require Import List ZArith.
From compcert Require Import Integers Floats AST Values Memory Memdata Events Ctypes Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveShared.verification Require Import Obligations.
From FivePIDSupport Require Import Contract.
From FiveGuidanceAllOrder Require Import PureDenotation CallfreeExecution.
Require FiveCrazyfliePIDReset.Source FiveCrazyfliePIDReset.Execution.
Import ListNotations.
Local Open Scope Z_scope.
Module RS := FiveCrazyfliePIDReset.Source.
Module RE := FiveCrazyfliePIDReset.Execution.
Record ResetMemory(m:mem)(b:block)(p:ptrofs):Prop:={
 reset_offset:0<=base p /\ base p+96<=Ptrofs.max_unsigned;
 reset_range:Mem.range_perm m b(base p)(base p+96)Cur Writable;
 reset_align:(4|base p)
}.
Definition dirty:list Z:=[4;8;12;16].
Definition reset_value(x:float32)(j:nat):float32:=if Nat.eq_dec j 2%nat then x else Float32.zero.
Definition Precondition(args:list val)(m:mem):Prop:=exists b p x,
 args=[Vptr b p;Vsingle x]/\ResetMemory m b p.
Definition Returns(b:block)(p:ptrofs)(x:float32)(m:mem)(v:val)(mf:mem):Prop:=
 exists t,star Csem.step RE.ge(RE.entry[Vptr b p;Vsingle x]m)t(Returnstate v Kstop mf).
Definition Outside(b:block)(p:ptrofs)(bb:block)(z n:Z):Prop:=
 bb<>b \/ z+n<=base p+4 \/ base p+20<=z.
Record Post(m:mem)(b:block)(p:ptrofs)(x:float32)(v:val)(mf:mem):Prop:={
 post_void:v=Vundef;
 post_memory:ResetMemory mf b p;
 post_fields:forall j,In j[1%nat;2%nat;3%nat;4%nat]->
  Mem.load Mfloat32 mf b(base p+float_offset j)=Some(Vsingle(reset_value x j));
 post_field_bytes:forall j,In j[1%nat;2%nat;3%nat;4%nat]->
  Mem.loadbytes mf b(base p+float_offset j)4=Some(encode_val Mfloat32(Vsingle(reset_value x j)));
 post_frame:Frame m mf b p dirty;
 post_load_frame:forall ch bb z,Mem.valid_block m bb->Outside b p bb z(size_chunk ch)->
  Mem.load ch mf bb z=Mem.load ch m bb z;
 post_valid:forall bb,Mem.valid_block m bb->Mem.valid_block mf bb;
 post_access:forall ch bb z perm,Mem.valid_access m ch bb z perm->Mem.valid_access mf ch bb z perm
}.
Definition SourceWrites(m:mem)(b:block)(p:ptrofs)(x:float32)(mf:mem):Prop:=
 exists e ma mb m1 m2 m3 m4,
 Cexec.do_alloc_variables RE.ge empty_env m(fn_params RS.f_pidReset++fn_vars RS.f_pidReset)=(e,ma)/\
 Cexec.sem_bind_parameters RE.ge PureDenotation.quiet_world e ma(fn_params RS.f_pidReset)[Vptr b p;Vsingle x]=Some mb/\
 Mem.store Mfloat32 mb b(base p+4)(Vsingle Float32.zero)=Some m1/\
 Mem.store Mfloat32 m1 b(base p+8)(Vsingle x)=Some m2/\
 Mem.store Mfloat32 m2 b(base p+12)(Vsingle Float32.zero)=Some m3/\
 Mem.store Mfloat32 m3 b(base p+16)(Vsingle Float32.zero)=Some m4/\
 stmt_eval RE.ge e tvoid(fn_body RS.f_pidReset)mb=Some(Nnormal,m4)/\
 Mem.free_list m4(blocks_of_env RE.ge e)=Some mf.
Definition CallSummary:Prop:=forall b p x m,ResetMemory m b p->exists mf,
 Returns b p x m Vundef mf/\Post m b p x Vundef mf/\SourceWrites m b p x mf.
Definition EveryCallSummary:Prop:=forall b p x m,ResetMemory m b p->forall v mf,
 Returns b p x m v mf->Post m b p x v mf.
Definition Nonvacuous:Prop:=forall m x,exists ma b,
 Mem.alloc m 0 96=(ma,b)/\ResetMemory ma b Ptrofs.zero/\
 Precondition[Vptr b Ptrofs.zero;Vsingle x]ma.
