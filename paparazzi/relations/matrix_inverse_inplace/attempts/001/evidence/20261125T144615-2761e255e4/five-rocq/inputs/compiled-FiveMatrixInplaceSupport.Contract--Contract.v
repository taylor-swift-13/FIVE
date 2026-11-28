From Stdlib Require Import List ZArith Reals.
From compcert Require Import Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy Smallstep.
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

Definition p4:ptrofs:=Ptrofs.repr 4.
Definition zeros(_:Z):float32:=F 0.
Definition Packet(m:mem)(b:block)(f:Z->float32)(lo hi:Z):Prop:=
 Mem.range_perm m b 0 24 Cur Writable/\Reads m b p4 4 f/\Mem.load Mint32 m b 0=Some(Vint(Int.repr lo))/\Mem.load Mint32 m b 20=Some(Vint(Int.repr hi)).
Definition HarnessCase(m:mem)(src out ali wd wa ws:block):Prop:=
 NoDup[src;out;ali;wd;wa;ws]/\Packet m src input 287454020 1432778632/\Packet m out zeros 2443359172 3588683528/\Packet m ali input 422198092 1567522688/\
 Mem.range_perm m wd 0 16 Cur Writable/\Mem.range_perm m wa 0 16 Cur Writable/\Mem.range_perm m ws 0 16 Cur Writable.
Inductive InitPacket(start:mem)(f:Z->float32)(lo hi:Z):mem->block->Prop:=
|init_packet:forall allocated b m1 m2 m3 m4 m5 initialized,
 Mem.alloc start 0 24=(allocated,b)->Mem.store Mint32 allocated b 0(Vint(Int.repr lo))=Some m1->
 Mem.store Mfloat32 m1 b 4(Vsingle(f 0))=Some m2->Mem.store Mfloat32 m2 b 8(Vsingle(f 1))=Some m3->
 Mem.store Mfloat32 m3 b 12(Vsingle(f 2))=Some m4->Mem.store Mfloat32 m4 b 16(Vsingle(f 3))=Some m5->
 Mem.store Mint32 m5 b 20(Vint(Int.repr hi))=Some initialized->InitPacket start f lo hi initialized b.
Definition AllocatedHarness(start initialized:mem)(src out ali wd wa ws:block):Prop:=
 exists m1 m2 m3 m4 m5,InitPacket start input 287454020 1432778632 m1 src/\InitPacket m1 zeros 2443359172 3588683528 m2 out/\InitPacket m2 input 422198092 1567522688 m3 ali/\
 Mem.alloc m3 0 16=(m4,wd)/\Mem.alloc m4 0 16=(m5,wa)/\Mem.alloc m5 0 16=(initialized,ws).
Definition CopyPre(m:mem)(src:block)(p:ptrofs)(dst:block):Prop:=src<>dst/\Ptrofs.unsigned p+16<=Ptrofs.max_unsigned/\Mem.range_perm m src(Ptrofs.unsigned p)(Ptrofs.unsigned p+16)Cur Readable/\Mem.range_perm m dst 0 16 Cur Writable.
Definition Copied(m mf:mem)(src:block)(p:ptrofs)(dst:block):Prop:=exists bytes,
 Mem.loadbytes m src(Ptrofs.unsigned p)16=Some bytes/\Mem.storebytes m dst 0 bytes=Some mf/\
 extcall_memcpy_sem 16 1(Genv.to_senv(Csem.genv_genv FivePprzFloatMatInv2d.Execution.ge))[Vptr dst Ptrofs.zero;Vptr src p]m E0 Vundef mf/\Mem.loadbytes mf dst 0 16=Some bytes/\
 (forall b z n,b<>dst\/z+n<=0\/16<=z->Mem.loadbytes mf b z n=Mem.loadbytes m b z n).
Definition WordLoads(m:mem)(b:block)(ws:list Z):Prop:=forall i,0<=i<4->Mem.load Mint32 m b(4*i)=Some(Vint(Int.repr(nth(Z.to_nat i)ws 0))).
Definition Cell(b:block)(i:Z):expr:=Evalof(Ederef(Ebinop Oadd(Eval(Vptr b Ptrofs.zero)(tptr tuint))(Eval(Vlong(Int64.repr i))tlong)(tptr tuint))tuint)tuint.
Definition WordEq(b:block)(i w:Z):expr:=Ebinop Oeq(Cell b i)(Eval(Vint(Int.repr w))tuint)tint.
Definition WordAssertion(b:block)(ws:list Z):expr:=fold_left(fun a i=>Eseqand a(WordEq b i(nth(Z.to_nat i)ws 0))tint)[1;2;3](WordEq b 0(nth 0 ws 0)).
Definition PairEq(b c:block)(i:Z):expr:=Ebinop Oeq(Cell b i)(Cell c i)tint.
Definition PairAssertion(b c:block):expr:=fold_left(fun a i=>Eseqand a(PairEq b c i)tint)[1;2;3](PairEq b c 0).
Definition Reduces(m:mem)(a:expr)(v:val):Prop:=forall C,Csem.context RV RV C->star Csem.step FivePprzFloatMatInv2d.Execution.ge(ExprState Source.f_float_mat_inv_2d(C a)Kstop empty_env m)E0(ExprState Source.f_float_mat_inv_2d(C(Eval v(typeof a)))Kstop empty_env m).
Definition PacketFrame(m mf:mem)(src out ali:block):Prop:=forall b z n,In b[src;out;ali]->z+n<=4\/20<=z->Mem.loadbytes mf b z n=Mem.loadbytes m b z n.
Definition CopyChecks:Prop:=forall m src p dst,CopyPre m src p dst->exists mf,Copied m mf src p dst/\
 (forall i,0<=i<=16->Mem.weak_valid_pointer m src(Ptrofs.unsigned p+i)=true/\Mem.weak_valid_pointer m dst i=true)/\
 (forall f,(forall i,0<=i<4->Mem.loadbytes m src(Ptrofs.unsigned p+4*i)4=Some(encode_val Mfloat32(Vsingle(f i))))->forall i,0<=i<4->Mem.load Mint32 mf dst(4*i)=Some(Vint(Float32.to_bits(f i)))).
Definition HarnessReplay:Prop:=forall m src out ali wd wa ws,HarnessCase m src out ali wd wa ws->exists md ma c1 c2 observed,
 Returns(Args out src p4 p4)m(Vint Int.zero)md/\Returns(Args ali ali p4 p4)md(Vint Int.zero)ma/\
 Post false m md out p4/\Post true md ma ali p4/\
 Copied ma c1 out p4 wd/\Copied c1 c2 ali p4 wa/\Copied c2 observed src p4 ws/\
 WordLoads observed wd(words false)/\WordLoads observed wa(words true)/\WordLoads observed ws[1073741824;0;0;1082130432]/\Reads observed src p4 4 input/\PacketFrame m observed src out ali/\
 Reduces observed(WordAssertion wd(words false))(Vint Int.one)/\Reduces observed(WordAssertion wa(words true))(Vint Int.one)/\
 Reduces observed(WordAssertion ws[1073741824;0;0;1082130432])(Vint Int.one)/\Reduces observed(PairAssertion wd wa)(Vint Int.zero)/\
 Mem.loadbytes observed out 4 16<>Mem.loadbytes observed ali 4 16.
