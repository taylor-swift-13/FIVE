From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FivePIDResetSupport Require Import Copy ByteMemory.
Require FivePIDResetSupport.Call FivePIDFilteredAttempt001.Proof FivePIDFilteredSupport.PidTrChain.
From FivePIDResetHistorySupport Require Import Contract Memory CallerPermissions Numerics Effects.
Import ListNotations.
Local Open Scope Z_scope.
Local Arguments initial_distinct {m q} _.
Local Arguments initial_writable {m q} _ b n _.
Local Arguments initial_a {m q} _.
Local Arguments initial_b {m q} _.
Local Arguments effect_valid {m mf w} _ b _.
Local Arguments effect_perm {m mf w} _ b z perm _.
Local Arguments effect_frame {m mf w} _ b z _ _.
Record Facts(m:mem)(q:Layout)(d:Driver q m):Prop:={
 fact_e01:Effect (m)(run_m1 q m d)(Region(before_a q)0 112);
 fact_e02:Effect (run_m1 q m d)(run_m2 q m d)(Region(before_b q)0 112);
 fact_e03:Effect (run_m2 q m d)(run_m3 q m d)(Region(pid_a q)12 16);
 fact_e04:Effect (run_m3 q m d)(run_m4 q m d)(Region(pid_b q)12 16);
 fact_e05:Effect (run_m4 q m d)(run_m5 q m d)(Region(hist_a q)0 8);
 fact_e06:Effect (run_m5 q m d)(run_m6 q m d)(Region(hist_b q)0 8);
 fact_e07:Effect (run_m6 q m d)(run_m7 q m d)(PidZone(pid_a q));
 fact_e08:Effect (run_m7 q m d)(run_m8 q m d)(Region(ret_a q)0 4);
 fact_e09:Effect (run_m8 q m d)(run_m9 q m d)(PidZone(pid_b q));
 fact_e10:Effect (run_m9 q m d)(run_m10 q m d)(Region(ret_b q)0 4);
 fact_e11:Effect (run_m10 q m d)(run_m11 q m d)(Region(word_a q)0 4);
 fact_e12:Effect (run_m11 q m d)(run_m12 q m d)(Region(word_b q)0 4);
 fact_e13:Effect (run_m12 q m d)(run_m13 q m d)(Region(fields_a q)0 92);
 fact_e14:Effect (run_m13 q m d)(run_final q m d)(Region(fields_b q)0 92);
 fact_a2:Admissible(run_m2 q m d)q;
 fact_a3:Admissible(run_m3 q m d)q;
 fact_a4:Admissible(run_m4 q m d)q;
 fact_a6:Admissible(run_m6 q m d)q;
 fact_b8:F.PidMemory(run_m8 q m d)(pid_b q)p8(initial true);
 fact_a7:F.PidMemory(run_m7 q m d)(pid_a q)p8(after false);
 fact_b9:F.PidMemory(run_m9 q m d)(pid_b q)p8(after true);
 fact_va:run_a q m d=Vsingle Float32.zero;
 fact_vb:run_b q m d=Vsingle expected
}.
Lemma analyze:forall m q,Admissible m q->forall d:Driver q m,Facts m q d.
Proof. intros m q H d.
 assert(H1:Admissible(run_m1 q m d)q)by(eapply copy_admissible;[exact H|exact(run_before_a q m d)|separated H 0%nat 2%nat|separated H 1%nat 2%nat]).
 assert(H2:Admissible(run_m2 q m d)q)by(eapply copy_admissible;[exact H1|exact(run_before_b q m d)|separated H 0%nat 3%nat|separated H 1%nat 3%nat]).
 assert(RA:R.Post(run_m2 q m d)(pid_a q)p8 Float32.zero Vundef(run_m3 q m d)).
 { eapply FivePIDResetSupport.Call.reset_all_returns;[apply range_reset_memory;exact(initial_writable H2(pid_a q)112 ltac:(cbn[buffers In];auto 20))|exact(run_reset_a q m d)]. }
 assert(H3:Admissible(run_m3 q m d)q)by(eapply(reset_admissible _ _ _ false);eauto).
 assert(RB:R.Post(run_m3 q m d)(pid_b q)p8 Float32.zero Vundef(run_m4 q m d)).
 { eapply FivePIDResetSupport.Call.reset_all_returns;[apply range_reset_memory;exact(initial_writable H3(pid_b q)112 ltac:(cbn[buffers In];auto 20))|exact(run_reset_b q m d)]. }
 assert(H4:Admissible(run_m4 q m d)q)by(eapply(reset_admissible _ _ _ true);eauto).
 assert(H5:Admissible(run_m5 q m d)q)by(eapply copy_admissible;[exact H4|exact(run_hist_a q m d)|separated H 0%nat 4%nat|separated H 1%nat 4%nat]).
 assert(H6:Admissible(run_m6 q m d)q)by(eapply copy_admissible;[exact H5|exact(run_hist_b q m d)|separated H 0%nat 5%nat|separated H 1%nat 5%nat]).
 destruct(initial_objects _ _ H6)as[A6 B6].
 destruct(update_post false _ _ _ _ A6(run_update_a q m d))as[VA[A7 E7]].
 pose proof(store_effect _ _ _ _ _ _(run_store_a q m d))as E8;cbn[size_chunk]in E8.
 assert(B7:F.PidMemory(run_m7 q m d)(pid_b q)p8(initial true)).
 { eapply effect_pid_other;[exact E7|exact B6|intros z[EQ _];assert(NE:pid_b q<>pid_a q)by(separated H 1%nat 0%nat);exact(NE EQ)]. }
 assert(B8:F.PidMemory(run_m8 q m d)(pid_b q)p8(initial true)).
 { eapply effect_pid_other;[exact E8|exact B7|intros z[EQ _];assert(NE:pid_b q<>ret_a q)by(separated H 1%nat 6%nat);exact(NE EQ)]. }
 destruct(update_post true _ _ _ _ B8(run_update_b q m d))as[VB[B9 E9]].
 pose proof(store_effect _ _ _ _ _ _(run_store_b q m d))as E10;cbn[size_chunk]in E10.
 constructor;try assumption;try(eapply copy_effect;first[exact(run_before_a q m d)|exact(run_before_b q m d)|exact(run_hist_a q m d)|exact(run_hist_b q m d)|exact(run_word_a q m d)|exact(run_word_b q m d)|exact(run_fields_a q m d)|exact(run_fields_b q m d)]);try(eapply reset_effect;first[exact RA|exact RB]).
Qed.

Definition nodes(q:Layout)(m:mem)(d:Driver q m):list mem:=[m;run_m1 q m d;run_m2 q m d;run_m3 q m d;run_m4 q m d;run_m5 q m d;run_m6 q m d;run_m7 q m d;run_m8 q m d;run_m9 q m d;run_m10 q m d;run_m11 q m d;run_m12 q m d;run_m13 q m d;run_final q m d].
Definition zones(q:Layout):list Zone:=[Region(before_a q)0 112;Region(before_b q)0 112;Region(pid_a q)12 16;Region(pid_b q)12 16;Region(hist_a q)0 8;Region(hist_b q)0 8;PidZone(pid_a q);Region(ret_a q)0 4;PidZone(pid_b q);Region(ret_b q)0 4;Region(word_a q)0 4;Region(word_b q)0 4;Region(fields_a q)0 92;Region(fields_b q)0 92].
Fixpoint union(ws:list Zone):Zone:=match ws with []=>fun _ _=>False|w::rest=>fun b z=>w b z\/union rest b z end.
Definition node(q:Layout)(m:mem)(d:Driver q m)(i:nat):mem:=nth i(nodes q m d)m.
Definition tail(q:Layout)(i:nat):Zone:=union(skipn i(zones q)).
Lemma tails:forall m q(d:Driver q m),Facts m q d->forall i,(i<=14)%nat->Effect(node q m d i)(run_final q m d)(tail q i).
Proof. intros m q d FCTS i I;destruct FCTS as[E01 E02 E03 E04 E05 E06 E07 E08 E09 E10 E11 E12 E13 E14 A2 A3 A4 A6 B8 A7 B9 VA VB].
 let rec follow:=first[apply effect_refl|lazymatch goal with|-Effect ?a ?b _=>match goal with E:Effect a ?next _|-_=>eapply effect_trans;[exact E|follow]end end]in
 do 15(destruct i as[|i];[cbn[node nodes tail zones skipn nth union];follow|]);lia.
Qed.
Lemma all_ranges:forall m q,Admissible m q->forall d:Driver q m,Facts m q d->forall i,(i<=14)%nat->Ranges(node q m d i)q.
Proof. intros m q H d FCTS i I;destruct FCTS as[E01 E02 E03 E04 E05 E06 E07 E08 E09 E10 E11 E12 E13 E14 A2 A3 A4 A6 B8 A7 B9 VA VB].
 let rec follow:=first[exact(initial_ranges m q H)|lazymatch goal with|-Ranges ?mf q=>match goal with E:Effect ?ma mf _|-_=>eapply effect_ranges;[exact E|follow]end end]in
 do 15(destruct i as[|i];[cbn[node nodes nth];follow|]);lia.
Qed.

Lemma between:forall m q(d:Driver q m),Facts m q d->forall i j,(i<=j<=14)%nat->
 Effect(node q m d i)(node q m d j)(union(firstn(j-i)(skipn i(zones q)))).
Proof. intros m q d FCTS i j IJ;destruct FCTS as[E01 E02 E03 E04 E05 E06 E07 E08 E09 E10 E11 E12 E13 E14 A2 A3 A4 A6 B8 A7 B9 VA VB].
 let rec follow:=first[apply effect_refl|lazymatch goal with|-Effect ?a ?b _=>match goal with E:Effect a ?next _|-_=>eapply effect_trans;[exact E|follow]end end]in
 do 15(destruct i as[|i];[
 do 15(destruct j as[|j];[try lia;cbn[node nodes zones firstn skipn nth union Nat.sub];follow|]);lia|]);lia.
Qed.
