From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Csyntax Csem Smallstep.
From FiveMatInv3Case Require Import MatrixMemory.
From FiveInv2Case Require Import Contract RecheckSupport.
From FiveMatrixInplaceSupport Require Import Contract Memory Call Copy Observe Witness.
Import ListNotations.
Local Open Scope Z_scope.
Ltac separate:=repeat match goal with H:NoDup(_::_)|-_=>inversion H;subst;clear H end;cbn[In]in *;intuition congruence.
Lemma packet_write:forall m b f lo hi,Packet m b f lo hi->WriteRegion m b p4 4.
Proof. intros m b f lo hi[RP _];unfold WriteRegion;rewrite p4_unsigned;split;[exists 1;lia|];split;[change(20<=18446744073709551616);lia|intros z Z;apply RP;lia]. Qed.
Lemma packet_copy_pre:forall m b f lo hi dst,Packet m b f lo hi->b<>dst->Mem.range_perm m dst 0 16 Cur Writable->CopyPre m b p4 dst.
Proof. intros m b f lo hi dst[RP _]NE WR;unfold CopyPre;rewrite p4_unsigned;split;[exact NE|];split;[change(20<=18446744073709551615);lia|];split;[intros z Z;eapply Mem.perm_implies;[apply RP;lia|constructor]|exact WR]. Qed.
Lemma initial_copy_preconditions:forall m src out ali wd wa ws,HarnessCase m src out ali wd wa ws->CopyPre m out p4 wd/\CopyPre m ali p4 wa/\CopyPre m src p4 ws.
Proof. intros m src out ali wd wa ws[ND[S[O[A[WD[WA WS]]]]]];split.
 - eapply packet_copy_pre;[exact O|separate|exact WD].
 - split;[eapply packet_copy_pre;[exact A|separate|exact WA]|eapply packet_copy_pre;[exact S|separate|exact WS]]. Qed.
Lemma packet_members_valid:forall m src out ali wd wa ws,HarnessCase m src out ali wd wa ws->forall b,In b[src;out;ali]->Mem.valid_block m b.
Proof. intros m src out ali wd wa ws[_[S[O[A _]]]]b[->|[->|[->|BAD]]];try contradiction;eapply packet_valid;eauto. Qed.
Lemma call_case_pre:forall m src out ali wd wa ws,HarnessCase m src out ali wd wa ws->Pre false m out src p4 p4.
Proof. intros m src out ali wd wa ws[ND[S[O[A[WD[WA WS]]]]]];split;[unfold link;separate|];split;[eapply packet_write;exact O|exact(proj1(proj2 S))]. Qed.
Lemma after_first_alias_pre:forall m md src out ali wd wa ws,HarnessCase m src out ali wd wa ws->Post false m md out p4->Pre true md ali ali p4 p4.
Proof. intros m md src out ali wd wa ws[ND[S[O[A[WD[WA WS]]]]]]PD;split;[split;reflexivity|];split.
 - eapply post_write;[exact PD|eapply packet_write;exact A].
 - eapply post_reads_other;[exact PD|separate|exact(proj1(proj2 A))]. Qed.
Lemma actual_copy_preconditions:forall m md ma src out ali wd wa ws,HarnessCase m src out ali wd wa ws->Post false m md out p4->Post true md ma ali p4->CopyPre ma out p4 wd/\CopyPre ma ali p4 wa/\CopyPre ma src p4 ws.
Proof. intros m md ma src out ali wd wa ws CASE PD PA;destruct(initial_copy_preconditions _ _ _ _ _ _ _ CASE)as[D[A S]];split.
 - eapply post_pre_copy;[exact PA|eapply post_pre_copy;[exact PD|exact D]].
 - split;[eapply post_pre_copy;[exact PA|eapply post_pre_copy;[exact PD|exact A]]|eapply post_pre_copy;[exact PA|eapply post_pre_copy;[exact PD|exact S]]]. Qed.
Theorem three_copy_positions:forall m md ma c1 c2 src out ali wd wa ws,HarnessCase m src out ali wd wa ws->Post false m md out p4->Post true md ma ali p4->Copied ma c1 out p4 wd->Copied c1 c2 ali p4 wa->CopyPre ma out p4 wd/\CopyPre c1 ali p4 wa/\CopyPre c2 src p4 ws.
Proof. intros m md ma c1 c2 src out ali wd wa ws CASE PD PA C1 C2;destruct(actual_copy_preconditions _ _ _ _ _ _ _ _ _ CASE PD PA)as[D[A S]];split;[exact D|];split;[eapply copied_pre;eauto|eapply copied_pre;[exact C2|eapply copied_pre;eauto]]. Qed.
Lemma calls_packet_frame:forall m md ma src out ali wd wa ws,HarnessCase m src out ali wd wa ws->Post false m md out p4->Post true md ma ali p4->PacketFrame m ma src out ali.
Proof. intros m md ma src out ali wd wa ws CASE PD PA b z n IN OUT.
 pose proof(packet_members_valid _ _ _ _ _ _ _ CASE b IN)as V0.
 assert(V1:Mem.valid_block md b)by(eapply post_valid;[exact PD|exact V0]).
 destruct PD as[_[_[FD _]]];destruct PA as[_[_[FA _]]].
 rewrite(FA b z n V1 ltac:(right;rewrite p4_unsigned;lia));rewrite(FD b z n V0 ltac:(right;rewrite p4_unsigned;lia));reflexivity. Qed.
Lemma copied_wordloads_other:forall m mf src p dst b ws,Copied m mf src p dst->b<>dst->WordLoads m b ws->WordLoads mf b ws.
Proof. intros m mf src p dst b ws CP NE W i I;eapply copied_load;eauto. Qed.
Theorem harness_replay:HarnessReplay.
Proof. intros m src out ali wd wa ws CASE;pose proof CASE as C0;destruct C0 as[ND[PS[PO[PA0[WRD[WRA WRS]]]]]].
 assert(PD0:Pre false m out src p4 p4)by(eapply call_case_pre;exact CASE).
 destruct(call_summary_current false m out src p4 p4 PD0)as[md[CALLD[PD[SAFED ALLD]]]].
 assert(PA1:Pre true md ali ali p4 p4)by(eapply after_first_alias_pre;eauto).
 destruct(call_summary_current true md ali ali p4 p4 PA1)as[ma[CALLA[PA[SAFEA ALLA]]]].
 destruct(actual_copy_preconditions m md ma src out ali wd wa ws CASE PD PA)as[CD[CA CS]].
 assert(RD:Reads ma out p4 4(output false))by(eapply post_reads_other;[exact PA|separate|exact(proj1(proj2 PD))]).
 assert(RA:Reads ma ali p4 4(output true))by exact(proj1(proj2 PA)).
 assert(RS:Reads ma src p4 4 input)by(eapply post_reads_other;[exact PA|separate|eapply post_reads_other;[exact PD|separate|exact(proj1(proj2 PS))]]).
 assert(FR:PacketFrame m ma src out ali)by(eapply calls_packet_frame;eauto).
 destruct(copy_checks ma out p4 wd CD)as[c1[C1[GUARDD WORDD]]].
 assert(CA1:CopyPre c1 ali p4 wa)by(eapply copied_pre;eauto).
 destruct(copy_checks c1 ali p4 wa CA1)as[c2[C2[GUARDA WORDA]]].
 assert(CS2:CopyPre c2 src p4 ws)by(eapply copied_pre;[exact C2|eapply copied_pre;eauto]).
 destruct(copy_checks c2 src p4 ws CS2)as[observed[C3[GUARDS WORDS]]].
 assert(WD1:WordLoads c1 wd(words false)).
 { intros i I;rewrite<-(output_word false i I);eapply copied_float_words;[exact C1|exact RD|exact I]. }
 assert(RA1:Reads c1 ali p4 4(output true))by(eapply copied_reads;[exact C1|separate|exact RA]).
 assert(WA2:WordLoads c2 wa(words true)).
 { intros i I;rewrite<-(output_word true i I);eapply copied_float_words;[exact C2|exact RA1|exact I]. }
 assert(RS1:Reads c1 src p4 4 input)by(eapply copied_reads;[exact C1|separate|exact RS]).
 assert(RS2:Reads c2 src p4 4 input)by(eapply copied_reads;[exact C2|separate|exact RS1]).
 assert(WS3:WordLoads observed ws[1073741824;0;0;1082130432]).
 { intros i I;rewrite<-(input_word i I);eapply copied_float_words;[exact C3|exact RS2|exact I]. }
 assert(WD3:WordLoads observed wd(words false))by(eapply copied_wordloads_other;[exact C3|separate|eapply copied_wordloads_other;[exact C2|separate|exact WD1]]).
 assert(WA3:WordLoads observed wa(words true))by(eapply copied_wordloads_other;[exact C3|separate|exact WA2]).
 assert(RS3:Reads observed src p4 4 input)by(eapply copied_reads;[exact C3|separate|exact RS2]).
 assert(FINALFRAME:PacketFrame m observed src out ali).
 { intros b z n IN OUT;rewrite(copied_bytes _ _ _ _ _ C3 b z n ltac:(destruct IN as[->|[->|[->|BAD]]];try contradiction;separate));
   rewrite(copied_bytes _ _ _ _ _ C2 b z n ltac:(destruct IN as[->|[->|[->|BAD]]];try contradiction;separate));
   rewrite(copied_bytes _ _ _ _ _ C1 b z n ltac:(destruct IN as[->|[->|[->|BAD]]];try contradiction;separate));apply FR;assumption. }
 assert(VOUT:Mem.valid_block md out)by(eapply post_valid;[exact PD|eapply packet_valid;exact PO]).
 assert(BYD:Mem.loadbytes ma out 4 16=Some(encoded false)).
 { rewrite(post_bytes_other true md ma ali p4 out 4 16 PA VOUT ltac:(separate));pose proof(proj2(proj2(proj2(proj2(proj2 PD)))))as BY;rewrite p4_unsigned in BY;exact BY. }
 assert(BYA:Mem.loadbytes ma ali 4 16=Some(encoded true))by(pose proof(proj2(proj2(proj2(proj2(proj2 PA)))))as BY;rewrite p4_unsigned in BY;exact BY).
 assert(BYD3:Mem.loadbytes observed out 4 16=Some(encoded false)).
 { rewrite(copied_bytes _ _ _ _ _ C3 out 4 16 ltac:(separate)),(copied_bytes _ _ _ _ _ C2 out 4 16 ltac:(separate)),(copied_bytes _ _ _ _ _ C1 out 4 16 ltac:(separate));exact BYD. }
 assert(BYA3:Mem.loadbytes observed ali 4 16=Some(encoded true)).
 { rewrite(copied_bytes _ _ _ _ _ C3 ali 4 16 ltac:(separate)),(copied_bytes _ _ _ _ _ C2 ali 4 16 ltac:(separate)),(copied_bytes _ _ _ _ _ C1 ali 4 16 ltac:(separate));exact BYA. }
 exists md,ma,c1,c2,observed;split;[exact CALLD|];split;[exact CALLA|];split;[exact PD|];split;[exact PA|];split;[exact C1|];split;[exact C2|];split;[exact C3|];split;[exact WD3|];split;[exact WA3|];split;[exact WS3|];split;[exact RS3|];split;[exact FINALFRAME|].
 split;[apply word_assertion;exact WD3|];split;[apply word_assertion;exact WA3|];split;[apply word_assertion;exact WS3|];split;[apply pair_assertion_false;assumption|].
 rewrite BYD3,BYA3;intro EQ;apply encoded_distinct;exact(f_equal(fun x:option(list memval)=>match x with Some y=>y|None=>[]end)EQ). Qed.

Lemma packet_frame_load:forall m mf src out ali b z v,PacketFrame m mf src out ali->In b[src;out;ali]->(z=0\/z=20)->Mem.load Mint32 m b z=Some v->Mem.load Mint32 mf b z=Some v.
Proof. intros m mf src out ali b z v FR IN Z LD.
 destruct(Mem.load_loadbytes Mint32 m b z v LD)as[bytes[BY DE]].
 assert(BYF:Mem.loadbytes mf b z 4=Some bytes)by(rewrite(FR b z 4 IN ltac:(lia));exact BY).
 pose proof(Mem.loadbytes_load Mint32 mf b z bytes BYF ltac:(change(4|z);destruct Z as[-> | ->];[exists 0|exists 5];lia))as L;rewrite<-DE in L;exact L. Qed.
Theorem harness_sentinels:forall m mf src out ali wd wa ws,HarnessCase m src out ali wd wa ws->PacketFrame m mf src out ali->
 Mem.load Mint32 mf src 0=Some(Vint(Int.repr 287454020))/\Mem.load Mint32 mf src 20=Some(Vint(Int.repr 1432778632))/\
 Mem.load Mint32 mf out 0=Some(Vint(Int.repr 2443359172))/\Mem.load Mint32 mf out 20=Some(Vint(Int.repr 3588683528))/\
 Mem.load Mint32 mf ali 0=Some(Vint(Int.repr 422198092))/\Mem.load Mint32 mf ali 20=Some(Vint(Int.repr 1567522688)).
Proof. intros m mf src out ali wd wa ws[_[[_[_[S0 S1]]][[_[_[O0 O1]]][[_[_[A0 A1]]]_]]]]FR.
 repeat split;eapply packet_frame_load;try exact FR;try solve[cbn[In];auto];try solve[auto];assumption. Qed.
