From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Csem.
From FivePIDResetSupport Require Import Copy ByteMemory.
Require FivePIDResetSupport.Call FivePIDFilteredAttempt001.Proof.
From FivePIDResetHistorySupport Require Import Contract Memory Numerics Effects.
Import ListNotations.
Local Open Scope Z_scope.
Local Arguments initial_writable {m q} _ b n _.
Lemma return_access:forall m q b,Ranges m q->In(b,4)(buffers q)->Mem.valid_access m Mfloat32 b 0 Writable.
Proof. intros m q b RS IN;split;[intros z Z;apply(RS b 4 IN);cbn[size_chunk]in Z;lia|change(4|0);exists 0;lia]. Qed.
Lemma driver_exists:forall m q,Admissible m q->exists d:Driver q m,True.
Proof. intros m q H.
 assert(C1:CopyPre m(before_a q)0(pid_a q)0 112).
 { eapply ranges_copy_pre with(q:=q)(nd:=112)(ns:=112);[exact(initial_ranges _ _ H)|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 2%nat 0%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m(before_a q)0(pid_a q)0 112 ltac:(clear;lia)C1)as[m1 BA].
 assert(H1:Admissible m1 q)by(eapply copy_admissible;[exact H|exact BA|separated H 0%nat 2%nat|separated H 1%nat 2%nat]).
 assert(C2:CopyPre m1(before_b q)0(pid_b q)0 112).
 { eapply ranges_copy_pre with(q:=q)(nd:=112)(ns:=112);[exact(initial_ranges _ _ H1)|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 3%nat 1%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m1(before_b q)0(pid_b q)0 112 ltac:(clear;lia)C2)as[m2 BB].
 assert(H2:Admissible m2 q)by(eapply copy_admissible;[exact H1|exact BB|separated H 0%nat 3%nat|separated H 1%nat 3%nat]).
 destruct(FivePIDResetSupport.Call.reset_call_summary(pid_a q)p8 Float32.zero m2 ltac:(apply range_reset_memory;exact(initial_writable H2(pid_a q)112 ltac:(cbn[buffers In];auto 20))))as[m3[RA[PA WA]]].
 assert(H3:Admissible m3 q)by(eapply(reset_admissible _ _ _ false);eauto).
 destruct(FivePIDResetSupport.Call.reset_call_summary(pid_b q)p8 Float32.zero m3 ltac:(apply range_reset_memory;exact(initial_writable H3(pid_b q)112 ltac:(cbn[buffers In];auto 20))))as[m4[RB[PB WB]]].
 assert(H4:Admissible m4 q)by(eapply(reset_admissible _ _ _ true);eauto).
 assert(C5:CopyPre m4(hist_a q)0(pid_a q)92 8).
 { eapply ranges_copy_pre with(q:=q)(nd:=8)(ns:=112);[exact(initial_ranges _ _ H4)|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 4%nat 0%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m4(hist_a q)0(pid_a q)92 8 ltac:(clear;lia)C5)as[m5 HA].
 assert(H5:Admissible m5 q)by(eapply copy_admissible;[exact H4|exact HA|separated H 0%nat 4%nat|separated H 1%nat 4%nat]).
 assert(C6:CopyPre m5(hist_b q)0(pid_b q)92 8).
 { eapply ranges_copy_pre with(q:=q)(nd:=8)(ns:=112);[exact(initial_ranges _ _ H5)|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 5%nat 1%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m5(hist_b q)0(pid_b q)92 8 ltac:(clear;lia)C6)as[m6 HB].
 assert(H6:Admissible m6 q)by(eapply copy_admissible;[exact H5|exact HB|separated H 0%nat 5%nat|separated H 1%nat 5%nat]).
 destruct(initial_objects _ _ H6)as[A6 B6].
 destruct(FivePIDFilteredAttempt001.Proof.normal_call_summary_proved(pid_a q)p8(initial false)Float32.zero m6 A6(initial_fdomain false))as[m7[UA RESTA]].
 rewrite output_exact in UA;destruct(update_post false _ _ _ _ A6 UA)as[VA[A7 E7]].
 assert(R7:Ranges m7 q)by(eapply effect_ranges;[exact E7|exact(initial_ranges _ _ H6)]).
 destruct(Mem.valid_access_store m7 Mfloat32(ret_a q)0(Vsingle Float32.zero)(return_access m7 q(ret_a q)R7 ltac:(cbn[buffers In];auto 20)))as[m8 SA].
 pose proof(store_effect _ _ _ _ _ _ SA)as E8;cbn[size_chunk]in E8.
 assert(R8:Ranges m8 q)by(eapply effect_ranges;eauto).
 assert(B7:F.PidMemory m7(pid_b q)p8(initial true)).
 { eapply effect_pid_other;[exact E7|exact B6|intros z[EQ _];assert(NE:pid_b q<>pid_a q)by(separated H 1%nat 0%nat);exact(NE EQ)]. }
 assert(B8:F.PidMemory m8(pid_b q)p8(initial true)).
 { eapply effect_pid_other;[exact E8|exact B7|intros z[EQ _];assert(NE:pid_b q<>ret_a q)by(separated H 1%nat 6%nat);exact(NE EQ)]. }
 destruct(FivePIDFilteredAttempt001.Proof.normal_call_summary_proved(pid_b q)p8(initial true)Float32.zero m8 B8(initial_fdomain true))as[m9[UB RESTB]].
 rewrite output_exact in UB;destruct(update_post true _ _ _ _ B8 UB)as[VB[B9 E9]].
 assert(R9:Ranges m9 q)by(eapply effect_ranges;eauto).
 destruct(Mem.valid_access_store m9 Mfloat32(ret_b q)0(Vsingle expected)(return_access m9 q(ret_b q)R9 ltac:(cbn[buffers In];auto 20)))as[m10 SB].
 pose proof(store_effect _ _ _ _ _ _ SB)as E10;cbn[size_chunk]in E10.
 assert(R10:Ranges m10 q)by(eapply effect_ranges;eauto).
 assert(C11:CopyPre m10(word_a q)0(ret_a q)0 4).
 { eapply ranges_copy_pre with(q:=q)(nd:=4)(ns:=4);[exact R10|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 8%nat 6%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m(before_a q)0(pid_a q)0 112 ltac:(clear;lia)C11)as[m11 OA].
 assert(R11:Ranges m11 q)by(eapply effect_ranges;[apply(copy_effect _ _ _ _ _ _ _ OA)|exact R10]).
 assert(C12:CopyPre m11(word_b q)0(ret_b q)0 4).
 { eapply ranges_copy_pre with(q:=q)(nd:=4)(ns:=4);[exact R11|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 9%nat 7%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m(before_a q)0(pid_a q)0 112 ltac:(clear;lia)C12)as[m12 OB].
 assert(R12:Ranges m12 q)by(eapply effect_ranges;[apply(copy_effect _ _ _ _ _ _ _ OB)|exact R11]).
 assert(C13:CopyPre m12(fields_a q)0(pid_a q)8 92).
 { eapply ranges_copy_pre with(q:=q)(nd:=92)(ns:=112);[exact R12|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 10%nat 0%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m(before_a q)0(pid_a q)0 112 ltac:(clear;lia)C13)as[m13 FA].
 assert(R13:Ranges m13 q)by(eapply effect_ranges;[apply(copy_effect _ _ _ _ _ _ _ FA)|exact R12]).
 assert(C14:CopyPre m13(fields_b q)0(pid_b q)8 92).
 { eapply ranges_copy_pre with(q:=q)(nd:=92)(ns:=112);[exact R13|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 11%nat 1%nat|clear;lia|clear;lia|clear;lia|clear;lia]. }
 destruct(copy_exists (Genv.to_senv(genv_genv PE.ge))m(before_a q)0(pid_a q)0 112 ltac:(clear;lia)C14)as[mf FB].
 assert(R14:Ranges mf q)by(eapply effect_ranges;[apply(copy_effect _ _ _ _ _ _ _ FB)|exact R13]).
 exists {|run_m1:=m1;run_m2:=m2;run_m3:=m3;run_m4:=m4;run_m5:=m5;run_m6:=m6;run_m7:=m7;run_m8:=m8;run_m9:=m9;run_m10:=m10;run_m11:=m11;run_m12:=m12;run_m13:=m13;run_final:=mf;run_a:=Vsingle Float32.zero;run_b:=Vsingle expected;run_before_a:=BA;run_before_b:=BB;run_reset_a:=RA;run_reset_b:=RB;run_hist_a:=HA;run_hist_b:=HB;run_update_a:=UA;run_store_a:=SA;run_update_b:=UB;run_store_b:=SB;run_word_a:=OA;run_word_b:=OB;run_fields_a:=FA;run_fields_b:=FB|};exact I.
Qed.
Print Assumptions driver_exists.
