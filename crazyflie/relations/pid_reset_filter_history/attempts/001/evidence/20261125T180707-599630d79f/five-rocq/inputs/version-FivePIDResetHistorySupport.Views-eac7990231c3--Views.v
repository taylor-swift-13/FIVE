From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Smallstep.
From FivePIDResetSupport Require Import Copy ByteMemory IntegerObserver.
From FivePIDResetHistorySupport Require Import Contract Memory Numerics Effects Execution.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque PE.ge.
Local Arguments initial_a {m q} _.
Local Arguments initial_b {m q} _.
Local Arguments initial_writable {m q} _ b n _.
Local Arguments effect_valid {m mf w} _ b _.
Local Arguments effect_frame {m mf w} _ b z _ _.
Ltac distinct_all H q:=
assert(D0001:pid_a q<>pid_b q)by(separated H 0%nat 1%nat);
assert(D0002:pid_a q<>before_a q)by(separated H 0%nat 2%nat);
assert(D0003:pid_a q<>before_b q)by(separated H 0%nat 3%nat);
assert(D0004:pid_a q<>hist_a q)by(separated H 0%nat 4%nat);
assert(D0005:pid_a q<>hist_b q)by(separated H 0%nat 5%nat);
assert(D0006:pid_a q<>ret_a q)by(separated H 0%nat 6%nat);
assert(D0007:pid_a q<>ret_b q)by(separated H 0%nat 7%nat);
assert(D0008:pid_a q<>word_a q)by(separated H 0%nat 8%nat);
assert(D0009:pid_a q<>word_b q)by(separated H 0%nat 9%nat);
assert(D0010:pid_a q<>fields_a q)by(separated H 0%nat 10%nat);
assert(D0011:pid_a q<>fields_b q)by(separated H 0%nat 11%nat);
assert(D0102:pid_b q<>before_a q)by(separated H 1%nat 2%nat);
assert(D0103:pid_b q<>before_b q)by(separated H 1%nat 3%nat);
assert(D0104:pid_b q<>hist_a q)by(separated H 1%nat 4%nat);
assert(D0105:pid_b q<>hist_b q)by(separated H 1%nat 5%nat);
assert(D0106:pid_b q<>ret_a q)by(separated H 1%nat 6%nat);
assert(D0107:pid_b q<>ret_b q)by(separated H 1%nat 7%nat);
assert(D0108:pid_b q<>word_a q)by(separated H 1%nat 8%nat);
assert(D0109:pid_b q<>word_b q)by(separated H 1%nat 9%nat);
assert(D0110:pid_b q<>fields_a q)by(separated H 1%nat 10%nat);
assert(D0111:pid_b q<>fields_b q)by(separated H 1%nat 11%nat);
assert(D0203:before_a q<>before_b q)by(separated H 2%nat 3%nat);
assert(D0204:before_a q<>hist_a q)by(separated H 2%nat 4%nat);
assert(D0205:before_a q<>hist_b q)by(separated H 2%nat 5%nat);
assert(D0206:before_a q<>ret_a q)by(separated H 2%nat 6%nat);
assert(D0207:before_a q<>ret_b q)by(separated H 2%nat 7%nat);
assert(D0208:before_a q<>word_a q)by(separated H 2%nat 8%nat);
assert(D0209:before_a q<>word_b q)by(separated H 2%nat 9%nat);
assert(D0210:before_a q<>fields_a q)by(separated H 2%nat 10%nat);
assert(D0211:before_a q<>fields_b q)by(separated H 2%nat 11%nat);
assert(D0304:before_b q<>hist_a q)by(separated H 3%nat 4%nat);
assert(D0305:before_b q<>hist_b q)by(separated H 3%nat 5%nat);
assert(D0306:before_b q<>ret_a q)by(separated H 3%nat 6%nat);
assert(D0307:before_b q<>ret_b q)by(separated H 3%nat 7%nat);
assert(D0308:before_b q<>word_a q)by(separated H 3%nat 8%nat);
assert(D0309:before_b q<>word_b q)by(separated H 3%nat 9%nat);
assert(D0310:before_b q<>fields_a q)by(separated H 3%nat 10%nat);
assert(D0311:before_b q<>fields_b q)by(separated H 3%nat 11%nat);
assert(D0405:hist_a q<>hist_b q)by(separated H 4%nat 5%nat);
assert(D0406:hist_a q<>ret_a q)by(separated H 4%nat 6%nat);
assert(D0407:hist_a q<>ret_b q)by(separated H 4%nat 7%nat);
assert(D0408:hist_a q<>word_a q)by(separated H 4%nat 8%nat);
assert(D0409:hist_a q<>word_b q)by(separated H 4%nat 9%nat);
assert(D0410:hist_a q<>fields_a q)by(separated H 4%nat 10%nat);
assert(D0411:hist_a q<>fields_b q)by(separated H 4%nat 11%nat);
assert(D0506:hist_b q<>ret_a q)by(separated H 5%nat 6%nat);
assert(D0507:hist_b q<>ret_b q)by(separated H 5%nat 7%nat);
assert(D0508:hist_b q<>word_a q)by(separated H 5%nat 8%nat);
assert(D0509:hist_b q<>word_b q)by(separated H 5%nat 9%nat);
assert(D0510:hist_b q<>fields_a q)by(separated H 5%nat 10%nat);
assert(D0511:hist_b q<>fields_b q)by(separated H 5%nat 11%nat);
assert(D0607:ret_a q<>ret_b q)by(separated H 6%nat 7%nat);
assert(D0608:ret_a q<>word_a q)by(separated H 6%nat 8%nat);
assert(D0609:ret_a q<>word_b q)by(separated H 6%nat 9%nat);
assert(D0610:ret_a q<>fields_a q)by(separated H 6%nat 10%nat);
assert(D0611:ret_a q<>fields_b q)by(separated H 6%nat 11%nat);
assert(D0708:ret_b q<>word_a q)by(separated H 7%nat 8%nat);
assert(D0709:ret_b q<>word_b q)by(separated H 7%nat 9%nat);
assert(D0710:ret_b q<>fields_a q)by(separated H 7%nat 10%nat);
assert(D0711:ret_b q<>fields_b q)by(separated H 7%nat 11%nat);
assert(D0809:word_a q<>word_b q)by(separated H 8%nat 9%nat);
assert(D0810:word_a q<>fields_a q)by(separated H 8%nat 10%nat);
assert(D0811:word_a q<>fields_b q)by(separated H 8%nat 11%nat);
assert(D0910:word_b q<>fields_a q)by(separated H 9%nat 10%nat);
assert(D0911:word_b q<>fields_b q)by(separated H 9%nat 11%nat);
assert(D1011:fields_a q<>fields_b q)by(separated H 10%nat 11%nat).
Ltac no_zone:=cbn[zones union firstn skipn Nat.sub];unfold Region,PidZone;intuition congruence.
Lemma node_valid:forall m q,Admissible m q->forall(d:Driver q m)i b n,(i<=14)%nat->In(b,n)(buffers q)->Mem.valid_block(node q m d i)b.
Proof. intros m q H d i b n I IN;eapply range_valid;[exact(all_ranges m q H d(analyze m q H d)i I b n IN)|eapply buffers_positive;eauto]. Qed.
Lemma before_images:forall m q,Admissible m q->forall d:Driver q m,
 Mem.loadbytes(run_final q m d)(before_a q)0 112=Some(packet false)/\Mem.loadbytes(run_final q m d)(before_b q)0 112=Some(packet true).
Proof. intros m q H d;pose proof(analyze m q H d)as FC;distinct_all H q.
 assert(H1:Admissible(run_m1 q m d)q)by(eapply copy_admissible;[exact H|exact(run_before_a q m d)|exact D0002|exact D0102]).
 destruct(copied_bytes _ _ _ _ _ _ _ _(run_before_a q m d))as[ba[RA BA]].
 destruct(copied_bytes _ _ _ _ _ _ _ _(run_before_b q m d))as[bb[RB BB]].
 rewrite(initial_a H)in RA;injection RA as<-;rewrite(initial_b H1)in RB;injection RB as<-.
 split;eapply effect_bytes with(count:=112%nat).
 - exact(tails m q d FC 1%nat ltac:(lia)).
 - exact(node_valid m q H d 1%nat(before_a q)112 ltac:(lia)ltac:(cbn[buffers In];auto 20)).
 - exact BA.
 - intros;unfold tail;no_zone.
 - exact(tails m q d FC 2%nat ltac:(lia)).
 - exact(node_valid m q H d 2%nat(before_b q)112 ltac:(lia)ltac:(cbn[buffers In];auto 20)).
 - exact BB.
 - intros;unfold tail;no_zone. Qed.
Lemma final_objects:forall m q,Admissible m q->forall d:Driver q m,
 F.PidMemory(run_final q m d)(pid_a q)p8(after false)/\F.PidMemory(run_final q m d)(pid_b q)p8(after true).
Proof. intros m q H d;pose proof(analyze m q H d)as FC;distinct_all H q;split;eapply effect_pid_other.
 - exact(tails m q d FC 7%nat ltac:(lia)).
 - exact(fact_a7 _ _ _ FC).
 - intros z;unfold tail;no_zone.
 - exact(tails m q d FC 9%nat ltac:(lia)).
 - exact(fact_b9 _ _ _ FC).
 - intros z;unfold tail;no_zone. Qed.
Lemma history_words:forall m q,Admissible m q->forall d:Driver q m,
 Word(run_final q m d)(hist_a q)0 Int.zero/\Word(run_final q m d)(hist_a q)4 Int.zero/\Word(run_final q m d)(hist_b q)0(Int.repr 1065353216)/\Word(run_final q m d)(hist_b q)4 Int.zero.
Proof. intros m q H d;pose proof(analyze m q H d)as FC;distinct_all H q.
 assert(H4:Admissible(run_m4 q m d)q)by exact(fact_a4 _ _ _ FC).
 assert(H5:Admissible(run_m5 q m d)q)by(eapply copy_admissible;[exact H4|exact(run_hist_a q m d)|exact D0004|exact D0104]).
 destruct(initial_objects _ _ H4)as[A4 B4];destruct(initial_objects _ _ H5)as[A5 B5].
 assert(A0:Word(run_m5 q m d)(hist_a q)0 Int.zero).
 { change(Mem.load Mint32(run_m5 q m d)(hist_a q)(0+0)=Some(Vint(Float32.to_bits(initial false 21%nat))));eapply copied_float_word;[exact(run_hist_a q m d)|lia|lia|change(4|0);exists 0;lia|exact(F.pid_load _ _ _ _ A4 21%nat ltac:(lia))]. }
 assert(A1:Word(run_m5 q m d)(hist_a q)4 Int.zero).
 { change(Mem.load Mint32(run_m5 q m d)(hist_a q)(0+4)=Some(Vint(Float32.to_bits(initial false 22%nat))));eapply copied_float_word;[exact(run_hist_a q m d)|lia|lia|change(4|4);exists 1;lia|exact(F.pid_load _ _ _ _ A4 22%nat ltac:(lia))]. }
 assert(B0:Word(run_m6 q m d)(hist_b q)0(Int.repr 1065353216)).
 { change(Mem.load Mint32(run_m6 q m d)(hist_b q)(0+0)=Some(Vint(Float32.to_bits(initial true 21%nat))));eapply copied_float_word;[exact(run_hist_b q m d)|lia|lia|change(4|0);exists 0;lia|exact(F.pid_load _ _ _ _ B5 21%nat ltac:(lia))]. }
 assert(B1:Word(run_m6 q m d)(hist_b q)4 Int.zero).
 { change(Mem.load Mint32(run_m6 q m d)(hist_b q)(0+4)=Some(Vint(Float32.to_bits(initial true 22%nat))));eapply copied_float_word;[exact(run_hist_b q m d)|lia|lia|change(4|4);exists 1;lia|exact(F.pid_load _ _ _ _ B5 22%nat ltac:(lia))]. }
 unfold Word in *;refine(conj _ (conj _ (conj _ _))).
 - eapply effect_load;[exact(tails m q d FC 5%nat ltac:(lia))|exact(node_valid m q H d 5%nat(hist_a q)8 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact A0|intros;unfold tail;no_zone].
 - eapply effect_load;[exact(tails m q d FC 5%nat ltac:(lia))|exact(node_valid m q H d 5%nat(hist_a q)8 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact A1|intros;unfold tail;no_zone].
 - eapply effect_load;[exact(tails m q d FC 6%nat ltac:(lia))|exact(node_valid m q H d 6%nat(hist_b q)8 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact B0|intros;unfold tail;no_zone].
 - eapply effect_load;[exact(tails m q d FC 6%nat ltac:(lia))|exact(node_valid m q H d 6%nat(hist_b q)8 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact B1|intros;unfold tail;no_zone].
 Qed.

Lemma output_words:forall m q,Admissible m q->forall d:Driver q m,
 Word(run_final q m d)(word_a q)0 Int.zero/\Word(run_final q m d)(word_b q)0(Int.repr 1049825792).
Proof. intros m q H d;pose proof(analyze m q H d)as FC;distinct_all H q.
 assert(RA8:Mem.load Mfloat32(run_m8 q m d)(ret_a q)0=Some(Vsingle Float32.zero)).
 { pose proof(run_store_a q m d)as ST;rewrite(fact_va _ _ _ FC)in ST;exact(Mem.load_store_same _ _ _ _ _ _ ST). }
 assert(RB10:Mem.load Mfloat32(run_m10 q m d)(ret_b q)0=Some(Vsingle expected)).
 { pose proof(run_store_b q m d)as ST;rewrite(fact_vb _ _ _ FC)in ST;exact(Mem.load_store_same _ _ _ _ _ _ ST). }
 assert(RA10:Mem.load Mfloat32(run_m10 q m d)(ret_a q)0=Some(Vsingle Float32.zero)).
 { eapply effect_load;[exact(between m q d FC 8%nat 10%nat ltac:(lia))|exact(node_valid m q H d 8%nat(ret_a q)4 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact RA8|intros;no_zone]. }
 assert(RB11:Mem.load Mfloat32(run_m11 q m d)(ret_b q)0=Some(Vsingle expected)).
 { eapply effect_load;[exact(between m q d FC 10%nat 11%nat ltac:(lia))|exact(node_valid m q H d 10%nat(ret_b q)4 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact RB10|intros;no_zone]. }
 assert(WA11:Word(run_m11 q m d)(word_a q)0 Int.zero).
 { rewrite<-zero_word;change(Mem.load Mint32(run_m11 q m d)(word_a q)(0+0)=Some(Vint(Float32.to_bits Float32.zero)));eapply copied_float_word;[exact(run_word_a q m d)|lia|lia|change(4|0);exists 0;lia|exact RA10]. }
 assert(WB12:Word(run_m12 q m d)(word_b q)0(Int.repr 1049825792)).
 { rewrite<-expected_word;change(Mem.load Mint32(run_m12 q m d)(word_b q)(0+0)=Some(Vint(Float32.to_bits expected)));eapply copied_float_word;[exact(run_word_b q m d)|lia|lia|change(4|0);exists 0;lia|exact RB11]. }
 unfold Word in *;split;eapply effect_load.
 - exact(tails m q d FC 11%nat ltac:(lia)).
 - exact(node_valid m q H d 11%nat(word_a q)4 ltac:(lia)ltac:(cbn[buffers In];auto 20)).
 - exact WA11.
 - intros;unfold tail;no_zone.
 - exact(tails m q d FC 12%nat ltac:(lia)).
 - exact(node_valid m q H d 12%nat(word_b q)4 ltac:(lia)ltac:(cbn[buffers In];auto 20)).
 - exact WB12.
 - intros;unfold tail;no_zone. Qed.
Lemma copied_fields:forall m mf dst src snap,F.PidMemory m src p8 snap->Copy m dst 0 src 8 92 mf->forall j,(j<23)%nat->Word mf dst(4*Z.of_nat j)(Float32.to_bits(snap j)).
Proof. intros m mf dst src snap MEM CP j J.
 pose proof(F.pid_load _ _ _ _ MEM j J)as LD.
 unfold P.base,P.float_offset in LD;rewrite p8_unsigned in LD.
 assert(D:0<=4*Z.of_nat j)by(clear-J;lia).
 assert(BD:4*Z.of_nat j+4<=92)by(clear-J;lia).
 assert(AL:(4|0+4*Z.of_nat j))by(exists(Z.of_nat j);ring).
 pose proof(copied_float_word (Genv.to_senv(genv_genv PE.ge))m dst 0 src 8 92 mf(4*Z.of_nat j)(snap j)CP D BD AL LD)as RES.
 exact RES.
Qed.
Lemma fields_words:forall m q,Admissible m q->forall d:Driver q m,forall j,(j<23)%nat->
 Word(run_final q m d)(fields_a q)(4*Z.of_nat j)(Float32.to_bits(after false j))/\Word(run_final q m d)(fields_b q)(4*Z.of_nat j)(Float32.to_bits(after true j)).
Proof. intros m q H d j J;pose proof(analyze m q H d)as FC;distinct_all H q.
 assert(A12:F.PidMemory(run_m12 q m d)(pid_a q)p8(after false)).
 { eapply effect_pid_other;[exact(between m q d FC 7%nat 12%nat ltac:(lia))|exact(fact_a7 _ _ _ FC)|intros;no_zone]. }
 assert(B13:F.PidMemory(run_m13 q m d)(pid_b q)p8(after true)).
 { eapply effect_pid_other;[exact(between m q d FC 9%nat 13%nat ltac:(lia))|exact(fact_b9 _ _ _ FC)|intros;no_zone]. }
 assert(A13:Word(run_m13 q m d)(fields_a q)(4*Z.of_nat j)(Float32.to_bits(after false j))).
 { exact(copied_fields _ _ _ _ _ A12(run_fields_a q m d)j J). }
 split.
 - unfold Word in *;eapply effect_load;[exact(tails m q d FC 13%nat ltac:(lia))|exact(node_valid m q H d 13%nat(fields_a q)92 ltac:(lia)ltac:(cbn[buffers In];auto 20))|exact A13|intros;unfold tail;no_zone].
 - exact(copied_fields _ _ _ _ _ B13(run_fields_b q m d)j J). Qed.
Lemma equality_false:forall q m,Word m(word_a q)0 Int.zero->Word m(word_b q)0(Int.repr 1049825792)->EqualityFalse q m.
Proof. intros q m A B f k e.
 assert(ST:Steps PE.ge m(equality q)(Eval(Vint Int.zero)tint)).
 { unfold equality;eapply steps_compare.
 - intro env;eapply uint32_location;[lia|change(4<=18446744073709551616);lia|exact A].
 - intro env;eapply uint32_location;[lia|change(4<=18446744073709551616);lia|exact B].
 - reflexivity. }
 exact(ST f k e(fun x=>x)(ctx_top RV)). Qed.

Lemma reset_zone_pid:forall b bb z,Region b 12 16 bb z->PidZone b bb z.
Proof. intros b bb z[EQ Z];split;[exact EQ|].
 unfold P.footprint,F.dirty;destruct(Z_lt_dec z 16);[exists 4;cbn[In];split;[auto|lia]|].
 destruct(Z_lt_dec z 20);[exists 8;cbn[In];split;[auto|lia]|].
 destruct(Z_lt_dec z 24);[exists 12;cbn[In];split;[auto|lia]|exists 16;cbn[In];split;[auto|lia]]. Qed.
Lemma changed_pid:forall q(history:bool)b z,PidZone(if history then pid_b q else pid_a q)b z->Changed q b z.
Proof. intros q history b z[EQ[off[IN Z]]];subst b;exists(if history then pid_b q else pid_a q),(8+off),4;split;[|split;[reflexivity|lia]].
 unfold ranges;destruct history.
 - apply in_or_app;right;apply in_or_app;left;apply in_map_iff;exists off;split;[reflexivity|exact IN].
 - apply in_or_app;left;apply in_map_iff;exists off;split;[reflexivity|exact IN]. Qed.
Lemma changed_buffer:forall q target n b z,In(target,n)(skipn 2(buffers q))->Region target 0 n b z->Changed q b z.
Proof. intros q target n b z IN[EQ Z];subst b;exists target,0,n;split;[|auto];unfold ranges;apply in_or_app;right;apply in_or_app;right;apply in_map_iff;exists(target,n);split;[reflexivity|exact IN]. Qed.
Lemma all_changed:forall q b z,tail q 0%nat b z->Changed q b z.
Proof. intros q b z W;cbn[tail zones skipn union]in W.
 destruct W as[W|[W|[W|[W|[W|[W|[W|[W|[W|[W|[W|[W|[W|[W|BAD]]]]]]]]]]]]]].
 - eapply changed_buffer with(target:=before_a q)(n:=112);[cbn[buffers skipn In];auto 20|exact W].
 - eapply changed_buffer with(target:=before_b q)(n:=112);[cbn[buffers skipn In];auto 20|exact W].
 - apply(changed_pid q false);eapply reset_zone_pid;exact W.
 - apply(changed_pid q true);eapply reset_zone_pid;exact W.
 - eapply changed_buffer with(target:=hist_a q)(n:=8);[cbn[buffers skipn In];auto 20|exact W].
 - eapply changed_buffer with(target:=hist_b q)(n:=8);[cbn[buffers skipn In];auto 20|exact W].
 - apply(changed_pid q false);exact W.
 - eapply changed_buffer with(target:=ret_a q)(n:=4);[cbn[buffers skipn In];auto 20|exact W].
 - apply(changed_pid q true);exact W.
 - eapply changed_buffer with(target:=ret_b q)(n:=4);[cbn[buffers skipn In];auto 20|exact W].
 - eapply changed_buffer with(target:=word_a q)(n:=4);[cbn[buffers skipn In];auto 20|exact W].
 - eapply changed_buffer with(target:=word_b q)(n:=4);[cbn[buffers skipn In];auto 20|exact W].
 - eapply changed_buffer with(target:=fields_a q)(n:=92);[cbn[buffers skipn In];auto 20|exact W].
 - eapply changed_buffer with(target:=fields_b q)(n:=92);[cbn[buffers skipn In];auto 20|exact W].
 - contradiction.
Qed.

Lemma global_frame:forall m q,Admissible m q->forall d:Driver q m,GlobalFrame q m(run_final q m d).
Proof. intros m q H d b z VB OUT;pose proof(tails m q d(analyze m q H d)0%nat ltac:(lia))as E;apply(effect_frame E b z VB);intro W;apply OUT;apply all_changed;exact W. Qed.
Lemma reset_outside:forall z,~P.footprint F.dirty(z-8)->~(12<=z<28).
Proof. intros z N Z;apply N;exact(proj2(reset_zone_pid 1%positive 1%positive z(conj eq_refl Z))). Qed.
Lemma packet_byte:forall history m b z,Mem.loadbytes m b 0 112=Some(packet history)->0<=z<112->exists c,Mem.load Mint8unsigned m b z=Some(Vint c).
Proof. intros history m b z RD Z.
 destruct(initialized_byte m b 0 112(packet history)(Z.to_nat z)RD(packet_initialized history)ltac:(clear-Z;lia))as[c LD].
 replace(0+Z.of_nat(Z.to_nat z))with z in LD by(clear-Z;lia).
 exists c;exact LD.
Qed.
Lemma byte_frame:forall m q,Admissible m q->forall d:Driver q m,forall z,0<=z<112->~P.footprint F.dirty(z-8)->
 Mem.load Mint8unsigned(run_final q m d)(pid_a q)z=Mem.load Mint8unsigned(run_final q m d)(before_a q)z/\
 Mem.load Mint8unsigned(run_final q m d)(pid_b q)z=Mem.load Mint8unsigned(run_final q m d)(before_b q)z.
Proof. intros m q H d z Z OUT;pose proof(analyze m q H d)as FC;distinct_all H q.
 pose proof(reset_outside z OUT)as RESET;
 destruct(before_images m q H d)as[BA BB].
 assert(ZA:exists c,Mem.load Mint8unsigned m(pid_a q)z=Some(Vint c)).
 { eapply packet_byte;[exact(initial_a H)|exact Z]. }
 assert(ZB:exists c,Mem.load Mint8unsigned m(pid_b q)z=Some(Vint c)).
 { eapply packet_byte;[exact(initial_b H)|exact Z]. }
 assert(COPYA:Mem.loadbytes m(pid_a q)z 1=Mem.loadbytes(run_final q m d)(before_a q)z 1).
 { pose proof(same_bytes_slice _ _ _ _ _ _ _ _ z 1(initial_a H)BA ltac:(clear-Z;lia)ltac:(clear-Z;lia)ltac:(clear-Z;lia))as EQ;exact EQ. }
 assert(COPYB:Mem.loadbytes m(pid_b q)z 1=Mem.loadbytes(run_final q m d)(before_b q)z 1).
 { pose proof(same_bytes_slice _ _ _ _ _ _ _ _ z 1(initial_b H)BB ltac:(clear-Z;lia)ltac:(clear-Z;lia)ltac:(clear-Z;lia))as EQ;exact EQ. }
 destruct ZA as[ca LA];destruct ZB as[cb LB].
 assert(FA:Mem.load Mint8unsigned(run_final q m d)(pid_a q)z=Some(Vint ca)).
 { eapply effect_load;[exact(tails m q d FC 0%nat ltac:(clear-Z;lia))|exact(node_valid m q H d 0%nat(pid_a q)112 ltac:(clear-Z;lia)ltac:(cbn[buffers In];auto 20))|exact LA|intros zz ZZ;cbn[size_chunk]in ZZ;assert(zz=z)by(clear-ZZ;lia);subst zz;unfold tail;cbn[zones union skipn];unfold Region,PidZone;intuition congruence]. }
 assert(FB:Mem.load Mint8unsigned(run_final q m d)(pid_b q)z=Some(Vint cb)).
 { eapply effect_load;[exact(tails m q d FC 0%nat ltac:(clear-Z;lia))|exact(node_valid m q H d 0%nat(pid_b q)112 ltac:(clear-Z;lia)ltac:(cbn[buffers In];auto 20))|exact LB|intros zz ZZ;cbn[size_chunk]in ZZ;assert(zz=z)by(clear-ZZ;lia);subst zz;unfold tail;cbn[zones union skipn];unfold Region,PidZone;intuition congruence]. }
 destruct(Mem.load_loadbytes _ _ _ _ _ LA)as[va[RA DA]];destruct(Mem.load_loadbytes _ _ _ _ _ LB)as[vb[RB DB]].
 assert(BLA:Mem.load Mint8unsigned(run_final q m d)(before_a q)z=Some(Vint ca)).
 { pose proof(Mem.loadbytes_load Mint8unsigned(run_final q m d)(before_a q)z va ltac:(exact(eq_trans(eq_sym COPYA)RA))ltac:(change(1|z);exists z;clear-Z;lia))as RES;rewrite<-DA in RES;exact RES. }
 assert(BLB:Mem.load Mint8unsigned(run_final q m d)(before_b q)z=Some(Vint cb)).
 { pose proof(Mem.loadbytes_load Mint8unsigned(run_final q m d)(before_b q)z vb ltac:(exact(eq_trans(eq_sym COPYB)RB))ltac:(change(1|z);exists z;clear-Z;lia))as RES;rewrite<-DB in RES;exact RES. }
 split;congruence. Qed.
