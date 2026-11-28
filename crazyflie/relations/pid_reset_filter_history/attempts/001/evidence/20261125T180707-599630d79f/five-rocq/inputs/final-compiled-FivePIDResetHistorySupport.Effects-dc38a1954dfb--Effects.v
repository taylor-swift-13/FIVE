From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Csem Smallstep.
From FivePIDResetSupport Require Import Copy ByteMemory.
Require FivePIDResetSupport.Call FivePIDFilteredAttempt001.Proof.
From FivePIDResetHistorySupport Require Import Contract Memory CallerPermissions Numerics.
Import ListNotations.
Local Open Scope Z_scope.
Local Arguments initial_distinct {m q} _.
Local Arguments initial_writable {m q} _ b n _.
Local Arguments initial_a {m q} _.
Local Arguments initial_b {m q} _.
Definition Zone:=block->Z->Prop.
Definition Region(b:block)(lo n:Z):Zone:=fun bb z=>bb=b /\lo<=z<lo+n.
Definition PidZone(b:block):Zone:=fun bb z=>bb=b /\P.footprint F.dirty(z-8).
Record Effect(m mf:mem)(w:Zone):Prop:={
 effect_valid:forall b,Mem.valid_block m b->Mem.valid_block mf b;
 effect_perm:forall b z perm,Mem.perm m b z Cur perm->Mem.perm mf b z Cur perm;
 effect_frame:forall b z,Mem.valid_block m b->~w b z->Mem.loadbytes mf b z 1=Mem.loadbytes m b z 1
}.
Local Arguments effect_valid {m mf w} _ b _.
Local Arguments effect_perm {m mf w} _ b z perm _.
Local Arguments effect_frame {m mf w} _ b z _ _.
Lemma effect_range:forall m mf w,Effect m mf w->forall b lo hi perm,Mem.range_perm m b lo hi Cur perm->Mem.range_perm mf b lo hi Cur perm.
Proof. intros m mf w E b lo hi perm R z Z;eapply effect_perm;[exact E|apply R;exact Z]. Qed.
Lemma effect_access:forall m mf w,Effect m mf w->forall ch b z perm,Mem.valid_access m ch b z perm->Mem.valid_access mf ch b z perm.
Proof. intros m mf w E ch b z perm [R A];split;[eapply effect_range;eauto|exact A]. Qed.
Lemma effect_bytes:forall m mf w,Effect m mf w->forall b o count bytes,Mem.valid_block m b->
 Mem.loadbytes m b o(Z.of_nat count)=Some bytes->(forall z,o<=z<o+Z.of_nat count->~w b z)->Mem.loadbytes mf b o(Z.of_nat count)=Some bytes.
Proof. intros m mf w E b o count bytes VB RD OUT;eapply byte_frame_range;[exact RD|intros z Z;apply(effect_frame E b z VB);apply OUT;exact Z]. Qed.
Lemma effect_load:forall m mf w,Effect m mf w->forall ch b o v,Mem.valid_block m b->Mem.load ch m b o=Some v->
 (forall z,o<=z<o+size_chunk ch->~w b z)->Mem.load ch mf b o=Some v.
Proof. intros m mf w E ch b o v VB LD OUT;destruct(Mem.load_loadbytes ch _ _ _ _ LD)as[bytes[RD DE]].
 assert(BY:Mem.loadbytes mf b o(size_chunk ch)=Some bytes).
 { replace(size_chunk ch)with(Z.of_nat(Z.to_nat(size_chunk ch)))by(rewrite Z2Nat.id;[reflexivity|pose proof(size_chunk_pos ch);lia]);eapply effect_bytes;[exact E|exact VB|rewrite Z2Nat.id by(pose proof(size_chunk_pos ch);lia);exact RD|rewrite Z2Nat.id by(pose proof(size_chunk_pos ch);lia);exact OUT]. }
 pose proof(Mem.load_valid_access _ _ _ _ _ LD)as ACC;pose proof(Mem.loadbytes_load ch _ _ _ _ BY(proj2 ACC))as RES;rewrite<-DE in RES;exact RES. Qed.
Lemma effect_pid_other:forall m mf w b s,Effect m mf w->F.PidMemory m b p8 s->(forall z,~w b z)->F.PidMemory mf b p8 s.
Proof. intros m mf w b s E M OUT;constructor.
 - exact(F.pid_offset _ _ _ _ M).
 - intros j J;eapply effect_load;[exact E|eapply pid_valid;exact M|exact(F.pid_load _ _ _ _ M j J)|intros;apply OUT].
 - intros j J;eapply effect_access;[exact E|exact(F.pid_write _ _ _ _ M j J)].
 - eapply effect_load;[exact E|eapply pid_valid;exact M|exact(F.pid_enable _ _ _ _ M)|intros;apply OUT].
 - eapply effect_access;[exact E|exact(F.pid_enable_write _ _ _ _ M)]. Qed.
Lemma copy_effect:forall m dst d src s n mf,Copy m dst d src s n mf->Effect m mf(Region dst d n).
Proof. intros m dst d src s n mf CP;constructor.
 - eapply copied_valid;exact CP.
 - intros;eapply copied_perm;eauto.
 - intros b z VB OUT;eapply copied_byte_frame;[exact CP|unfold Region in OUT;destruct(Pos.eq_dec b dst);[subst;right;lia|left;assumption]]. Qed.
Lemma store_effect:forall ch m b o v mf,Mem.store ch m b o v=Some mf->Effect m mf(Region b o(size_chunk ch)).
Proof. intros ch m b o v mf ST;constructor.
 - intros;eapply Mem.store_valid_block_1;eauto.
 - intros;eapply Mem.perm_store_1;eauto.
 - intros bb z VB OUT;eapply Mem.loadbytes_store_other;[exact ST|unfold Region in OUT;destruct(Pos.eq_dec bb b);[subst;right;lia|left;assumption]]. Qed.
Lemma reset_effect:forall m mf b,R.Post m b p8 Float32.zero Vundef mf->Effect m mf(Region b 12 16).
Proof. intros m mf b POST;constructor.
 - exact(R.post_valid _ _ _ _ _ _ POST).
 - intros bb z perm PERM;apply(proj1(R.post_access _ _ _ _ _ _ POST Mint8unsigned bb z perm ltac:(split;[intros t T;cbn[size_chunk]in T;assert(t=z)by lia;subst;exact PERM|change(1|z);exists z;lia])));cbn[size_chunk];lia.
 - intros bb z VB OUT;apply(R.post_frame _ _ _ _ _ _ POST bb z VB);destruct(Pos.eq_dec bb b);[subst;right|left;assumption];unfold Region in OUT;unfold P.footprint,R.dirty;cbn[In];intros[off[[EQ|[EQ|[EQ|[EQ|BAD]]]]RNG]];try contradiction;subst off;unfold P.base in RNG;rewrite p8_unsigned in RNG;lia. Qed.
Lemma update_post:forall history m b v mf,F.PidMemory m b p8(initial history)->P.Returns[Vptr b p8;Vsingle Float32.zero;Vint Int.zero]m v mf->
 v=Vsingle(if history then expected else Float32.zero)/\F.PidMemory mf b p8(after history)/\Effect m mf(PidZone b).
Proof. intros history m b v mf M PATH;pose proof(FivePIDFilteredAttempt001.Proof.all_returns_proved b p8(initial history)Float32.zero m M(initial_fdomain history)v mf PATH)as[V[MEM[FRAME VALID]]].
 rewrite output_exact in V;rewrite updated_snapshot in MEM;split;[exact V|split;[exact MEM|constructor]].
 - exact VALID.
 - destruct PATH as[t PATH];intros;eapply return_permissions;eauto.
 - intros bb z VB OUT;apply(FRAME bb z VB);unfold PidZone in OUT;destruct(Pos.eq_dec bb b);[subst;right;exact(fun C=>OUT(conj eq_refl C))|left;assumption]. Qed.

Lemma effect_trans:forall m ma mf a b,Effect m ma a->Effect ma mf b->Effect m mf(fun bb z=>a bb z\/b bb z).
Proof. intros m ma mf a b A B;constructor.
 - intros bb VB;apply(effect_valid B);apply(effect_valid A);exact VB.
 - intros bb z perm P;apply(effect_perm B);apply(effect_perm A);exact P.
 - intros bb z VB OUT;rewrite(effect_frame B bb z(effect_valid A bb VB)ltac:(tauto));apply(effect_frame A bb z VB);tauto. Qed.
Lemma effect_ranges:forall m mf w q,Effect m mf w->Ranges m q->Ranges mf q.
Proof. intros m mf w q E RS b n IN;eapply effect_range;[exact E|apply RS;exact IN]. Qed.
Lemma copy_admissible:forall m mf q dst d src s n,Admissible m q->Copy m dst d src s n mf->pid_a q<>dst->pid_b q<>dst->Admissible mf q.
Proof. intros m mf q dst d src s n H CP A B;constructor.
 - exact(initial_distinct H).
 - apply(effect_ranges _ _ _ _ (copy_effect _ _ _ _ _ _ _ CP));exact(initial_writable H).
 - rewrite(copied_bytes_other _ _ _ _ _ _ _ _ CP _ _ _ A);exact(initial_a H).
 - rewrite(copied_bytes_other _ _ _ _ _ _ _ _ CP _ _ _ B);exact(initial_b H). Qed.
Lemma reset_same_packet:forall history m mf b,Mem.loadbytes m b 0 112=Some(packet history)->R.Post m b p8 Float32.zero Vundef mf->Mem.loadbytes mf b 0 112=Some(packet history).
Proof. intros history m mf b RD POST.
 assert(VB:Mem.valid_block m b)by(eapply(Mem.perm_valid_block m b 0 Cur Readable);eapply Mem.loadbytes_range_perm;[exact RD|lia]).
 assert(FIELD:forall j,In j[1%nat;2%nat;3%nat;4%nat]->forall z,8+P.float_offset j<=z<8+P.float_offset j+4->Mem.loadbytes mf b z 1=Mem.loadbytes m b z 1).
 { intros j J z Z;pose proof(packet_field_bytes history m b RD j ltac:(cbn[In]in J;intuition lia))as A.
   pose proof(R.post_field_bytes _ _ _ _ _ _ POST j J)as B;rewrite<-(initial_reset_field history j J)in B.
   change(Mem.loadbytes mf b(8+P.float_offset j)4=Some(encode_val Mfloat32(Vsingle(initial history j))))in B.
   pose proof(same_bytes_slice _ _ _ _ _ _ _ _ (z-(8+P.float_offset j))1 A B ltac:(lia)ltac:(lia)ltac:(lia))as EQ.
   replace(8+P.float_offset j+(z-(8+P.float_offset j)))with z in EQ by lia;exact(eq_sym EQ). }
 apply(byte_frame_range 112 m mf b 0(packet history)RD);intros z Z.
 destruct(Z_lt_dec z 12)as[L|L];[apply(effect_frame (reset_effect _ _ _ POST)b z VB);unfold Region;lia|].
 destruct(Z_lt_dec z 16)as[L1|L1];[apply(FIELD 1%nat ltac:(cbn;auto));change(12<=z<16);lia|].
 destruct(Z_lt_dec z 20)as[L2|L2];[apply(FIELD 2%nat ltac:(cbn;auto));change(16<=z<20);lia|].
 destruct(Z_lt_dec z 24)as[L3|L3];[apply(FIELD 3%nat ltac:(cbn;auto));change(20<=z<24);lia|].
 destruct(Z_lt_dec z 28)as[L4|L4];[apply(FIELD 4%nat ltac:(cbn;auto));change(24<=z<28);lia|].
 apply(effect_frame (reset_effect _ _ _ POST)b z VB);unfold Region;lia. Qed.
Lemma reset_admissible:forall m mf q(history:bool),Admissible m q->
 R.Post m(if history then pid_b q else pid_a q)p8 Float32.zero Vundef mf->Admissible mf q.
Proof. intros m mf q history H POST;pose proof(reset_effect _ _ _ POST)as E;constructor.
 - exact(initial_distinct H).
 - eapply effect_ranges;[exact E|exact(initial_writable H)].
 - destruct history.
 + eapply effect_bytes with(count:=112%nat);[exact E|eapply initial_valid;[exact H|cbn[buffers In];auto 20]|exact(initial_a H)|intros z Z;unfold Region;intros[EQ _];assert(NE:pid_a q<>pid_b q)by(separated H 0%nat 1%nat);exact(NE EQ)].
 + eapply reset_same_packet;[exact(initial_a H)|exact POST].
 - destruct history.
 + eapply reset_same_packet;[exact(initial_b H)|exact POST].
 + eapply effect_bytes with(count:=112%nat);[exact E|eapply initial_valid;[exact H|cbn[buffers In];auto 20]|exact(initial_b H)|intros z Z;unfold Region;intros[EQ _];assert(NE:pid_b q<>pid_a q)by(separated H 1%nat 0%nat);exact(NE EQ)]. Qed.
Lemma ranges_copy_pre:forall m q,Ranges m q->forall dst nd src ns d s n,
 In(dst,nd)(buffers q)->In(src,ns)(buffers q)->dst<>src->0<=d->d+n<=nd->0<=s->s+n<=ns->CopyPre m dst d src s n.
Proof. intros m q RS dst nd src ns d s n D S NE D0 DN S0 SN.
 assert(DMAX:nd<=Ptrofs.max_unsigned)by(cbn[buffers In]in D;repeat destruct D as[EQ|D];try contradiction;injection EQ as _ <-;replace Ptrofs.max_unsigned with 18446744073709551615 by reflexivity;lia).
 assert(SMAX:ns<=Ptrofs.max_unsigned)by(cbn[buffers In]in S;repeat destruct S as[EQ|S];try contradiction;injection EQ as _ <-;replace Ptrofs.max_unsigned with 18446744073709551615 by reflexivity;lia).
 repeat split;try assumption;try lia.
 - intros z Z;eapply Mem.perm_implies;[apply(RS src ns S);lia|constructor].
 - intros z Z;apply(RS dst nd D);lia. Qed.

Lemma effect_refl:forall m,Effect m m(fun _ _=>False).
Proof. intro m;constructor;auto. Qed.
Lemma effect_weaken:forall m mf a b,Effect m mf a->(forall bb z,a bb z->b bb z)->Effect m mf b.
Proof. intros m mf a b E SUB;constructor;[exact(effect_valid E)|exact(effect_perm E)|intros bb z VB OUT;apply(effect_frame E bb z VB);intro A;apply OUT;apply SUB;exact A]. Qed.
