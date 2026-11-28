From Stdlib Require Import List String ZArith.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FivePIDSupport Require Import Contract.
Require FivePIDResetSupport.Contract FivePIDFilteredSupport.Contract FivePIDFiltered.Spec.
Require FiveCrazyfliePID.Source FiveCrazyfliePID.Execution FiveCrazyfliePIDReset.Execution.
Import ListNotations.
Local Open Scope Z_scope.
Module R := FivePIDResetSupport.Contract.
Module F := FivePIDFilteredSupport.Contract.
Module P := FivePIDSupport.Contract.
Module PE := FiveCrazyfliePID.Execution.
Definition f32(z:Z):float32:=Float32.of_bits(Int.repr z).
Definition p8:ptrofs:=Ptrofs.repr 8.
Definition initial(history:bool)(j:nat):float32:=match j with
 |7%nat=>f32 1065353216
 |13%nat=>f32 1115684864
 |14%nat=>f32 1132462080
 |15%nat=>f32 1006632960
 |16%nat=>f32 3211853824
 |17%nat=>f32 1051328512
 |18%nat=>f32 1036517376
 |19%nat=>f32 1044905984
 |20%nat=>f32 1036517376
 |21%nat=>if history then f32 1065353216 else Float32.zero
 |_=>Float32.zero end.
Definition expected:float32:=f32 1049825792.
Definition after(history:bool)(j:nat):float32:=if history then
 match j with 4%nat|11%nat=>expected|21%nat=>f32 1064370176|22%nat=>f32 1065353216|_=>initial true j end
 else initial false j.
Definition packet(history:bool):list memval:=
 encode_val Mint64(Vlong(Int64.repr 1234605616436508552))++
 flat_map(fun j=>encode_val Mfloat32(Vsingle(initial history j)))(seq 0 23)++
 encode_val Mbool(Vint Int.one)++repeat(Byte(Byte.repr 0))3++
 encode_val Mint64(Vlong(Int64.repr 11072869122414935808)).
Record Layout:Type:={pid_a:block;pid_b:block;before_a:block;before_b:block;hist_a:block;hist_b:block;ret_a:block;ret_b:block;word_a:block;word_b:block;fields_a:block;fields_b:block}.
Definition buffers(q:Layout):list(block*Z):=[(pid_a q,112);(pid_b q,112);(before_a q,112);(before_b q,112);(hist_a q,8);(hist_b q,8);(ret_a q,4);(ret_b q,4);(word_a q,4);(word_b q,4);(fields_a q,92);(fields_b q,92)].
Record Admissible(m:mem)(q:Layout):Prop:={
 initial_distinct:NoDup(map fst(buffers q));
 initial_writable:forall b n,In(b,n)(buffers q)->Mem.range_perm m b 0 n Cur Writable;
 initial_a:Mem.loadbytes m(pid_a q)0 112=Some(packet false);
 initial_b:Mem.loadbytes m(pid_b q)0 112=Some(packet true)
}.
Fixpoint Allocated(m:mem)(bs:list(block*Z))(mf:mem):Prop:=match bs with
 |[]=>mf=m|(b,n)::rest=>exists ma,Mem.alloc m 0 n=(ma,b)/\Allocated ma rest mf end.
Definition CopyPre(m:mem)(dst:block)(d:Z)(src:block)(s n:Z):Prop:=
 dst<>src/\0<=d/\d+n<=Ptrofs.max_unsigned/\0<=s/\s+n<=Ptrofs.max_unsigned/\
 Mem.range_perm m src s(s+n)Cur Readable/\Mem.range_perm m dst d(d+n)Cur Writable.
Definition Copy(m:mem)(dst:block)(d:Z)(src:block)(s n:Z)(mf:mem):Prop:=
 exists bytes,Mem.loadbytes m src s n=Some bytes/\Mem.storebytes m dst d bytes=Some mf/\
 extcall_memcpy_sem n 1 (Genv.to_senv(genv_genv PE.ge))[Vptr dst(Ptrofs.repr d);Vptr src(Ptrofs.repr s)]m E0 Vundef mf.
Record Driver(q:Layout)(m:mem):Type:={
 run_m1:mem;run_m2:mem;run_m3:mem;run_m4:mem;run_m5:mem;run_m6:mem;run_m7:mem;run_m8:mem;run_m9:mem;run_m10:mem;run_m11:mem;run_m12:mem;run_m13:mem;run_final:mem;run_a:val;run_b:val;
 run_before_a:Copy m(before_a q)0(pid_a q)0 112 run_m1;
 run_before_b:Copy run_m1(before_b q)0(pid_b q)0 112 run_m2;
 run_reset_a:R.Returns(pid_a q)p8 Float32.zero run_m2 Vundef run_m3;
 run_reset_b:R.Returns(pid_b q)p8 Float32.zero run_m3 Vundef run_m4;
 run_hist_a:Copy run_m4(hist_a q)0(pid_a q)92 8 run_m5;
 run_hist_b:Copy run_m5(hist_b q)0(pid_b q)92 8 run_m6;
 run_update_a:P.Returns[Vptr(pid_a q)p8;Vsingle Float32.zero;Vint Int.zero]run_m6 run_a run_m7;
 run_store_a:Mem.store Mfloat32 run_m7(ret_a q)0 run_a=Some run_m8;
 run_update_b:P.Returns[Vptr(pid_b q)p8;Vsingle Float32.zero;Vint Int.zero]run_m8 run_b run_m9;
 run_store_b:Mem.store Mfloat32 run_m9(ret_b q)0 run_b=Some run_m10;
 run_word_a:Copy run_m10(word_a q)0(ret_a q)0 4 run_m11;
 run_word_b:Copy run_m11(word_b q)0(ret_b q)0 4 run_m12;
 run_fields_a:Copy run_m12(fields_a q)0(pid_a q)8 92 run_m13;
 run_fields_b:Copy run_m13(fields_b q)0(pid_b q)8 92 run_final
}.
Definition ranges(q:Layout):list(block*Z*Z):=
 map(fun off=>(pid_a q,8+off,4))F.dirty++map(fun off=>(pid_b q,8+off,4))F.dirty++
 map(fun bn=>(fst bn,0,snd bn))(skipn 2(buffers q)).
Definition Changed(q:Layout)(b:block)(z:Z):Prop:=exists bb o n,In(bb,o,n)(ranges q)/\b=bb/\o<=z<o+n.
Definition GlobalFrame(q:Layout)(m mf:mem):Prop:=forall b z,Mem.valid_block m b->~Changed q b z->Mem.loadbytes mf b z 1=Mem.loadbytes m b z 1.
Definition Word(m:mem)(b:block)(z:Z)(bits:int):Prop:=Mem.load Mint32 m b z=Some(Vint bits).
Definition equality(q:Layout):expr:=Ebinop Oeq(Evalof(Eloc(word_a q)Ptrofs.zero Full tuint)tuint)(Evalof(Eloc(word_b q)Ptrofs.zero Full tuint)tuint)tint.
Definition EqualityFalse(q:Layout)(m:mem):Prop:=forall f k e,
 star Csem.step PE.ge(ExprState f(equality q)k e m)E0(ExprState f(Eval(Vint Int.zero)tint)k e m).
Definition ResetBytes(q:Layout){m:mem}(d:Driver q m):Prop:=
 Mem.loadbytes(run_m4 q _ d)(pid_a q)0 112=Some(packet false)/\Mem.loadbytes(run_m4 q _ d)(pid_b q)0 112=Some(packet true).
Record Observed(q:Layout)(m:mem)(d:Driver q m):Prop:={
 obs_values:run_a q m d=Vsingle Float32.zero/\run_b q m d=Vsingle expected;
 obs_reset_bytes:ResetBytes q d;
 obs_before_bytes:Mem.loadbytes(run_final q m d)(before_a q)0 112=Some(packet false)/\Mem.loadbytes(run_final q m d)(before_b q)0 112=Some(packet true);
 obs_history:Word(run_final q m d)(hist_a q)0 Int.zero/\Word(run_final q m d)(hist_a q)4 Int.zero/\Word(run_final q m d)(hist_b q)0(Int.repr 1065353216)/\Word(run_final q m d)(hist_b q)4 Int.zero;
 obs_output_words:Word(run_final q m d)(word_a q)0 Int.zero/\Word(run_final q m d)(word_b q)0(Int.repr 1049825792);
 obs_fields:forall j,(j<23)%nat->Word(run_final q m d)(fields_a q)(4*Z.of_nat j)(Float32.to_bits(after false j))/\Word(run_final q m d)(fields_b q)(4*Z.of_nat j)(Float32.to_bits(after true j));
 obs_objects:F.PidMemory(run_final q m d)(pid_a q)p8(after false)/\F.PidMemory(run_final q m d)(pid_b q)p8(after true);
 obs_byte_frame:forall z,0<=z<112->~P.footprint F.dirty(z-8)->
  Mem.load Mint8unsigned(run_final q m d)(pid_a q)z=Mem.load Mint8unsigned(run_final q m d)(before_a q)z/\Mem.load Mint8unsigned(run_final q m d)(pid_b q)z=Mem.load Mint8unsigned(run_final q m d)(before_b q)z;
 obs_global_frame:GlobalFrame q m(run_final q m d);
 obs_valid:forall b,Mem.valid_block m b->Mem.valid_block(run_final q m d)b;
 obs_false:EqualityFalse q(run_final q m d)
}.
Definition Safe(q:Layout)(m:mem)(d:Driver q m):Prop:=
 no_error FiveCrazyfliePIDReset.Execution.ge(FiveCrazyfliePIDReset.Execution.entry[Vptr(pid_a q)p8;Vsingle Float32.zero](run_m2 q m d))/\
 no_error FiveCrazyfliePIDReset.Execution.ge(FiveCrazyfliePIDReset.Execution.entry[Vptr(pid_b q)p8;Vsingle Float32.zero](run_m3 q m d))/\
 no_error PE.ge(PE.entry[Vptr(pid_a q)p8;Vsingle Float32.zero;Vint Int.zero](run_m6 q m d))/\
 no_error PE.ge(PE.entry[Vptr(pid_b q)p8;Vsingle Float32.zero;Vint Int.zero](run_m8 q m d)).
Definition SourceGuard(q:Layout)(m:mem)(d:Driver q m):Prop:=
 (forall t st,star Csem.step PE.ge(PE.entry[Vptr(pid_a q)p8;Vsingle Float32.zero;Vint Int.zero](run_m6 q m d))t st->FivePIDFiltered.Spec.SourceControl st)/\
 (forall t st,star Csem.step PE.ge(PE.entry[Vptr(pid_b q)p8;Vsingle Float32.zero;Vint Int.zero](run_m8 q m d))t st->FivePIDFiltered.Spec.SourceControl st).
Definition CopyPositions(q:Layout)(m:mem)(d:Driver q m):Prop:=
 CopyPre m(before_a q)0(pid_a q)0 112/\CopyPre(run_m1 q m d)(before_b q)0(pid_b q)0 112/\
 CopyPre(run_m4 q m d)(hist_a q)0(pid_a q)92 8/\CopyPre(run_m5 q m d)(hist_b q)0(pid_b q)92 8/\
 CopyPre(run_m10 q m d)(word_a q)0(ret_a q)0 4/\CopyPre(run_m11 q m d)(word_b q)0(ret_b q)0 4/\
 CopyPre(run_m12 q m d)(fields_a q)0(pid_a q)8 92/\CopyPre(run_m13 q m d)(fields_b q)0(pid_b q)8 92.
