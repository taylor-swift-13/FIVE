From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDResetSupport Require Import Contract Copy.
Import ListNotations.
Local Open Scope Z_scope.
Lemma byte_access:forall m b lo hi z perm,Mem.range_perm m b lo hi Cur perm->lo<=z<hi->Mem.valid_access m Mint8unsigned b z perm.
Proof. intros m b lo hi z perm RANGE Z;split;[intros q Q;apply RANGE;cbn[size_chunk]in Q;lia|change(1|z);exists z;lia]. Qed.
Lemma range_valid:forall m b lo hi perm,Mem.range_perm m b lo hi Cur perm->lo<hi->Mem.valid_block m b.
Proof. intros m b lo hi perm RANGE LT;eapply Mem.perm_valid_block;apply RANGE;exact(conj(Z.le_refl lo)LT). Qed.
Lemma post_range:forall m b p x v mf,Post m b p x v mf->forall bb lo hi perm,Mem.range_perm m bb lo hi Cur perm->Mem.range_perm mf bb lo hi Cur perm.
Proof. intros m b p x v mf POST bb lo hi perm RANGE z Z;pose proof(post_access _ _ _ _ _ _ POST Mint8unsigned bb z perm(byte_access m bb lo hi z perm RANGE Z))as VA;apply(proj1 VA);cbn[size_chunk];lia. Qed.
Lemma copied_range:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall b lo hi perm,Mem.range_perm m b lo hi Cur perm->Mem.range_perm mf b lo hi Cur perm.
Proof. intros ge m dst d src s n mf COPY b lo hi perm RANGE z Z;eapply copied_perm;[exact COPY|apply RANGE;exact Z]. Qed.
Lemma byte_frame_range:forall count before after b ofs bytes,Mem.loadbytes before b ofs(Z.of_nat count)=Some bytes->
 (forall z,ofs<=z<ofs+Z.of_nat count->Mem.loadbytes after b z 1=Mem.loadbytes before b z 1)->Mem.loadbytes after b ofs(Z.of_nat count)=Some bytes.
Proof. induction count as[|count IH];intros before after b ofs bytes READ KEEP.
 - change(Mem.loadbytes before b ofs 0=Some bytes)in READ;rewrite Mem.loadbytes_empty in READ by lia;inversion READ;subst bytes;apply Mem.loadbytes_empty;lia.
 - replace(Z.of_nat(S count))with(1+Z.of_nat count)in READ by lia.
   destruct(Mem.loadbytes_split _ _ _ _ _ _ READ ltac:(lia)ltac:(lia))as[head[tail[HEAD[TAIL EQ]]]].
   assert(H2:Mem.loadbytes after b ofs 1=Some head)by(rewrite(KEEP ofs ltac:(lia));exact HEAD).
   assert(T2:Mem.loadbytes after b(ofs+1)(Z.of_nat count)=Some tail).
   { eapply IH;[exact TAIL|intros z Z;apply KEEP;lia]. }
   replace(Z.of_nat(S count))with(1+Z.of_nat count)by lia;rewrite EQ;eapply Mem.loadbytes_concat;[exact H2|exact T2|lia|lia].
Qed.
Lemma firstn_skipn_cell(A:Type):forall(xs:list A)i v,nth_error xs i=Some v->firstn 1(skipn i xs)=[v].
Proof. intros xs i;revert xs;induction i;intros xs v E;destruct xs;cbn in E|-*;try discriminate;[injection E as<-;reflexivity|apply IHi;exact E]. Qed.
Lemma initialized_byte:forall m b ofs count bytes i,Mem.loadbytes m b ofs(Z.of_nat count)=Some bytes->
 Forall(fun mv=>exists c,mv=Byte c)bytes->(i<count)%nat->exists c,Mem.load Mint8unsigned m b(ofs+Z.of_nat i)=Some(Vint c).
Proof. intros m b ofs count bytes i READ INIT I.
 assert(L:length bytes=count)by(rewrite(Mem.loadbytes_length _ _ _ _ _ READ),Nat2Z.id;reflexivity).
 destruct(nth_error bytes i)as[mv|]eqn:AT.
 - assert(IN:In mv bytes)by(eapply nth_error_In;exact AT).
   apply Forall_forall with(x:=mv)in INIT;[|exact IN];destruct INIT as[c EQ];subst mv.
   pose proof(loadbytes_slice m b ofs(Z.of_nat count)bytes(Z.of_nat i)1 READ ltac:(lia)ltac:(lia)ltac:(lia))as SL;rewrite Nat2Z.id in SL;change(Mem.loadbytes m b(ofs+Z.of_nat i)1=Some(firstn 1(skipn i bytes)))in SL;rewrite(firstn_skipn_cell _ bytes i(Byte c)AT)in SL.
   pose proof(Mem.loadbytes_load Mint8unsigned m b(ofs+Z.of_nat i)[Byte c]SL ltac:(change(1|ofs+Z.of_nat i);exists(ofs+Z.of_nat i);lia))as LD.
   cbn[decode_val proj_bytes]in LD;eexists;exact LD.
 - apply nth_error_None in AT;lia.
Qed.
Print Assumptions byte_frame_range.
Print Assumptions initialized_byte.

Lemma copied_byte_frame:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall b z,
 (b<>dst \/z+1<=d \/d+n<=z)->Mem.loadbytes mf b z 1=Mem.loadbytes m b z 1.
Proof. intros ge m dst d src s n mf[bytes[READ[ST SEM]]]b z OUT;assert(N:0<=n)by(inversion SEM;lia).
 assert(LEN:Z.of_nat(length bytes)=n)by(rewrite(Mem.loadbytes_length _ _ _ _ _ READ),Z2Nat.id by lia;reflexivity).
 eapply Mem.loadbytes_storebytes_other;[exact ST|lia|rewrite LEN;exact OUT]. Qed.
Lemma copied_pre:forall ge m dst d src s n mf,Copied ge m dst d src s n mf->forall bb dd cc ss nn,
 CopyPre m bb dd cc ss nn->CopyPre mf bb dd cc ss nn.
Proof. intros ge m dst d src s n mf CP bb dd cc ss nn[NE[D[DB[S[SB[RD WR]]]]]];repeat split;try assumption;
 eapply copied_range;eauto. Qed.
Lemma post_copy_pre:forall m b p x v mf,Post m b p x v mf->forall bb dd cc ss nn,
 CopyPre m bb dd cc ss nn->CopyPre mf bb dd cc ss nn.
Proof. intros m b p x v mf POST bb dd cc ss nn[NE[D[DB[S[SB[RD WR]]]]]];repeat split;try assumption;
 eapply post_range;eauto. Qed.
