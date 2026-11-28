From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs.
Import ListNotations.
Local Open Scope Z_scope.
Definition CopyPre(m:mem)(dst:block)(d:Z)(src:block)(s n:Z):Prop:=
 dst<>src/\0<=d/\d+n<=Ptrofs.max_unsigned/\0<=s/\s+n<=Ptrofs.max_unsigned/\
 Mem.range_perm m src s(s+n)Cur Readable/\Mem.range_perm m dst d(d+n)Cur Writable.
Definition Copied(ge:Senv.t)(m:mem)(dst:block)(d:Z)(src:block)(s n:Z)(mf:mem):Prop:=
 exists bytes,Mem.loadbytes m src s n=Some bytes/\Mem.storebytes m dst d bytes=Some mf/\
 extcall_memcpy_sem n 1 ge[Vptr dst(Ptrofs.repr d);Vptr src(Ptrofs.repr s)]m E0 Vundef mf.
Lemma append_cut(A:Type):forall a b c d:list A,length a=length c->a++b=c++d->a=c/\b=d.
Proof. intro a;induction a as[|x a IH];intros b c d L E;destruct c as[|y c];cbn in L,E;try discriminate.
 - split;[reflexivity|exact E].
 - injection E as XY REST;subst y;destruct(IH b c d ltac:(lia)REST)as[AC BD];split;congruence. Qed.
Lemma same_bytes_slice:forall m1 b1 o1 m2 b2 o2 n bytes delta width,
 Mem.loadbytes m1 b1 o1 n=Some bytes->Mem.loadbytes m2 b2 o2 n=Some bytes->
 0<=delta->0<=width->delta+width<=n->
 Mem.loadbytes m1 b1(o1+delta)width=Mem.loadbytes m2 b2(o2+delta)width.
Proof. intros m1 b1 o1 m2 b2 o2 n bytes delta width A B D W LIMIT.
 replace n with(delta+(n-delta))in A,B by lia.
 destruct(Mem.loadbytes_split _ _ _ _ _ _ A ltac:(lia)ltac:(lia))as[a[rest[RA[RR EA]]]].
 destruct(Mem.loadbytes_split _ _ _ _ _ _ B ltac:(lia)ltac:(lia))as[c[tail[RC[RT EC]]]].
 assert(L:length a=length c)by(erewrite(Mem.loadbytes_length _ _ _ _ _ RA),(Mem.loadbytes_length _ _ _ _ _ RC);reflexivity).
 destruct(append_cut _ a rest c tail L ltac:(congruence))as[_ EQ];subst tail.
 replace(n-delta)with(width+(n-delta-width))in RR,RT by lia.
 destruct(Mem.loadbytes_split _ _ _ _ _ _ RR ltac:(lia)ltac:(lia))as[dd[ds[RD[RDS ED]]]].
 destruct(Mem.loadbytes_split _ _ _ _ _ _ RT ltac:(lia)ltac:(lia))as[f[fs[RF[RFS EF]]]].
 assert(L2:length dd=length f)by(erewrite(Mem.loadbytes_length _ _ _ _ _ RD),(Mem.loadbytes_length _ _ _ _ _ RF);reflexivity).
 destruct(append_cut _ dd ds f fs L2 ltac:(congruence))as[EQ _];subst f;congruence. Qed.
Lemma loadbytes_slice:forall m b o n bytes delta width,Mem.loadbytes m b o n=Some bytes->
 0<=delta->0<=width->delta+width<=n->
 Mem.loadbytes m b(o+delta)width=Some(firstn(Z.to_nat width)(skipn(Z.to_nat delta)bytes)).
Proof. intros m b o n bytes delta width ALL D W LIMIT;replace n with(delta+(n-delta))in ALL by lia.
 destruct(Mem.loadbytes_split _ _ _ _ _ _ ALL ltac:(lia)ltac:(lia))as[pre[rest[PRE[REST EQ]]]].
 assert(LPRE:length pre=Z.to_nat delta)by(eapply Mem.loadbytes_length;exact PRE).
 assert(SK:skipn(Z.to_nat delta)bytes=rest).
 { rewrite EQ,skipn_app,<-LPRE,skipn_all,Nat.sub_diag;reflexivity. }
 replace(n-delta)with(width+(n-delta-width))in REST by lia.
 destruct(Mem.loadbytes_split _ _ _ _ _ _ REST ltac:(lia)ltac:(lia))as[part[tail[PART[TAIL REQ]]]].
 assert(LPART:length part=Z.to_nat width)by(eapply Mem.loadbytes_length;exact PART).
 assert(FIRST:firstn(Z.to_nat width)rest=part).
 { rewrite REQ,firstn_app,<-LPART,firstn_all,Nat.sub_diag;cbn;apply app_nil_r. }
 rewrite SK,FIRST;exact PART. Qed.
Theorem copy_exists:forall ge m dst d src s n,0<n->CopyPre m dst d src s n->exists mf,Copied ge m dst d src s n mf.
Proof. intros ge m dst d src s n POS[NE[D[DB[S[SB[RD WR]]]]]].
 destruct(Mem.range_perm_loadbytes m src s n RD)as[bytes READ].
 assert(LEN:Z.of_nat(length bytes)=n)by(rewrite(Mem.loadbytes_length _ _ _ _ _ READ),Z2Nat.id by lia;reflexivity).
 destruct(Mem.range_perm_storebytes m dst d bytes ltac:(rewrite LEN;exact WR))as[mf STORE].
 exists mf,bytes;split;[exact READ|split;[exact STORE|]].
 assert(UD:Ptrofs.unsigned(Ptrofs.repr d)=d)by(apply Ptrofs.unsigned_repr;lia).
 assert(US:Ptrofs.unsigned(Ptrofs.repr s)=s)by(apply Ptrofs.unsigned_repr;lia).
 econstructor;rewrite ?UD,?US;try exact READ;try exact STORE.
 - left;reflexivity.
 - lia.
 - exists n;lia.
 - intros;exists s;lia.
 - intros;exists d;lia.
 - left;congruence.
Qed.
Lemma copied_bytes:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->exists bytes,
 Mem.loadbytes m src s n=Some bytes/\Mem.loadbytes mf dst d n=Some bytes.
Proof. intros ge m dst d src s n mf[bytes[RD[ST SEM]]];exists bytes;split;[exact RD|].
 assert(N:0<=n)by(inversion SEM;lia).
 pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ ST)as B;rewrite(Mem.loadbytes_length _ _ _ _ _ RD),Z2Nat.id in B by lia;exact B. Qed.
Lemma copied_perm:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall b z k perm,Mem.perm m b z k perm->Mem.perm mf b z k perm.
Proof. intros ge m dst d src s n mf[bytes[RD[ST SEM]]]b z k perm P;eapply Mem.perm_storebytes_1;eauto. Qed.
Lemma copied_valid:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall b,Mem.valid_block m b->Mem.valid_block mf b.
Proof. intros ge m dst d src s n mf[bytes[RD[ST SEM]]]b V;eapply Mem.storebytes_valid_block_1;eauto. Qed.
Lemma copied_load_other:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall ch b z,b<>dst->Mem.load ch mf b z=Mem.load ch m b z.
Proof. intros ge m dst d src s n mf[bytes[RD[ST SEM]]]ch b z NE;erewrite Mem.load_storebytes_other;[reflexivity|exact ST|left;exact NE]. Qed.
Lemma copied_bytes_other:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall b z k,b<>dst->Mem.loadbytes mf b z k=Mem.loadbytes m b z k.
Proof. intros ge m dst d src s n mf[bytes[RD[ST SEM]]]b z k NE;destruct(zle k 0);[repeat rewrite Mem.loadbytes_empty by assumption;reflexivity|].
 eapply Mem.loadbytes_storebytes_other;[exact ST|lia|left;exact NE]. Qed.
Lemma decode_float_word:forall bytes f,decode_val Mfloat32 bytes=Vsingle f->decode_val Mint32 bytes=Vint(Float32.to_bits f).
Proof. intros bytes f DE;unfold decode_val in DE|-*;destruct(proj_bytes bytes)as[bl|]eqn:B;[|discriminate];inversion DE;subst f;rewrite Float32.to_of_bits;reflexivity. Qed.
Lemma decode_word_float:forall bytes bits,decode_val Mint32 bytes=Vint bits->decode_val Mfloat32 bytes=Vsingle(Float32.of_bits bits).
Proof. intros bytes bits DE;unfold decode_val in DE|-*;destruct(proj_bytes bytes)as[bl|]eqn:B;[|discriminate];inversion DE;reflexivity. Qed.
Theorem copied_chunk:forall ge m dst d src s n mf ch delta v,Copied ge m dst d src s n mf->
 0<=delta->delta+size_chunk ch<=n->(align_chunk ch|d+delta)->Mem.load ch m src(s+delta)=Some v->Mem.load ch mf dst(d+delta)=Some v.
Proof. intros ge m dst d src s n mf ch delta v CP D BD AL LD;
 destruct(copied_bytes _ _ _ _ _ _ _ _ CP)as[bytes[RD BY]];destruct(Mem.load_loadbytes ch _ _ _ _ LD)as[part[READ DECODE]].
 pose proof(same_bytes_slice _ _ _ _ _ _ _ _ delta(size_chunk ch)RD BY D ltac:(pose proof(size_chunk_pos ch);lia)BD)as EQ.
 assert(OUT:Mem.loadbytes mf dst(d+delta)(size_chunk ch)=Some part)by(rewrite<-EQ;exact READ).
 pose proof(Mem.loadbytes_load ch _ _ _ _ OUT AL)as RES;rewrite<-DECODE in RES;exact RES. Qed.
Theorem copied_float_word:forall ge m dst d src s n mf delta f,Copied ge m dst d src s n mf->
 0<=delta->delta+4<=n->(4|d+delta)->Mem.load Mfloat32 m src(s+delta)=Some(Vsingle f)->
 Mem.load Mint32 mf dst(d+delta)=Some(Vint(Float32.to_bits f)).
Proof. intros ge m dst d src s n mf delta f CP D BD AL LD;
 destruct(copied_bytes _ _ _ _ _ _ _ _ CP)as[bytes[RD BY]];destruct(Mem.load_loadbytes Mfloat32 _ _ _ _ LD)as[part[READ DECODE]].
 pose proof(same_bytes_slice _ _ _ _ _ _ _ _ delta 4 RD BY D ltac:(lia)BD)as EQ.
 assert(OUT:Mem.loadbytes mf dst(d+delta)4=Some part)by(rewrite<-EQ;exact READ).
 pose proof(Mem.loadbytes_load Mint32 _ _ _ _ OUT AL)as RES;rewrite(decode_float_word part f(eq_sym DECODE))in RES;exact RES. Qed.
Theorem copied_word_float:forall ge m dst d src s n mf delta bits,Copied ge m dst d src s n mf->
 0<=delta->delta+4<=n->(4|d+delta)->Mem.load Mint32 m src(s+delta)=Some(Vint bits)->
 Mem.load Mfloat32 mf dst(d+delta)=Some(Vsingle(Float32.of_bits bits)).
Proof. intros ge m dst d src s n mf delta bits CP D BD AL LD;
 destruct(copied_bytes _ _ _ _ _ _ _ _ CP)as[bytes[RD BY]];destruct(Mem.load_loadbytes Mint32 _ _ _ _ LD)as[part[READ DECODE]].
 pose proof(same_bytes_slice _ _ _ _ _ _ _ _ delta 4 RD BY D ltac:(lia)BD)as EQ.
 assert(OUT:Mem.loadbytes mf dst(d+delta)4=Some part)by(rewrite<-EQ;exact READ).
 pose proof(Mem.loadbytes_load Mfloat32 _ _ _ _ OUT AL)as RES;rewrite(decode_word_float part bits(eq_sym DECODE))in RES;exact RES. Qed.
Print Assumptions copy_exists.
Print Assumptions copied_float_word.
Print Assumptions copied_word_float.
