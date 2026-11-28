From Stdlib Require Import List ZArith.
From compcert Require Import Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Smallstep.
From FivePIDResetSupport Require Import Contract Copy.
Import ListNotations.
Local Open Scope Z_scope.
Record HarnessLayout:Type:={packet_block:block;snapshot_block:block;bits_block:block;actual_block:block;changed_block:block}.
Definition objects(q:HarnessLayout):list(block*Z):=[(packet_block q,112);(snapshot_block q,112);(bits_block q,4);(actual_block q,4);(changed_block q,16)].
Record Initial(m:mem)(q:HarnessLayout)(bytes:list memval)(bits:int):Prop:={
 h_distinct:NoDup(map fst(objects q));
 h_writable:forall b n,In(b,n)(objects q)->Mem.range_perm m b 0 n Cur Writable;
 h_length:length bytes=112%nat;
 h_bytes:Forall(fun mv=>exists c,mv=Byte c)bytes;
 h_packet:Mem.loadbytes m(packet_block q)0 112=Some bytes;
 h_bits:Mem.load Mint32 m(bits_block q)0=Some(Vint bits)
}.
Definition copy_env:=Genv.to_senv(genv_genv RE.ge).
Record HarnessDriver(q:HarnessLayout)(m:mem):Type:={
 hd_snapshot:mem;hd_actual:mem;hd_reset:mem;hd_final:mem;hd_value:float32;
 hd_copy_snapshot:Copied copy_env m(snapshot_block q)0(packet_block q)0 112 hd_snapshot;
 hd_copy_actual:Copied copy_env hd_snapshot(actual_block q)0(bits_block q)0 4 hd_actual;
 hd_load_actual:Mem.load Mfloat32 hd_actual(actual_block q)0=Some(Vsingle hd_value);
 hd_call:Returns(packet_block q)(Ptrofs.repr 8)hd_value hd_actual Vundef hd_reset;
 hd_copy_changed:Copied copy_env hd_reset(changed_block q)0(packet_block q)12 16 hd_final
}.
Definition expected_word(bits:int)(j:nat):int:=if Nat.eq_dec j 1%nat then bits else Int.zero.
Definition word_expr(q:HarnessLayout)(j:nat):expr:=Evalof(Eloc(changed_block q)(Ptrofs.repr(4*Z.of_nat j))Full tuint)tuint.
Definition word_check(q:HarnessLayout)(j:nat):expr:=Ebinop Oeq(word_expr q j)
 (if Nat.eq_dec j 1%nat then Evalof(Eloc(bits_block q)Ptrofs.zero Full tuint)tuint else Eval(Vint Int.zero)tint)tint.
Definition four_words(q:HarnessLayout):expr:=Eseqand(Eseqand(Eseqand(word_check q 0%nat)(word_check q 1%nat)tint)(word_check q 2%nat)tint)(word_check q 3%nat)tint.
Definition byte_check(q:HarnessLayout)(i:Z):expr:=Ebinop Oeq
 (Evalof(Eloc(packet_block q)(Ptrofs.repr i)Full tuchar)tuchar)
 (Evalof(Eloc(snapshot_block q)(Ptrofs.repr i)Full tuchar)tuchar)tint.
Definition ExprTrue(m:mem)(a:expr):Prop:=forall f k e,star Csem.step RE.ge(ExprState f a k e m)E0(ExprState f(Eval(Vint Int.one)tint)k e m).
Definition write_ranges(q:HarnessLayout):list(block*Z*Z):=[(packet_block q,12,16);(snapshot_block q,0,112);(actual_block q,0,4);(changed_block q,0,16)].
Definition OutsideHarness(q:HarnessLayout)(b:block)(z:Z):Prop:=forall bb o n,In(bb,o,n)(write_ranges q)->b<>bb \/ z<o \/ o+n<=z.
Record HarnessObserved(q:HarnessLayout)(m:mem)(bytes:list memval)(bits:int)(d:HarnessDriver q m):Prop:={
 ho_actual:hd_value q m d=Float32.of_bits bits;
 ho_words:forall j,(j<4)%nat->Mem.load Mint32(hd_final q m d)(changed_block q)(4*Z.of_nat j)=Some(Vint(expected_word bits j));
 ho_bits:Mem.load Mint32(hd_final q m d)(bits_block q)0=Some(Vint bits);
 ho_snapshot:Mem.loadbytes(hd_final q m d)(snapshot_block q)0 112=Some bytes;
 ho_word_assertion:ExprTrue(hd_final q m d)(four_words q);
 ho_byte_frame:forall i,0<=i<112->(i<12 \/28<=i)->
  exists c,Mem.load Mint8unsigned(hd_final q m d)(packet_block q)i=Some(Vint c)/\Mem.load Mint8unsigned(hd_final q m d)(snapshot_block q)i=Some(Vint c)/\ExprTrue(hd_final q m d)(byte_check q i);
 ho_history_assertion:forall i,92<=i<100->ExprTrue(hd_final q m d)(byte_check q i);
 ho_global_frame:forall b z,Mem.valid_block m b->OutsideHarness q b z->Mem.loadbytes(hd_final q m d)b z 1=Mem.loadbytes m b z 1;
 ho_valid:forall b,Mem.valid_block m b->Mem.valid_block(hd_final q m d)b
}.
Fixpoint Allocate(m:mem)(bs:list(block*Z))(mf:mem):Prop:=match bs with []=>mf=m|(b,n)::rest=>exists ma,Mem.alloc m 0 n=(ma,b)/\Allocate ma rest mf end.
Definition HarnessNonvacuity:Prop:=forall starting bits,exists q allocated zeroed initialized,
 Allocate starting(objects q)allocated/\
 Mem.storebytes allocated(packet_block q)0(repeat(Byte(Byte.repr 0))112)=Some zeroed/\
 Mem.store Mint32 zeroed(bits_block q)0(Vint bits)=Some initialized/\
 Initial initialized q(repeat(Byte(Byte.repr 0))112)bits.
Definition DriverResults:Prop:=forall m q bytes bits,Initial m q bytes bits->exists d:HarnessDriver q m,HarnessObserved q m bytes bits d.
Definition EveryResult:Prop:=forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,HarnessObserved q m bytes bits d.
Definition CopyChecks:Prop:=forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,
 CopyPre m(snapshot_block q)0(packet_block q)0 112/\
 CopyPre(hd_snapshot q m d)(actual_block q)0(bits_block q)0 4/\
 CopyPre(hd_reset q m d)(changed_block q)0(packet_block q)12 16.
Definition HarnessBounds:Prop:=forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,
 (forall mm,In mm[m;hd_snapshot q m d;hd_actual q m d;hd_reset q m d;hd_final q m d]->forall b n,In(b,n)(objects q)->Mem.range_perm mm b 0 n Cur Writable)/\
 (forall i,0<=i<=112->Ptrofs.unsigned(Ptrofs.repr i)=i/\Int.unsigned(Int.repr i)=i)/\
 (forall i,92<=i<100->0<=i<112).
