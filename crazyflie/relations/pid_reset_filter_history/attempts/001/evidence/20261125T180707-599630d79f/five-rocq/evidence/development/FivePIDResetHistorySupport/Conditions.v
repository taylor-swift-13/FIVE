From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Csem Smallstep.
From FiveShared.verification Require Import Obligations.
Require FivePIDResetSupport.Call FivePIDResetTermination.Proof FivePIDFilteredAttempt001.Proof FivePIDFilteredSupport.PidTrChain FivePIDTermination.Proof.
From FivePIDResetHistory Require Import Spec.
From FivePIDResetHistorySupport Require Import Contract Memory Numerics Effects Execution Witness.
Import ListNotations.
Local Open Scope Z_scope.
Local Arguments initial_writable {m q} _ b n _.
Lemma safety:Spec.Safety.
Proof. intros m q H d;pose proof(analyze m q H d)as FCTS.
 unfold Safe;split.
 - apply FivePIDResetSupport.Call.reset_no_error;exists(pid_a q),p8,Float32.zero;split;[reflexivity|apply range_reset_memory;exact(initial_writable(fact_a2 _ _ _ FCTS)(pid_a q)112 ltac:(cbn[buffers In];auto 20))].
 - split.
 + apply FivePIDResetSupport.Call.reset_no_error;exists(pid_b q),p8,Float32.zero;split;[reflexivity|apply range_reset_memory;exact(initial_writable(fact_a3 _ _ _ FCTS)(pid_b q)112 ltac:(cbn[buffers In];auto 20))].
 + split;apply FivePIDFilteredAttempt001.Proof.no_error_proved.
 * exists(pid_a q),p8,(initial false),Float32.zero;split;[reflexivity|split;[exact(proj1(initial_objects _ _ (fact_a6 _ _ _ FCTS)))|apply initial_fdomain]].
 * exists(pid_b q),p8,(initial true),Float32.zero;split;[reflexivity|split;[exact(fact_b8 _ _ _ FCTS)|apply initial_fdomain]]. Qed.
Lemma runtime_source_control:Spec.RuntimeSourceControl.
Proof. intros m q H d;pose proof(analyze m q H d)as FCTS;split;apply FivePIDFilteredSupport.PidTrChain.runtime_source_control.
 - exists(pid_a q),p8,(initial false),Float32.zero;split;[reflexivity|split;[exact(proj1(initial_objects _ _ (fact_a6 _ _ _ FCTS)))|apply initial_fdomain]].
 - exists(pid_b q),p8,(initial true),Float32.zero;split;[reflexivity|split;[exact(fact_b8 _ _ _ FCTS)|apply initial_fdomain]]. Qed.
Lemma termination:Spec.Termination.
Proof. intros;split;[apply FivePIDResetTermination.Proof.termination_proved|apply FivePIDTermination.Proof.termination_proved]. Qed.
Lemma copy_checks:Spec.CopyChecks.
Proof. intros m q H d;pose proof(analyze m q H d)as FCTS.
 assert(RS:forall i,(i<=14)%nat->Ranges(node q m d i)q)by(intros;eapply all_ranges;eauto).
 unfold CopyPositions;refine(conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (conj _ (_)))))))).
 - eapply ranges_copy_pre with(q:=q)(nd:=112)(ns:=112);[exact(RS 0%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 2%nat 0%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=112)(ns:=112);[exact(RS 1%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 3%nat 1%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=8)(ns:=112);[exact(RS 4%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 4%nat 0%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=8)(ns:=112);[exact(RS 5%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 5%nat 1%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=4)(ns:=4);[exact(RS 10%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 8%nat 6%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=4)(ns:=4);[exact(RS 11%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 9%nat 7%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=92)(ns:=112);[exact(RS 12%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 10%nat 0%nat|lia|lia|lia|lia].
 - eapply ranges_copy_pre with(q:=q)(nd:=92)(ns:=112);[exact(RS 13%nat ltac:(lia))|cbn[buffers In];auto 20|cbn[buffers In];auto 20|separated H 11%nat 1%nat|lia|lia|lia|lia].

Qed.
Lemma harness_bounds:Spec.HarnessBounds.
Proof. intros m q H d;pose proof(analyze m q H d)as FCTS;split.
 - intros mm IN b n BN;cbn[Spec.memories In]in IN;repeat destruct IN as[<-|IN];try contradiction;
 first[exact(all_ranges m q H d FCTS 0%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 1%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 2%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 3%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 4%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 5%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 6%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 7%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 8%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 9%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 10%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 11%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 12%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 13%nat ltac:(lia)b n BN)|exact(all_ranges m q H d FCTS 14%nat ltac:(lia)b n BN)].
 - split;[intros j J;apply Ptrofs.unsigned_repr;change(0<=j<=18446744073709551615);lia|split;intros;lia]. Qed.
Print Assumptions safety.
Print Assumptions runtime_source_control.
Print Assumptions copy_checks.
Print Assumptions harness_bounds.
