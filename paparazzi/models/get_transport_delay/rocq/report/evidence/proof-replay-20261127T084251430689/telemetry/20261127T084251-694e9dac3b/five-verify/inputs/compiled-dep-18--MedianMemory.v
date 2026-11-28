From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events.
From FiveShared.compcert_libc Require Import Library.
Import ListNotations.
Local Open Scope Z_scope.

(** Memory support for the unchanged median source.  These facts do not claim
    that an arbitrary Csem reachable state satisfies a loop invariant. *)
Definition FloatArray (m:mem) (b:block) (o n:Z) : Prop :=
 forall k, 0<=k<n -> exists f:float32,
   Mem.load Mfloat32 m b (o+4*k)=Some(Vsingle f).

Lemma loadbytes_slice : forall m b o n bytes d w,
 Mem.loadbytes m b o n=Some bytes ->
 0<=d -> 0<=w -> d+w<=n ->
 Mem.loadbytes m b(o+d)w=Some(firstn(Z.to_nat w)(skipn(Z.to_nat d)bytes)).
Proof.
 intros m b o n bytes d w ALL D W LIMIT.
 replace n with(d+(n-d))in ALL by lia.
 destruct(Mem.loadbytes_split _ _ _ _ _ _ ALL ltac:(lia)ltac:(lia))
   as[pre[rest[PRE[REST EQ]]]].
 assert(LPRE:length pre=Z.to_nat d)by(eapply Mem.loadbytes_length;exact PRE).
 assert(SK:skipn(Z.to_nat d)bytes=rest).
 { rewrite EQ,skipn_app,<-LPRE,skipn_all,Nat.sub_diag;reflexivity. }
 replace(n-d)with(w+(n-d-w))in REST by lia.
 destruct(Mem.loadbytes_split _ _ _ _ _ _ REST ltac:(lia)ltac:(lia))
   as[part[tail[PART[TAIL REQ]]]].
 assert(LPART:length part=Z.to_nat w)by(eapply Mem.loadbytes_length;exact PART).
 assert(FIRST:firstn(Z.to_nat w)rest=part).
 { rewrite REQ,firstn_app,<-LPART,firstn_all,Nat.sub_diag;cbn;apply app_nil_r. }
 rewrite SK,FIRST;exact PART.
Qed.

Lemma range_readable : forall m b lo hi,
 Mem.range_perm m b lo hi Cur Writable ->
 Mem.range_perm m b lo hi Cur Readable.
Proof. intros m b lo hi WR z Z;eapply Mem.perm_implies;[apply WR;exact Z|constructor]. Qed.

Lemma range_store : forall ch m b o v mf,
 Mem.store ch m b o v=Some mf ->
 forall bb lo hi p,Mem.range_perm m bb lo hi Cur p ->
 Mem.range_perm mf bb lo hi Cur p.
Proof. intros ch m b o v mf ST bb lo hi p WR z Z;eapply Mem.perm_store_1;eauto. Qed.

Lemma range_storebytes : forall m b o bytes mf,
 Mem.storebytes m b o bytes=Some mf ->
 forall bb lo hi p,Mem.range_perm m bb lo hi Cur p ->
 Mem.range_perm mf bb lo hi Cur p.
Proof. intros m b o bytes mf ST bb lo hi p WR z Z;eapply Mem.perm_storebytes_1;eauto. Qed.

Lemma float_cell_access : forall m b o lo hi k p,
 Mem.range_perm m b lo hi Cur p -> (4|o) ->
 lo<=o+4*k -> o+4*k+4<=hi ->
 Mem.valid_access m Mfloat32 b(o+4*k)p.
Proof.
 intros m b o lo hi k p WR AL LOW HIGH;split.
 - intros z Z;apply WR;cbn[size_chunk]in Z;lia.
 - change(4|o+4*k);destruct AL as[q EQ];exists(q+k);lia.
Qed.

Lemma float_store_exists : forall m b o lo hi k f,
 Mem.range_perm m b lo hi Cur Writable -> (4|o) ->
 lo<=o+4*k -> o+4*k+4<=hi ->
 exists mf,Mem.store Mfloat32 m b(o+4*k)(Vsingle f)=Some mf.
Proof. intros;destruct(Mem.valid_access_store m Mfloat32 b(o+4*k)(Vsingle f) ltac:(eapply float_cell_access;eauto))as[mf ST];exists mf;exact ST. Qed.

Lemma float_store_array : forall m mf b o n k f,
 FloatArray m b o n -> Mem.store Mfloat32 m b(o+4*k)(Vsingle f)=Some mf ->
 FloatArray mf b o n.
Proof.
 intros m mf b o n k f ARR ST j J.
 destruct(Z.eq_dec j k)as[->|NE].
 - exists f;pose proof(Mem.load_store_same _ _ _ _ _ _ ST)as LD;exact LD.
 - destruct(ARR j J)as[g LD];exists g.
   rewrite(Mem.load_store_other _ _ _ _ _ _ ST Mfloat32 b(o+4*j));[exact LD|].
   cbn[size_chunk];right;lia.
Qed.

Lemma raw_store_initializes : forall m mf b o n k f,
 0<=k<n ->
 (forall j,0<=j<n -> j<>k -> exists g:float32,
  Mem.load Mfloat32 m b(o+4*j)=Some(Vsingle g)) ->
 Mem.store Mfloat32 m b(o+4*k)(Vsingle f)=Some mf ->
 FloatArray mf b o n.
Proof.
 intros m mf b o n k f K ARR ST j J.
 destruct(Z.eq_dec j k)as[->|NE].
 - exists f;exact(Mem.load_store_same _ _ _ _ _ _ ST).
 - destruct(ARR j J NE)as[g LD];exists g.
   rewrite(Mem.load_store_other _ _ _ _ _ _ ST Mfloat32 b(o+4*j));[exact LD|].
   cbn[size_chunk];right;lia.
Qed.

(** Exact byte copy, with undefined bytes and pointer fragments retained. *)
Definition ByteCopy(m:mem)(dst:block)(d:Z)(src:block)(s n:Z)(mf:mem):Prop :=
 exists bytes,Mem.loadbytes m src s n=Some bytes /\
              Mem.storebytes m dst d bytes=Some mf.

Lemma bytecopy_exists : forall m dst d src s n,
 0<=n ->
 Mem.range_perm m src s(s+n)Cur Readable ->
 Mem.range_perm m dst d(d+n)Cur Writable ->
 exists mf,ByteCopy m dst d src s n mf.
Proof.
 intros m dst d src s n N RD WR.
 destruct(Mem.range_perm_loadbytes m src s n RD)as[bytes LOAD].
 assert(LEN:Z.of_nat(length bytes)=n).
 { rewrite(Mem.loadbytes_length _ _ _ _ _ LOAD),Z2Nat.id by lia;reflexivity. }
 destruct(Mem.range_perm_storebytes m dst d bytes ltac:(rewrite LEN;exact WR))as[mf STORE].
 exists mf,bytes;auto.
Qed.

Lemma bytecopy_bytes : forall m dst d src s n mf,
 0<=n -> ByteCopy m dst d src s n mf ->
 exists bytes,Mem.loadbytes m src s n=Some bytes /\ Mem.loadbytes mf dst d n=Some bytes.
Proof.
 intros m dst d src s n mf N[bytes[RD ST]];exists bytes;split;[exact RD|].
 pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ ST)as LD.
 rewrite(Mem.loadbytes_length _ _ _ _ _ RD),Z2Nat.id in LD by lia;exact LD.
Qed.

Lemma bytecopy_perm : forall m dst d src s n mf,
 ByteCopy m dst d src s n mf -> forall b z k p,Mem.perm m b z k p->Mem.perm mf b z k p.
Proof. intros m dst d src s n mf[bytes[RD ST]]b z k p P;eapply Mem.perm_storebytes_1;eauto. Qed.

Lemma bytecopy_range : forall m dst d src s n mf,
 ByteCopy m dst d src s n mf -> forall b lo hi p,
 Mem.range_perm m b lo hi Cur p -> Mem.range_perm mf b lo hi Cur p.
Proof. intros m dst d src s n mf CP b lo hi p WR z Z;eapply bytecopy_perm;[exact CP|apply WR;exact Z]. Qed.

Lemma bytecopy_frame : forall m dst d src s n mf,
 0<=n -> ByteCopy m dst d src s n mf ->
 forall ch b z,(b<>dst \/ z+size_chunk ch<=d \/ d+n<=z) ->
 Mem.load ch mf b z=Mem.load ch m b z.
Proof.
 intros m dst d src s n mf N[bytes[RD ST]]ch b z OUT.
 eapply Mem.load_storebytes_other;[exact ST|].
 rewrite(Mem.loadbytes_length _ _ _ _ _ RD),Z2Nat.id by lia;exact OUT.
Qed.

Lemma bytecopy_load : forall m dst d src s n mf ch k v,
 0<=k -> k+size_chunk ch<=n ->
 (align_chunk ch|s+k) -> (align_chunk ch|d+k) ->
 ByteCopy m dst d src s n mf -> Mem.load ch m src(s+k)=Some v ->
 Mem.load ch mf dst(d+k)=Some v.
Proof.
 intros m dst d src s n mf ch k v K LIMIT AS AD CP LD.
 destruct(bytecopy_bytes m dst d src s n mf ltac:(pose proof(size_chunk_pos ch);lia) CP)
   as[bytes[RD WR]].
 pose proof(loadbytes_slice m src s n bytes k(size_chunk ch)RD K ltac:(pose proof(size_chunk_pos ch);lia)LIMIT)as SR.
 pose proof(loadbytes_slice mf dst d n bytes k(size_chunk ch)WR K ltac:(pose proof(size_chunk_pos ch);lia)LIMIT)as DR.
 pose proof(Mem.loadbytes_load ch m src(s+k)_ SR AS)as SL.
 pose proof(Mem.loadbytes_load ch mf dst(d+k)_ DR AD)as DL.
 rewrite LD in SL;injection SL as EQ;rewrite <-EQ in DL;exact DL.
Qed.

Lemma bytecopy_float_array : forall m mf b s d n,
 0<=n -> (4|s) -> (4|d) ->
 FloatArray m b s n -> ByteCopy m b d b s(4*n)mf ->
 FloatArray mf b d n.
Proof.
 intros m mf b s d n N AS AD ARR CP k K.
 destruct(ARR k K)as[f LD];exists f.
 eapply(bytecopy_load m b d b s(4*n)mf Mfloat32(4*k)(Vsingle f));[lia|change(4*k+4<=4*n);lia| | |exact CP|exact LD].
 - change(4|s+4*k);destruct AS as[q EQ];exists(q+k);lia.
 - change(4|d+4*k);destruct AD as[q EQ];exists(q+k);lia.
Qed.

Lemma median_copy_preserves_control : forall m mf b o n,
 1<=n<=13 -> ByteCopy m b(o+52)b o(4*n)mf ->
 Mem.load Mint8unsigned mf b(o+104)=Mem.load Mint8unsigned m b(o+104) /\
 Mem.load Mint8unsigned mf b(o+105)=Mem.load Mint8unsigned m b(o+105).
Proof.
 intros m mf b o n N CP;split;eapply bytecopy_frame;try exact CP;try lia;
 cbn[size_chunk];right;right;lia.
Qed.

Lemma median_copy_official : forall ge m mf b os od n,
 Library.disjoint b(Ptrofs.unsigned od)b(Ptrofs.unsigned os)(Int64.unsigned n) ->
 ByteCopy m b(Ptrofs.unsigned od)b(Ptrofs.unsigned os)(Int64.unsigned n)mf ->
 Library.official_memcpy ge[Vptr b od;Vptr b os;Vlong n]m E0(Vptr b od)mf.
Proof.
 intros ge m mf b os od n DIS[bytes[RD ST]].
 apply(proj1(Library.memcpy_spec_is_official _ _ _ _ _ _)).
 econstructor;eauto.
Qed.

Print Assumptions raw_store_initializes.
Print Assumptions bytecopy_load.
Print Assumptions bytecopy_float_array.
Print Assumptions median_copy_preserves_control.
Print Assumptions median_copy_official.

Lemma float_store_preserves_control : forall m mf b o k f,
 0<=k<26 ->
 Mem.store Mfloat32 m b(o+4*k)(Vsingle f)=Some mf ->
 Mem.load Mint8unsigned mf b(o+104)=Mem.load Mint8unsigned m b(o+104) /\
 Mem.load Mint8unsigned mf b(o+105)=Mem.load Mint8unsigned m b(o+105).
Proof.
 intros m mf b o k f K ST;split;eapply Mem.load_store_other;[exact ST| |exact ST|];
 cbn[size_chunk];right;right;lia.
Qed.

Lemma index_store_preserves_array : forall m mf b o n v,
 0<=n<=26 -> FloatArray m b o n ->
 Mem.store Mint8unsigned m b(o+104)v=Some mf -> FloatArray mf b o n.
Proof.
 intros m mf b o n v N ARR ST k K;destruct(ARR k K)as[f LD];exists f.
 rewrite(Mem.load_store_other _ _ _ _ _ _ ST Mfloat32 b(o+4*k));[exact LD|].
 cbn[size_chunk];right;left;lia.
Qed.

Lemma index_store_preserves_size : forall m mf b o v,
 Mem.store Mint8unsigned m b(o+104)v=Some mf ->
 Mem.load Mint8unsigned mf b(o+105)=Mem.load Mint8unsigned m b(o+105).
Proof. intros;eapply Mem.load_store_other;[exact H|];cbn[size_chunk];right;right;lia. Qed.

Lemma byte_cell_access : forall m b lo hi z p,
 Mem.range_perm m b lo hi Cur p -> lo<=z<hi ->
 Mem.valid_access m Mint8unsigned b z p.
Proof.
 intros m b lo hi z p WR Z;split;[intros q Q;apply WR;cbn[size_chunk]in Q;lia|].
 change(1|z);exists z;lia.
Qed.

Lemma median_copy_exists : forall m b o n,
 1<=n<=13 -> Mem.range_perm m b o(o+108)Cur Writable ->
 exists mf,ByteCopy m b(o+52)b o(4*n)mf.
Proof.
 intros m b o n N WR;eapply bytecopy_exists;[lia| |].
 - intros z Z;eapply Mem.perm_implies;[apply WR;lia|constructor].
 - intros z Z;apply WR;lia.
Qed.

Print Assumptions float_store_preserves_control.
Print Assumptions index_store_preserves_array.
Print Assumptions median_copy_exists.

Lemma byte_repr_normalized : forall z,0<=z<256 ->
 Int.zero_ext 8(Int.repr z)=Int.repr z.
Proof.
 intros z Z;rewrite <- (Int.repr_unsigned(Int.zero_ext 8(Int.repr z))).
 rewrite Int.zero_ext_mod by(change(0<=8<32);lia).
 rewrite Int.unsigned_repr by(change(0<=z<=4294967295);lia).
 change(Int.repr(z mod 256)=Int.repr z);rewrite Z.mod_small by exact Z;reflexivity.
Qed.

(** The exact three memory operations preceding insertion sort, with dynamic
    byte count.  Control evaluation and Csem reachability are separate goals. *)
Theorem median_memory_prefix : forall m b o index size sample,
 (4|o) -> Mem.range_perm m b o(o+108)Cur Writable ->
 Mem.load Mint8unsigned m b(o+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(o+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->
 0<=Int.unsigned index<Int.unsigned size ->
 (forall k,0<=k<Int.unsigned size -> k<>Int.unsigned index ->
   exists f:float32,Mem.load Mfloat32 m b(o+4*k)=Some(Vsingle f)) ->
 exists mr mi mf,
 Mem.store Mfloat32 m b(o+4*Int.unsigned index)(Vsingle sample)=Some mr /\
 Mem.store Mint8unsigned mr b(o+104)
   (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))=Some mi /\
 ByteCopy mi b(o+52)b o(4*Int.unsigned size)mf /\
 FloatArray mi b o(Int.unsigned size) /\
 FloatArray mf b(o+52)(Int.unsigned size) /\
 Mem.load Mint8unsigned mf b(o+104)=
   Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size))) /\
 Mem.load Mint8unsigned mf b(o+105)=Some(Vint size) /\
 Mem.range_perm mf b o(o+108)Cur Writable.
Proof.
 intros m b o index size sample AL WR IX SZ N K INIT.
 destruct(float_store_exists m b o o(o+108)(Int.unsigned index)sample WR AL ltac:(lia)ltac:(lia))
   as[mr RAW].
 assert(WRR:Mem.range_perm mr b o(o+108)Cur Writable)by(eapply range_store;eauto).
 assert(ARR:FloatArray mr b o(Int.unsigned size))by(eapply raw_store_initializes;eauto).
 destruct(float_store_preserves_control m mr b o(Int.unsigned index)sample ltac:(lia) RAW)as[IXR SZR].
 assert(BA:Mem.valid_access mr Mint8unsigned b(o+104)Writable).
 { eapply byte_cell_access;[exact WRR|lia]. }
 destruct(Mem.valid_access_store mr Mint8unsigned b(o+104)
  (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))BA)as[mi IDX].
 assert(WRI:Mem.range_perm mi b o(o+108)Cur Writable)by(eapply range_store;eauto).
 assert(ARRI:FloatArray mi b o(Int.unsigned size)).
 { eapply index_store_preserves_array;[lia|exact ARR|exact IDX]. }
 destruct(median_copy_exists mi b o(Int.unsigned size)N WRI)as[mf CP].
 assert(ARRF:FloatArray mf b(o+52)(Int.unsigned size)).
 { eapply bytecopy_float_array;[lia|exact AL| |exact ARRI|exact CP].
   destruct AL as[q EQ];exists(q+13);lia. }
 destruct(median_copy_preserves_control mi mf b o(Int.unsigned size)N CP)as[IXF SZF].
 assert(NEXT:0<=(Int.unsigned index+1)mod Int.unsigned size<13).
 { pose proof(Z.mod_pos_bound(Int.unsigned index+1)(Int.unsigned size)ltac:(lia));lia. }
 assert(LI:Mem.load Mint8unsigned mi b(o+104)=
  Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))).
 { pose proof(Mem.load_store_same _ _ _ _ _ _ IDX)as LD.
   cbn[Val.load_result]in LD;rewrite byte_repr_normalized in LD by lia;exact LD. }
 assert(LS:Mem.load Mint8unsigned mi b(o+105)=Some(Vint size)).
 { rewrite(index_store_preserves_size _ _ _ _ _ IDX),SZR;exact SZ. }
 exists mr,mi,mf;repeat split;try assumption.
 - rewrite IXF;exact LI.
 - rewrite SZF;exact LS.
 - eapply bytecopy_range;[exact CP|exact WRI].
Qed.
Print Assumptions median_memory_prefix.
