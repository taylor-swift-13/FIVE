From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Smallstep.
From FivePIDSupport Require Import Contract.
From FivePIDResetSupport Require Import Contract Call Copy ByteMemory Allocation IntegerObserver RecheckContract RecheckWitness.
Import ListNotations.
Local Open Scope Z_scope.
Local Arguments h_distinct {m q bytes bits} _.
Local Arguments h_writable {m q bytes bits} _ b n _.
Local Arguments h_length {m q bytes bits} _.
Local Arguments h_bytes {m q bytes bits} _.
Local Arguments h_packet {m q bytes bits} _.
Local Arguments h_bits {m q bytes bits} _.
Local Arguments hd_snapshot {q m} _.
Local Arguments hd_actual {q m} _.
Local Arguments hd_reset {q m} _.
Local Arguments hd_final {q m} _.
Local Arguments hd_value {q m} _.
Local Arguments hd_copy_snapshot {q m} _.
Local Arguments hd_copy_actual {q m} _.
Local Arguments hd_load_actual {q m} _.
Local Arguments hd_call {q m} _.
Local Arguments hd_copy_changed {q m} _.
Local Arguments copied_load_other {ge m dst d src s n mf} _ ch b z _.
Local Arguments copied_bytes_other {ge m dst d src s n mf} _ b z k _.
Local Arguments copied_range {ge m dst d src s n mf} _ b lo hi perm _.
Local Arguments copied_valid {ge m dst d src s n mf} _ b _.
Definition Ranges(m:mem)(q:HarnessLayout):Prop:=forall b n,In(b,n)(objects q)->Mem.range_perm m b 0 n Cur Writable.
Ltac separated H ix jx:=lazymatch type of H with Initial _ ?q _ _=>
 eapply different_nth with(xs:=map fst(objects q))(i:=ix)(j:=jx);[exact(h_distinct H)|reflexivity|reflexivity|lia]end.
Lemma copied_initial:forall m q bytes bits,Initial m q bytes bits->forall dst d src s n mf,
 Copied copy_env m dst d src s n mf->dst<>packet_block q->dst<>bits_block q->Initial mf q bytes bits.
Proof. intros m q bytes bits H dst d src s n mf CP NP NB;constructor.
 - exact(h_distinct H).
 - intros b nn IN;eapply copied_range;[exact CP|exact(h_writable H b nn IN)].
 - exact(h_length H).
 - exact(h_bytes H).
 - rewrite(copied_bytes_other CP(packet_block q)0 112 ltac:(congruence));exact(h_packet H).
 - rewrite(copied_load_other CP Mint32(bits_block q)0 ltac:(congruence));exact(h_bits H).
Qed.
Lemma initial_reset_memory:forall m q bytes bits,Initial m q bytes bits->ResetMemory m(packet_block q)(Ptrofs.repr 8).
Proof. intros m q bytes bits H;constructor.
 - change(0<=8/\8+96<=18446744073709551615);lia.
 - change(Mem.range_perm m(packet_block q)8 104 Cur Writable);intros z Z;apply(h_writable H(packet_block q)112 ltac:(cbn[objects In];auto 10));lia.
 - change(4|8);exists 2;lia. Qed.
Lemma reset_valid_initial:forall m q bytes bits,Initial m q bytes bits->forall b n,In(b,n)(objects q)->Mem.valid_block m b.
Proof. intros m q bytes bits H b n IN;eapply range_valid;[apply(h_writable H b n IN)|].
 cbn[objects In]in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]];try contradiction;injection EQ as<- <-;lia. Qed.
Theorem driver_facts:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,
 Initial(hd_snapshot d)q bytes bits/\Initial(hd_actual d)q bytes bits/\
 Post(hd_actual d)(packet_block q)(Ptrofs.repr 8)(hd_value d)Vundef(hd_reset d)/\
 hd_value d=Float32.of_bits bits/\Ranges(hd_final d)q.
Proof. intros m q bytes bits H d.
 assert(H1:Initial(hd_snapshot d)q bytes bits).
 { eapply copied_initial;[exact H|exact(hd_copy_snapshot d)|separated H 1%nat 0%nat|separated H 1%nat 2%nat]. }
 assert(H2:Initial(hd_actual d)q bytes bits).
 { eapply copied_initial;[exact H1|exact(hd_copy_actual d)|separated H 3%nat 0%nat|separated H 3%nat 2%nat]. }
 assert(POST:Post(hd_actual d)(packet_block q)(Ptrofs.repr 8)(hd_value d)Vundef(hd_reset d)).
 { eapply reset_all_returns;[eapply initial_reset_memory;exact H2|exact(hd_call d)]. }
 assert(ACTUAL:hd_value d=Float32.of_bits bits).
 { pose proof(copied_word_float copy_env(hd_snapshot d)(actual_block q)0(bits_block q)0 4(hd_actual d)0 bits(hd_copy_actual d)ltac:(lia)ltac:(lia)ltac:(exists 0;lia)(h_bits H1))as LD.
 change(Mem.load Mfloat32(hd_actual d)(actual_block q)0=Some(Vsingle(Float32.of_bits bits)))in LD.
 rewrite(hd_load_actual d)in LD;injection LD;auto. }
 split;[exact H1|split;[exact H2|split;[exact POST|split;[exact ACTUAL|]]]].
 intros b n IN;eapply copied_range;[exact(hd_copy_changed d)|];eapply post_range;[exact POST|exact(h_writable H2 b n IN)].
Qed.
Theorem copy_checks:CopyChecks.
Proof. intros m q bytes bits H d;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]];split.
 - unfold CopyPre;repeat split;try(change Ptrofs.max_unsigned with 18446744073709551615;lia).
 + separated H 1%nat 0%nat.
 + intros z Z;eapply Mem.perm_implies;[apply(h_writable H(packet_block q)112 ltac:(cbn[objects In];auto 10));exact Z|constructor].
 + exact(h_writable H(snapshot_block q)112 ltac:(cbn[objects In];auto 10)).
 - split.
 + unfold CopyPre;repeat split;try(change Ptrofs.max_unsigned with 18446744073709551615;lia).
   * separated H 3%nat 2%nat.
   * intros z Z;eapply Mem.perm_implies;[apply(h_writable H1(bits_block q)4 ltac:(cbn[objects In];auto 10));exact Z|constructor].
   * exact(h_writable H1(actual_block q)4 ltac:(cbn[objects In];auto 10)).
 + unfold CopyPre;repeat split;try(change Ptrofs.max_unsigned with 18446744073709551615;lia).
   * separated H 4%nat 0%nat.
   * intros z Z;eapply Mem.perm_implies;[apply(post_range _ _ _ _ _ _ POST(packet_block q)0 112 Writable(h_writable H2(packet_block q)112 ltac:(cbn[objects In];auto 10)));lia|constructor].
   * eapply post_range;[exact POST|exact(h_writable H2(changed_block q)16 ltac:(cbn[objects In];auto 10))].
Qed.
Theorem harness_bounds:HarnessBounds.
Proof. intros m q bytes bits H d;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]];split.
 - intros mm IN b n B;destruct IN as[<-|[<-|[<-|[<-|[<-|BAD]]]]];try contradiction.
 + exact(h_writable H b n B).
 + exact(h_writable H1 b n B).
 + exact(h_writable H2 b n B).
 + eapply post_range;[exact POST|exact(h_writable H2 b n B)].
 + exact(FINAL b n B).
 - split.
 + intros i I;split;[apply Ptrofs.unsigned_repr;change Ptrofs.max_unsigned with 18446744073709551615;lia|apply Int.unsigned_repr;change Int.max_unsigned with 4294967295;lia].
 + intros;lia.
Qed.
Print Assumptions driver_facts.
Print Assumptions copy_checks.
Print Assumptions harness_bounds.
