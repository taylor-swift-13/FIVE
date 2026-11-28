From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy Smallstep.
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

Lemma snapshot_at_actual:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,Mem.loadbytes(hd_actual d)(snapshot_block q)0 112=Some bytes.
Proof. intros m q bytes bits H d;destruct(copied_bytes _ _ _ _ _ _ _ _(hd_copy_snapshot d))as[bs[SRC DST]];rewrite(h_packet H)in SRC;injection SRC as<-;
 rewrite(copied_bytes_other(hd_copy_actual d)(snapshot_block q)0 112 ltac:(separated H 1%nat 3%nat));exact DST. Qed.
Lemma final_bits:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,Mem.load Mint32(hd_final d)(bits_block q)0=Some(Vint bits).
Proof. intros m q bytes bits H d;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]].
 rewrite(copied_load_other(hd_copy_changed d)Mint32(bits_block q)0 ltac:(separated H 2%nat 4%nat)).
 rewrite(post_load_frame _ _ _ _ _ _ POST Mint32(bits_block q)0(reset_valid_initial _ _ _ _ H2(bits_block q)4 ltac:(cbn[objects In];auto 10))ltac:(left;separated H 2%nat 0%nat));exact(h_bits H2). Qed.
Lemma final_words:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,forall j,(j<4)%nat->
 Mem.load Mint32(hd_final d)(changed_block q)(4*Z.of_nat j)=Some(Vint(expected_word bits j)).
Proof. intros m q bytes bits H d j J;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]].
 assert(IN:In(S j)[1%nat;2%nat;3%nat;4%nat])by(change(In(S j)(seq 1 4));apply in_seq;lia).
 pose proof(post_fields _ _ _ _ _ _ POST(S j)IN)as LD.
 change(Mem.load Mfloat32(hd_reset d)(packet_block q)(8+4*Z.of_nat(S j))=Some(Vsingle(reset_value(hd_value d)(S j))))in LD.
 replace(8+4*Z.of_nat(S j))with(12+4*Z.of_nat j)in LD by lia.
 pose proof(copied_float_word copy_env(hd_reset d)(changed_block q)0(packet_block q)12 16(hd_final d)(4*Z.of_nat j)(reset_value(hd_value d)(S j))(hd_copy_changed d)ltac:(lia)ltac:(lia)ltac:(exists(Z.of_nat j);lia)LD)as OUT.
 replace(0+4*Z.of_nat j)with(4*Z.of_nat j)in OUT by lia.
 assert(WORD:Float32.to_bits(reset_value(hd_value d)(S j))=expected_word bits j).
 { rewrite ACTUAL;do 4(destruct j as[|j];[cbv[reset_value expected_word Nat.eq_dec nat_rec nat_rect];try rewrite Float32.to_of_bits;reflexivity|]);lia. }
 rewrite WORD in OUT;exact OUT. Qed.
Lemma final_snapshot:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,Mem.loadbytes(hd_final d)(snapshot_block q)0 112=Some bytes.
Proof. intros m q bytes bits H d;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]].
 rewrite(copied_bytes_other(hd_copy_changed d)(snapshot_block q)0 112 ltac:(separated H 1%nat 4%nat)).
 eapply byte_frame_range with(count:=112%nat)(before:=hd_actual d);[exact(snapshot_at_actual m q bytes bits H d)|].
 intros z Z;apply(post_frame _ _ _ _ _ _ POST);[eapply reset_valid_initial;[exact H2|cbn[objects In];auto 10]|left;separated H 1%nat 0%nat]. Qed.
Lemma snapshot_byte:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,forall i c,0<=i<112->
 Mem.load Mint8unsigned(hd_actual d)(packet_block q)i=Some(Vint c)->Mem.load Mint8unsigned(hd_actual d)(snapshot_block q)i=Some(Vint c).
Proof. intros m q bytes bits H d i c I LD;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]].
 pose proof(same_bytes_slice(hd_actual d)(packet_block q)0(hd_actual d)(snapshot_block q)0 112 bytes i 1(h_packet H2)(snapshot_at_actual m q bytes bits H d)ltac:(lia)ltac:(lia)ltac:(lia))as EQ.
 repeat rewrite Z.add_0_l in EQ.
 destruct(Mem.load_loadbytes Mint8unsigned _ _ _ _ LD)as[part[READ DECODE]].
 assert(BY:Mem.loadbytes(hd_actual d)(snapshot_block q)i 1=Some part)by(rewrite<-EQ;exact READ).
 pose proof(Mem.loadbytes_load Mint8unsigned _ _ _ _ BY ltac:(change(1|i);exists i;lia))as OUT;rewrite<-DECODE in OUT;exact OUT. Qed.
Lemma byte_assertion:forall q mf i c,0<=i<112->Mem.load Mint8unsigned mf(packet_block q)i=Some(Vint c)->Mem.load Mint8unsigned mf(snapshot_block q)i=Some(Vint c)->ExprTrue mf(byte_check q i).
Proof. intros q mf i c I A B.
 assert(ST:Steps RE.ge mf(byte_check q i)(Eval(Vint Int.one)tint)).
 { unfold byte_check;eapply steps_compare with(x:=c)(y:=c).
 - intro e;eapply uchar_location;[lia|change Ptrofs.modulus with 18446744073709551616;lia|exact A].
 - intro e;eapply uchar_location;[lia|change Ptrofs.modulus with 18446744073709551616;lia|exact B].
 - rewrite eq_cc,Int.eq_true;reflexivity. }
 intros f k e;exact(ST f k e(fun x=>x)(ctx_top RV)). Qed.
Theorem final_byte_frame:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,forall i,0<=i<112->(i<12\/28<=i)->
 exists c,Mem.load Mint8unsigned(hd_final d)(packet_block q)i=Some(Vint c)/\Mem.load Mint8unsigned(hd_final d)(snapshot_block q)i=Some(Vint c)/\ExprTrue(hd_final d)(byte_check q i).
Proof. intros m q bytes bits H d i I OUT;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]].
 destruct(initialized_byte(hd_actual d)(packet_block q)0 112 bytes(Z.to_nat i)(h_packet H2)(h_bytes H2)ltac:(lia))as[c READ].
 replace(0+Z.of_nat(Z.to_nat i))with i in READ by lia.
 pose proof(snapshot_byte m q bytes bits H d i c I READ)as SNAP.
 assert(PA:Mem.load Mint8unsigned(hd_final d)(packet_block q)i=Some(Vint c)).
 { rewrite(copied_load_other(hd_copy_changed d)Mint8unsigned(packet_block q)i ltac:(separated H 0%nat 4%nat)).
 rewrite(post_load_frame _ _ _ _ _ _ POST Mint8unsigned(packet_block q)i(reset_valid_initial _ _ _ _ H2(packet_block q)112 ltac:(cbn[objects In];auto 10))ltac:(unfold Outside;right;change(i+1<=12\/28<=i);lia));exact READ. }
 assert(SA:Mem.load Mint8unsigned(hd_final d)(snapshot_block q)i=Some(Vint c)).
 { rewrite(copied_load_other(hd_copy_changed d)Mint8unsigned(snapshot_block q)i ltac:(separated H 1%nat 4%nat)).
 rewrite(post_load_frame _ _ _ _ _ _ POST Mint8unsigned(snapshot_block q)i(reset_valid_initial _ _ _ _ H2(snapshot_block q)112 ltac:(cbn[objects In];auto 10))ltac:(left;separated H 1%nat 0%nat));exact SNAP. }
 exists c;split;[exact PA|split;[exact SA|eapply byte_assertion;eauto]]. Qed.
Lemma word_check_true:forall q mf bits,
 (forall j,(j<4)%nat->Mem.load Mint32 mf(changed_block q)(4*Z.of_nat j)=Some(Vint(expected_word bits j)))->Mem.load Mint32 mf(bits_block q)0=Some(Vint bits)->
 forall j,(j<4)%nat->Steps RE.ge mf(word_check q j)(Eval(Vint Int.one)tint).
Proof. intros q mf bits WORDS BITS j J;pose proof(WORDS j J)as LD;unfold expected_word in LD;unfold word_check;destruct(Nat.eq_dec j 1%nat)as[EQ|NE].
 - subst j;eapply steps_compare with(x:=bits)(y:=bits).
 + intro e;unfold word_expr;eapply uint32_location;[lia|change Ptrofs.modulus with 18446744073709551616;lia|exact LD].
 + intro e;change(eval_simple_rvalue RE.ge e mf(Evalof(Eloc(bits_block q)(Ptrofs.repr 0)Full tuint)tuint)(Vint bits));eapply uint32_location;[lia|change Ptrofs.modulus with 18446744073709551616;lia|exact BITS].
 + rewrite eq_uu,Int.eq_true;reflexivity.
 - eapply steps_compare with(x:=Int.zero)(y:=Int.zero).
 + intro e;unfold word_expr;eapply uint32_location;[lia|change Ptrofs.modulus with 18446744073709551616;lia|exact LD].
 + intro e;constructor.
 + rewrite eq_ui,Int.eq_true;reflexivity. Qed.
Lemma all_word_assertion:forall q mf bits,
 (forall j,(j<4)%nat->Mem.load Mint32 mf(changed_block q)(4*Z.of_nat j)=Some(Vint(expected_word bits j)))->Mem.load Mint32 mf(bits_block q)0=Some(Vint bits)->ExprTrue mf(four_words q).
Proof. intros q mf bits WORDS BITS;assert(ST:Steps RE.ge mf(four_words q)(Eval(Vint Int.one)tint)).
 { unfold four_words;repeat first[eapply steps_and_true;[reflexivity|reflexivity| |]|eapply word_check_true;[exact WORDS|exact BITS|lia]]. }
 intros f k e;exact(ST f k e(fun x=>x)(ctx_top RV)). Qed.

Lemma outside_copy_range:forall q b z dst ofs n,OutsideHarness q b z->In(dst,ofs,n)(write_ranges q)->b<>dst\/z+1<=ofs\/ofs+n<=z.
Proof. intros q b z dst ofs n OUT IN;specialize(OUT dst ofs n IN);intuition lia. Qed.
Lemma outside_reset_range:forall q b z,OutsideHarness q b z->b<>packet_block q\/~FivePIDSupport.Contract.footprint FivePIDResetSupport.Contract.dirty(z-8).
Proof. intros q b z OUT;pose proof(OUT(packet_block q)12 16 ltac:(cbn[write_ranges In];auto))as P;destruct P as[NE|[LO|HI]];[left;exact NE|right|right];
 intros[off[IN RG]];cbn[FivePIDResetSupport.Contract.dirty In]in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst off;lia. Qed.
Theorem final_global_frame:forall m q bytes bits,Initial m q bytes bits->forall d:HarnessDriver q m,forall b z,Mem.valid_block m b->OutsideHarness q b z->Mem.loadbytes(hd_final d)b z 1=Mem.loadbytes m b z 1.
Proof. intros m q bytes bits H d b z VB OUT;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]].
 rewrite(copied_byte_frame _ _ _ _ _ _ _ _(hd_copy_changed d)b z(outside_copy_range q b z(changed_block q)0 16 OUT ltac:(cbn[write_ranges In];auto 10))).
 assert(V2:Mem.valid_block(hd_actual d)b)by(eapply copied_valid;[exact(hd_copy_actual d)|eapply copied_valid;[exact(hd_copy_snapshot d)|exact VB]]).
 assert(R: b<>packet_block q\/~footprint FivePIDResetSupport.Contract.dirty(z-base(Ptrofs.repr 8)))by(change(b<>packet_block q\/~footprint FivePIDResetSupport.Contract.dirty(z-8));apply outside_reset_range;exact OUT).
 rewrite(post_frame _ _ _ _ _ _ POST b z V2 R).
 rewrite(copied_byte_frame _ _ _ _ _ _ _ _(hd_copy_actual d)b z(outside_copy_range q b z(actual_block q)0 4 OUT ltac:(cbn[write_ranges In];auto 10))).
 apply(copied_byte_frame _ _ _ _ _ _ _ _(hd_copy_snapshot d)b z(outside_copy_range q b z(snapshot_block q)0 112 OUT ltac:(cbn[write_ranges In];auto 10))). Qed.
Theorem every_result:EveryResult.
Proof. intros m q bytes bits H d;destruct(driver_facts m q bytes bits H d)as[H1[H2[POST[ACTUAL FINAL]]]];constructor.
 - exact ACTUAL.
 - eapply final_words;exact H.
 - eapply final_bits;exact H.
 - eapply final_snapshot;exact H.
 - eapply all_word_assertion;[eapply final_words;exact H|eapply final_bits;exact H].
 - intros i I OUT;eapply final_byte_frame;[exact H|exact I|exact OUT].
 - intros i I;destruct(final_byte_frame m q bytes bits H d i ltac:(lia)ltac:(right;lia))as[c[A[B C]]];exact C.
 - intros b z V O;eapply final_global_frame;eauto.
 - intros b V;eapply copied_valid;[exact(hd_copy_changed d)|];apply(post_valid _ _ _ _ _ _ POST);eapply copied_valid;[exact(hd_copy_actual d)|];eapply copied_valid;[exact(hd_copy_snapshot d)|exact V].
Qed.
Theorem driver_results:DriverResults.
Proof. intros m q bytes bits H.
 assert(P1:CopyPre m(snapshot_block q)0(packet_block q)0 112).
 { unfold CopyPre;repeat split;try(change Ptrofs.max_unsigned with 18446744073709551615;lia).
 - separated H 1%nat 0%nat.
 - intros z Z;eapply Mem.perm_implies;[apply(h_writable H(packet_block q)112 ltac:(cbn[objects In];auto 10));exact Z|constructor].
 - exact(h_writable H(snapshot_block q)112 ltac:(cbn[objects In];auto 10)). }
 destruct(copy_exists copy_env m(snapshot_block q)0(packet_block q)0 112 ltac:(lia)P1)as[m1 C1].
 assert(H1:Initial m1 q bytes bits)by(eapply copied_initial;[exact H|exact C1|separated H 1%nat 0%nat|separated H 1%nat 2%nat]).
 assert(P2:CopyPre m1(actual_block q)0(bits_block q)0 4).
 { unfold CopyPre;repeat split;try(change Ptrofs.max_unsigned with 18446744073709551615;lia).
 - separated H 3%nat 2%nat.
 - intros z Z;eapply Mem.perm_implies;[apply(h_writable H1(bits_block q)4 ltac:(cbn[objects In];auto 10));exact Z|constructor].
 - exact(h_writable H1(actual_block q)4 ltac:(cbn[objects In];auto 10)). }
 destruct(copy_exists copy_env m1(actual_block q)0(bits_block q)0 4 ltac:(lia)P2)as[m2 C2].
 assert(H2:Initial m2 q bytes bits)by(eapply copied_initial;[exact H1|exact C2|separated H 3%nat 0%nat|separated H 3%nat 2%nat]).
 assert(LD:Mem.load Mfloat32 m2(actual_block q)0=Some(Vsingle(Float32.of_bits bits))).
 { pose proof(copied_word_float copy_env m1(actual_block q)0(bits_block q)0 4 m2 0 bits C2 ltac:(lia)ltac:(lia)ltac:(exists 0;lia)(h_bits H1))as R;exact R. }
 destruct(reset_call_summary(packet_block q)(Ptrofs.repr 8)(Float32.of_bits bits)m2(initial_reset_memory m2 q bytes bits H2))as[m3[CALL[POST PREFIX]]].
 assert(P3:CopyPre m3(changed_block q)0(packet_block q)12 16).
 { unfold CopyPre;repeat split;try(change Ptrofs.max_unsigned with 18446744073709551615;lia).
 - separated H 4%nat 0%nat.
 - intros z Z;eapply Mem.perm_implies;[apply(post_range _ _ _ _ _ _ POST(packet_block q)0 112 Writable(h_writable H2(packet_block q)112 ltac:(cbn[objects In];auto 10)));lia|constructor].
 - eapply post_range;[exact POST|exact(h_writable H2(changed_block q)16 ltac:(cbn[objects In];auto 10))]. }
 destruct(copy_exists copy_env m3(changed_block q)0(packet_block q)12 16 ltac:(lia)P3)as[m4 C3].
 set(d:={|hd_snapshot:=m1;hd_actual:=m2;hd_reset:=m3;hd_final:=m4;hd_value:=Float32.of_bits bits;hd_copy_snapshot:=C1;hd_copy_actual:=C2;hd_load_actual:=LD;hd_call:=CALL;hd_copy_changed:=C3|}).
 exists d;apply every_result;exact H.
Qed.
Print Assumptions every_result.
Print Assumptions driver_results.
