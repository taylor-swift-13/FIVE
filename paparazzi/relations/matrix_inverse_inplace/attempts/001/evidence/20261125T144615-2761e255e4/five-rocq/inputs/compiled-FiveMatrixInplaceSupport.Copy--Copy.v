From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs.
From FiveMatInv3Case Require Import MatrixMemory.
From FiveInv2Case Require Import Observer RecheckSupport.
From FiveMatrixInplaceSupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Lemma copied_words:forall m mf src p dst bytes f,Mem.loadbytes m src(Ptrofs.unsigned p)16=Some bytes->Mem.storebytes m dst 0 bytes=Some mf->
 (forall i,0<=i<4->Mem.loadbytes m src(Ptrofs.unsigned p+4*i)4=Some(encode_val Mfloat32(Vsingle(f i))))->forall i,0<=i<4->Mem.load Mint32 mf dst(4*i)=Some(Vint(Float32.to_bits(f i))).
Proof. intros m mf src p dst bytes f RD ST CELLS i I;pose proof(Mem.loadbytes_length _ _ _ _ _ RD)as LEN;change(length bytes=16%nat)in LEN.
 pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ ST)as BY;rewrite LEN in BY;change(Mem.loadbytes mf dst 0 16=Some bytes)in BY.
 pose proof(same_bytes_cell_at m src(Ptrofs.unsigned p)mf dst 0 bytes(4*i)RD BY ltac:(lia)ltac:(lia))as EQ.
 replace(0+4*i)with(4*i)in EQ by lia.
 assert(C:Mem.loadbytes mf dst(4*i)4=Some(encode_val Mfloat32(Vsingle(f i))))by(rewrite<-EQ;apply CELLS;exact I).
 pose proof(Mem.loadbytes_load Mint32 mf dst(4*i)_ C ltac:(change(4|4*i);exists i;lia))as LD.
 pose proof(decode_encode_val_general(Vsingle(f i))Mfloat32 Mint32)as DE;change(decode_val Mint32(encode_val Mfloat32(Vsingle(f i)))=Vint(Float32.to_bits(f i)))in DE;rewrite DE in LD;exact LD. Qed.
Theorem copy_checks:CopyChecks.
Proof. intros m src p dst[NE[NW[RD WR]]].
 destruct(Mem.range_perm_loadbytes m src(Ptrofs.unsigned p)16 RD)as[bytes READ].
 pose proof(Mem.loadbytes_length _ _ _ _ _ READ)as LEN;change(length bytes=16%nat)in LEN.
 assert(W:Mem.range_perm m dst 0(0+Z.of_nat(length bytes))Cur Writable)by(rewrite LEN;exact WR).
 destruct(Mem.range_perm_storebytes _ _ _ _ W)as[mf STORE].
 exists mf;split.
 - exists bytes;split;[exact READ|];split;[exact STORE|];split.
 + econstructor;try rewrite Ptrofs.unsigned_zero;try exact READ;try exact STORE.
   * left;reflexivity.
   * lia.
   * exists 16;reflexivity.
   * intros;exists(Ptrofs.unsigned p);lia.
   * intros;exists 0;lia.
   * left;exact NE.
 + split.
   * pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ STORE)as H;rewrite LEN in H;exact H.
   * intros b z n OUT;destruct(zle n 0);[repeat rewrite Mem.loadbytes_empty by assumption;reflexivity|].
     eapply Mem.loadbytes_storebytes_other;[exact STORE|lia|];rewrite LEN;exact OUT.
 - split.
 + intros i I;split;apply Mem.weak_valid_pointer_spec;destruct(Z_lt_ge_dec i 16).
   * left;apply Mem.valid_pointer_nonempty_perm;eapply Mem.perm_implies;[apply RD;lia|constructor].
   * right;apply Mem.valid_pointer_nonempty_perm;eapply Mem.perm_implies;[apply RD;lia|constructor].
   * left;apply Mem.valid_pointer_nonempty_perm;eapply Mem.perm_implies;[apply WR;lia|constructor].
   * right;apply Mem.valid_pointer_nonempty_perm;eapply Mem.perm_implies;[apply WR;lia|constructor].
 + intros f CELLS i I;eapply copied_words;eauto. Qed.
Lemma copied_valid:forall m mf src p dst,Copied m mf src p dst->forall b,Mem.valid_block m b->Mem.valid_block mf b.
Proof. intros m mf src p dst[bytes[_[ST _]]]b V;eapply Mem.storebytes_valid_block_1;eauto. Qed.
Lemma copied_perm:forall m mf src p dst,Copied m mf src p dst->forall b z k perm,Mem.perm m b z k perm->Mem.perm mf b z k perm.
Proof. intros m mf src p dst[bytes[_[ST _]]]b z k perm V;eapply Mem.perm_storebytes_1;eauto. Qed.
Lemma copied_pre:forall m mf src p dst,Copied m mf src p dst->forall s ps d,CopyPre m s ps d->CopyPre mf s ps d.
Proof. intros m mf src p dst CP s ps d[NE[NW[RD WR]]];split;[exact NE|];split;[exact NW|];split;intros z Z;eapply copied_perm;eauto. Qed.
Lemma copied_load:forall m mf src p dst,Copied m mf src p dst->forall ch b z v,b<>dst->Mem.load ch m b z=Some v->Mem.load ch mf b z=Some v.
Proof. intros m mf src p dst[bytes[_[ST _]]]ch b z v NE LD;erewrite Mem.load_storebytes_other;[exact LD|exact ST|left;exact NE]. Qed.
Lemma copied_reads:forall m mf src p dst,Copied m mf src p dst->forall b pb f,b<>dst->Reads m b pb 4 f->Reads mf b pb 4 f.
Proof. intros m mf src p dst CP b pb f NE[AL[NW RD]];repeat split;auto;intros i I;eapply copied_load;eauto. Qed.
Lemma copied_bytes:forall m mf src p dst,Copied m mf src p dst->forall b z n,b<>dst->Mem.loadbytes mf b z n=Mem.loadbytes m b z n.
Proof. intros m mf src p dst[bytes[_[_[_[_ FR]]]]]b z n NE;apply FR;left;exact NE. Qed.

Lemma decode_float_as_word:forall bytes f,decode_val Mfloat32 bytes=Vsingle f->decode_val Mint32 bytes=Vint(Float32.to_bits f).
Proof. intros bytes f D;unfold decode_val in D|-*;destruct(proj_bytes bytes)as[bl|]eqn:B;[|discriminate].
 inversion D;subst f;rewrite Float32.to_of_bits;reflexivity. Qed.
Lemma copied_float_words:forall m mf src p dst f,Copied m mf src p dst->Reads m src p 4 f->forall i,0<=i<4->Mem.load Mint32 mf dst(4*i)=Some(Vint(Float32.to_bits(f i))).
Proof. intros m mf src p dst f[bytes[RD[ST[_[BY _]]]]][_[_ LOAD]]i I.
 destruct(Mem.load_loadbytes Mfloat32 m src(Ptrofs.unsigned p+4*i)(Vsingle(f i))(LOAD i I))as[part[PART DECODE]].
 pose proof(same_bytes_cell_at m src(Ptrofs.unsigned p)mf dst 0 bytes(4*i)RD BY ltac:(lia)ltac:(lia))as EQ.
 assert(DST:Mem.loadbytes mf dst(4*i)4=Some part)by(replace(4*i)with(0+4*i)by lia;rewrite<-EQ;exact PART).
 pose proof(Mem.loadbytes_load Mint32 mf dst(4*i)part DST ltac:(change(4|4*i);exists i;lia))as L;rewrite(decode_float_as_word part(f i)(eq_sym DECODE))in L;exact L. Qed.
