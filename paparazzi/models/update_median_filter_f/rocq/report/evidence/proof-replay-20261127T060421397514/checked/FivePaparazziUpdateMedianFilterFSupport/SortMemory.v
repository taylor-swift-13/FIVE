From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Csyntax Csyntaxdefs Csem.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import SourceShape MedianMemory.
Import ListNotations.
Local Open Scope Z_scope.

Record SortContext(e:env)(b:block)(ofs:ptrofs)(n:Z)(bp bi bj bt:block):Prop:={
 ctx_filter:e!Source._filter=Some(bp,tptr FilterTy);
 ctx_i:e!Source._i=Some(bi,tint);
 ctx_j:e!Source._j=Some(bj,tint);
 ctx_temp:e!Source._temp=Some(bt,tfloat);
 ctx_object_separate:b<>bp /\ b<>bi /\ b<>bj /\ b<>bt;
 ctx_local_separate:bp<>bi /\ bp<>bj /\ bp<>bt /\ bi<>bj /\ bi<>bt /\ bj<>bt;
 ctx_nowrap:Ptrofs.unsigned ofs+108<=Ptrofs.modulus;
 ctx_aligned:(4|Ptrofs.unsigned ofs);
 ctx_window:1<=n<=13
}.
Record SortMemory(e:env)(b:block)(ofs:ptrofs)(n:Z)(bp:block)(m:mem):Prop:={
 sort_free:forall id bx ty,e!id=Some(bx,ty)->Mem.range_perm m bx 0(sizeof ge ty)Cur Freeable;
 sort_writable:Mem.range_perm m b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+108)Cur Writable;
 sort_pointer:Mem.load Mint64 m bp 0=Some(Vptr b ofs);
 sort_size:Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint(Int.repr n));
 sort_samples:FloatArray m b(Ptrofs.unsigned ofs+52)n
}.

Lemma sort_local_store : forall e b ofs n bp m mf ch bx v,
 SortMemory e b ofs n bp m -> b<>bx -> bp<>bx ->
 Mem.store ch m bx 0 v=Some mf -> SortMemory e b ofs n bp mf.
Proof.
 intros e b ofs n bp m mf ch bx v C B P ST;destruct C as[FREE WR PTR SIZE ARR];constructor.
 - intros id bb ty E z Z;eapply Mem.perm_store_1;[exact ST|eapply FREE;eauto].
 - eapply range_store;eauto.
 - erewrite Mem.load_store_other;[exact PTR|exact ST|left;exact P].
 - erewrite Mem.load_store_other;[exact SIZE|exact ST|left;exact B].
 - intros k K;destruct(ARR k K)as[f LD];exists f;erewrite Mem.load_store_other;[exact LD|exact ST|left;exact B].
Qed.
Lemma sort_array_store : forall e b ofs n bp m mf k f,
 SortMemory e b ofs n bp m -> 1<=n<=13 -> b<>bp -> 0<=k<n ->
 Mem.store Mfloat32 m b(Ptrofs.unsigned ofs+52+4*k)(Vsingle f)=Some mf ->
 SortMemory e b ofs n bp mf.
Proof.
 intros e b ofs n bp m mf k f C N BP K ST;destruct C as[FREE WR PTR SIZE ARR];constructor.
 - intros id bb ty E z Z;eapply Mem.perm_store_1;[exact ST|eapply FREE;eauto].
 - eapply range_store;eauto.
 - erewrite Mem.load_store_other;[exact PTR|exact ST|left;congruence].
 - erewrite Mem.load_store_other;[exact SIZE|exact ST|right;right;cbn[size_chunk];lia].
 - eapply float_store_array;[exact ARR|]. replace(Ptrofs.unsigned ofs+52+4*k)with(Ptrofs.unsigned ofs+52+4*k)in ST by lia;exact ST.
Qed.
Lemma sort_local_access : forall e b ofs n bp m id bx ty ch,
 SortMemory e b ofs n bp m -> e!id=Some(bx,ty) ->
 sizeof ge ty=4 -> size_chunk ch=4 -> align_chunk ch=4 ->
 Mem.valid_access m ch bx 0 Writable.
Proof.
 intros e b ofs n bp m id bx ty ch C E SZ CH AL;split.
 - intros z Z;eapply Mem.perm_implies;[apply(sort_free _ _ _ _ _ _ C id bx ty E);rewrite SZ;rewrite CH in Z;exact Z|constructor].
 - rewrite AL;exists 0;lia.
Qed.
Lemma sort_local_int_exists : forall e b ofs n bp m id bx i,
 SortMemory e b ofs n bp m -> e!id=Some(bx,tint) ->
 exists mf,Mem.store Mint32 m bx 0(Vint(Int.repr i))=Some mf.
Proof. intros;destruct(Mem.valid_access_store m Mint32 bx 0(Vint(Int.repr i))ltac:(eapply sort_local_access;eauto;reflexivity))as[mf ST];eauto. Qed.
Lemma sort_local_float_exists : forall e b ofs n bp m id bx f,
 SortMemory e b ofs n bp m -> e!id=Some(bx,tfloat) ->
 exists mf,Mem.store Mfloat32 m bx 0(Vsingle f)=Some mf.
Proof. intros;destruct(Mem.valid_access_store m Mfloat32 bx 0(Vsingle f)ltac:(eapply sort_local_access;eauto;reflexivity))as[mf ST];eauto. Qed.
Lemma sort_array_exists : forall e b ofs n bp m k f,
 SortMemory e b ofs n bp m -> (4|Ptrofs.unsigned ofs) ->
 1<=n<=13 -> 0<=k<n ->
 exists mf,Mem.store Mfloat32 m b(Ptrofs.unsigned ofs+52+4*k)(Vsingle f)=Some mf.
Proof.
 intros e b ofs n bp m k f C AL N K.
 eapply float_store_exists with(o:=Ptrofs.unsigned ofs+52)(lo:=Ptrofs.unsigned ofs)(hi:=Ptrofs.unsigned ofs+108)(k:=k).
 - exact(sort_writable _ _ _ _ _ _ C).
 - destruct AL as[q EQ];exists(q+13);lia.
 - lia.
 - lia.
Qed.

Definition IntSlot(m:mem)(b:block)(i:Z):Prop:=Mem.load Mint32 m b 0=Some(Vint(Int.repr i)).
Definition FloatSlot(m:mem)(b:block)(f:float32):Prop:=Mem.load Mfloat32 m b 0=Some(Vsingle f).
Lemma intslot_store_same : forall m mf b i,
 Mem.store Mint32 m b 0(Vint(Int.repr i))=Some mf -> IntSlot mf b i.
Proof. intros;unfold IntSlot;exact(Mem.load_store_same _ _ _ _ _ _ H). Qed.
Lemma floatslot_store_same : forall m mf b f,
 Mem.store Mfloat32 m b 0(Vsingle f)=Some mf -> FloatSlot mf b f.
Proof. intros;unfold FloatSlot;exact(Mem.load_store_same _ _ _ _ _ _ H). Qed.
Lemma intslot_store_other : forall m mf b i ch bb o v,
 IntSlot m b i -> b<>bb -> Mem.store ch m bb o v=Some mf -> IntSlot mf b i.
Proof. intros;unfold IntSlot in *;erewrite Mem.load_store_other;eauto. Qed.
Lemma floatslot_store_other : forall m mf b f ch bb o v,
 FloatSlot m b f -> b<>bb -> Mem.store ch m bb o v=Some mf -> FloatSlot mf b f.
Proof. intros;unfold FloatSlot in *;erewrite Mem.load_store_other;eauto. Qed.
Definition slot_value(m:mem)(b:block):Z:=match Mem.load Mint32 m b 0 with Some(Vint i)=>Int.signed i|_=>0 end.
Lemma slot_value_known : forall m b i,IntSlot m b i -> -1<=i<=13 -> slot_value m b=i.
Proof. intros;unfold slot_value,IntSlot in *;rewrite H;apply Int.signed_repr;change(-2147483648<=i<=2147483647);lia. Qed.
Print Assumptions sort_local_store.
Print Assumptions sort_array_store.
