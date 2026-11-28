From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FiveMatInv3Case Require Import MatrixMemory.
From FiveMatrixInplaceSupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Record Keep(m mf:mem):Prop:={
 keep_valid:forall b,Mem.valid_block m b->Mem.valid_block mf b;
 keep_perm:forall b z k p,Mem.perm m b z k p->Mem.perm mf b z k p;
 keep_load:forall ch b z v,Mem.load ch m b z=Some v->Mem.load ch mf b z=Some v
}.
Lemma keep_refl:forall m,Keep m m.
Proof. intros;constructor;auto. Qed.
Lemma keep_trans:forall m ma mf,Keep m ma->Keep ma mf->Keep m mf.
Proof. intros m ma mf A B;constructor;intros;eapply B;eapply A;eauto. Qed.
Lemma keep_alloc:forall m ma b n,Mem.alloc m 0 n=(ma,b)->Keep m ma.
Proof. intros m ma b n AL;constructor;intros;eauto using Mem.valid_block_alloc,Mem.perm_alloc_1,Mem.load_alloc_other. Qed.
Lemma keep_store_fresh:forall start m mf b ch z v,Keep start m->~Mem.valid_block start b->Mem.store ch m b z v=Some mf->Keep start mf.
Proof. intros start m mf b ch z v K F ST;constructor.
 - intros q V;eapply Mem.store_valid_block_1;[exact ST|eapply keep_valid;eauto].
 - intros q o k p V;eapply Mem.perm_store_1;[exact ST|eapply keep_perm;eauto].
 - intros c q o w LD;assert(V:Mem.valid_block start q)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LD|constructor]).
   erewrite Mem.load_store_other;[eapply keep_load;eauto|exact ST|left;intro EQ;subst q;exact(F V)]. Qed.
Lemma keep_packet:forall m mf b f lo hi,Keep m mf->Packet m b f lo hi->Packet mf b f lo hi.
Proof. intros m mf b f lo hi K[RP[RD[L H]]];split.
 - intros z Z;eapply keep_perm;eauto.
 - split;[destruct RD as[AL[NW R]];repeat split;auto;intros i I;eapply keep_load;eauto|split;eapply keep_load;eauto]. Qed.
Lemma packet_valid:forall m b f lo hi,Packet m b f lo hi->Mem.valid_block m b.
Proof. intros m b f lo hi[_[_[L _]]];eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact L|constructor]. Qed.
Ltac load_stores:=repeat match goal with
 |ST:Mem.store _ ?before ?b ?o ?v=Some ?after|-context[Mem.load ?ch ?after ?q ?z]=>
 first[erewrite Mem.load_store_same by exact ST|erewrite Mem.load_store_other by(exact ST||(right;cbn[size_chunk];lia))]
 end;reflexivity.
Lemma initialize_packet:forall start f lo hi,exists initialized b,InitPacket start f lo hi initialized b/\Packet initialized b f lo hi/\Keep start initialized/\~Mem.valid_block start b.
Proof. intros start f lo hi;destruct(Mem.alloc start 0 24)as[allocated b]eqn:AL.
 assert(F:~Mem.valid_block start b)by(eapply Mem.fresh_block_alloc;exact AL).
 assert(W:WriteRegion allocated b Ptrofs.zero 6).
 { unfold WriteRegion;rewrite Ptrofs.unsigned_zero;split;[exists 0;lia|];split;[change(24<=18446744073709551616);lia|].
   intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor]. }
 assert(A0:Mem.valid_access allocated Mint32 b 0 Writable).
 { change(Mem.valid_access allocated Mfloat32 b(Ptrofs.unsigned Ptrofs.zero+4*0)Writable);apply writable_access with(n:=6);[exact W|lia]. }
 destruct(Mem.valid_access_store allocated Mint32 b 0(Vint(Int.repr lo))A0)as[m1 S0].
 assert(W1:WriteRegion m1 b Ptrofs.zero 6)by(eapply writable_store_preserved;eauto).
 destruct(writable_store m1 b Ptrofs.zero 6 1(f 0)W1 ltac:(lia))as[m2 S1];rewrite Ptrofs.unsigned_zero in S1;change(Mem.store Mfloat32 m1 b 4(Vsingle(f 0))=Some m2)in S1.
 assert(W2:WriteRegion m2 b Ptrofs.zero 6)by(eapply writable_store_preserved;eauto).
 destruct(writable_store m2 b Ptrofs.zero 6 2(f 1)W2 ltac:(lia))as[m3 S2];rewrite Ptrofs.unsigned_zero in S2;change(Mem.store Mfloat32 m2 b 8(Vsingle(f 1))=Some m3)in S2.
 assert(W3:WriteRegion m3 b Ptrofs.zero 6)by(eapply writable_store_preserved;eauto).
 destruct(writable_store m3 b Ptrofs.zero 6 3(f 2)W3 ltac:(lia))as[m4 S3];rewrite Ptrofs.unsigned_zero in S3;change(Mem.store Mfloat32 m3 b 12(Vsingle(f 2))=Some m4)in S3.
 assert(W4:WriteRegion m4 b Ptrofs.zero 6)by(eapply writable_store_preserved;eauto).
 destruct(writable_store m4 b Ptrofs.zero 6 4(f 3)W4 ltac:(lia))as[m5 S4];rewrite Ptrofs.unsigned_zero in S4;change(Mem.store Mfloat32 m4 b 16(Vsingle(f 3))=Some m5)in S4.
 assert(W5:WriteRegion m5 b Ptrofs.zero 6)by(eapply writable_store_preserved;eauto).
 assert(A5:Mem.valid_access m5 Mint32 b 20 Writable).
 { change(Mem.valid_access m5 Mfloat32 b(Ptrofs.unsigned Ptrofs.zero+4*5)Writable);apply writable_access with(n:=6);[exact W5|lia]. }
 destruct(Mem.valid_access_store m5 Mint32 b 20(Vint(Int.repr hi))A5)as[initialized S5].
 assert(W6:WriteRegion initialized b Ptrofs.zero 6)by(eapply writable_store_preserved;eauto).
 assert(K0:Keep start allocated)by(eapply keep_alloc;eauto).
 assert(K1:Keep start m1)by(eapply keep_store_fresh;eauto).
 assert(K2:Keep start m2)by(eapply keep_store_fresh;eauto).
 assert(K3:Keep start m3)by(eapply keep_store_fresh;eauto).
 assert(K4:Keep start m4)by(eapply keep_store_fresh;eauto).
 assert(K5:Keep start m5)by(eapply keep_store_fresh;eauto).
 assert(K6:Keep start initialized)by(eapply keep_store_fresh;eauto).
 exists initialized,b;split;[econstructor;eauto|];split;[|split;assumption].
 split;[destruct W6 as[_[_ RP]];rewrite Ptrofs.unsigned_zero in RP;exact RP|];split.
 - unfold Reads;unfold p4;rewrite Ptrofs.unsigned_repr by(change Ptrofs.max_unsigned with 18446744073709551615;lia);split;[exists 1;lia|];split;[change(20<=18446744073709551616);lia|].
   intros i I;assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];load_stores.
 - split;load_stores. Qed.
Definition ValidList(m:mem)(bs:list block):Prop:=forall b,In b bs->Mem.valid_block m b.
Lemma add_packet:forall m bs f lo hi,NoDup bs->ValidList m bs->exists mf b,InitPacket m f lo hi mf b/\Packet mf b f lo hi/\Keep m mf/\NoDup(b::bs)/\ValidList mf(b::bs).
Proof. intros m bs f lo hi ND VL;destruct(initialize_packet m f lo hi)as[mf[b[INIT[PACK[K F]]]]];exists mf,b;split;[exact INIT|];split;[exact PACK|];split;[exact K|];split.
 - constructor;[intro IN;apply F;apply VL;exact IN|exact ND].
 - intros q[->|IN];[eapply packet_valid;exact PACK|eapply keep_valid;[exact K|apply VL;exact IN]]. Qed.
Lemma add_copy:forall m bs,NoDup bs->ValidList m bs->exists mf b,Mem.alloc m 0 16=(mf,b)/\Mem.range_perm mf b 0 16 Cur Writable/\Keep m mf/\NoDup(b::bs)/\ValidList mf(b::bs).
Proof. intros m bs ND VL;destruct(Mem.alloc m 0 16)as[mf b]eqn:AL;assert(K:Keep m mf)by(eapply keep_alloc;exact AL).
 exists mf,b;split;[reflexivity|];split.
 - intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact AL|exact Z]|constructor].
 - split;[exact K|];split.
 + constructor;[intro IN;apply(Mem.fresh_block_alloc _ _ _ _ _ AL);apply VL;exact IN|exact ND].
 + intros q[->|IN];[eapply Mem.valid_new_block;exact AL|eapply keep_valid;[exact K|apply VL;exact IN]]. Qed.
Theorem nonvacuity:forall starting:mem,exists initialized src out ali wd wa ws,AllocatedHarness starting initialized src out ali wd wa ws/\HarnessCase initialized src out ali wd wa ws.
Proof. intros start.
 destruct(add_packet start [] input 287454020 1432778632 ltac:(constructor)ltac:(intros b H;contradiction))as[m1[src[I1[P1[K1[N1 V1]]]]]].
 destruct(add_packet m1[src]zeros 2443359172 3588683528 N1 V1)as[m2[out[I2[P2[K2[N2 V2]]]]]].
 destruct(add_packet m2[out;src]input 422198092 1567522688 N2 V2)as[m3[ali[I3[P3[K3[N3 V3]]]]]].
 destruct(add_copy m3[ali;out;src]N3 V3)as[m4[wd[A4[W4[K4[N4 V4]]]]]].
 destruct(add_copy m4[wd;ali;out;src]N4 V4)as[m5[wa[A5[W5[K5[N5 V5]]]]]].
 destruct(add_copy m5[wa;wd;ali;out;src]N5 V5)as[mf[ws[A6[W6[K6[N6 V6]]]]]].
 exists mf,src,out,ali,wd,wa,ws;split.
 - exists m1,m2,m3,m4,m5;repeat split;assumption.
 - unfold HarnessCase;split.
 + apply NoDup_rev in N6;cbn[rev]in N6;exact N6.
 + split;[eapply keep_packet;[eapply keep_trans;[exact K2|eapply keep_trans;[exact K3|eapply keep_trans;[exact K4|eapply keep_trans;[exact K5|exact K6]]]]|exact P1]|].
   split;[eapply keep_packet;[eapply keep_trans;[exact K3|eapply keep_trans;[exact K4|eapply keep_trans;[exact K5|exact K6]]]|exact P2]|].
   split;[eapply keep_packet;[eapply keep_trans;[exact K4|eapply keep_trans;[exact K5|exact K6]]|exact P3]|].
   split;[intros z Z;eapply keep_perm;[eapply keep_trans;[exact K5|exact K6]|apply W4;exact Z]|].
   split;[intros z Z;eapply keep_perm;[exact K6|apply W5;exact Z]|exact W6]. Qed.
