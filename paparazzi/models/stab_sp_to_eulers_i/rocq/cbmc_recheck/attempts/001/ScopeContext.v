From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From StabWarmSupport Require Import WarmMemory.
From StabCbmcAttempt001 Require Import ObserverExpressions RawHarnessPrefix HarnessPrefix AssertionTruth PacketAssertions RecheckArithmetic ByteCopy FullMathGuards FullObservations HarnessMath.
From StabCbmcProblem Require Import Spec.
Import ListNotations.
Open Scope Z_scope.
Local Opaque E.ge S.prog.
Lemma scope_prefix h:OriginalHarnessPrefix(scope_e h)(scope_m0 h)(scope_m1 h)(scope_m7 h)(scope_mr h)(scope_m2 h)(scope_mc h)
 (scope_bo h)(scope_bs h)(scope_ba h)(scope_bw h)(scope_br h)(scope_br1 h)(scope_bx h)(scope_by h)(scope_sb h)(scope_tb h)(scope_x h)(scope_y h).
Proof. apply raw_harness_prefix_packet;exact(scope_raw h). Qed.
Lemma scope_packet h:TwoCallPacket(scope_e h)(scope_m0 h)(scope_m1 h)(scope_m7 h)(scope_mr h)(scope_m2 h)(scope_mc h)
 (scope_bo h)(scope_bs h)(scope_ba h)(scope_bw h)(scope_br h)(scope_br1 h)(scope_bx h)(scope_by h)(scope_sb h)(scope_tb h)(scope_x h)(scope_y h).
Proof. destruct(scope_prefix h);assumption. Qed.
Lemma scope_resources h:HarnessResources(scope_e h)(scope_m0 h)(scope_bo h)(scope_bs h)(scope_ba h)(scope_bw h)(scope_br h)(scope_br1 h)(scope_bx h)(scope_by h)(scope_sb h)(scope_tb h)(scope_x h)(scope_y h).
Proof. eapply first_initial_resources;eapply two_first_packet;apply scope_packet. Qed.
Lemma scope_first_ready h:warm_ready(scope_m0 h)(scope_br h)(scope_bs h)(scope_sb h)(scope_tb h)(scope_x h)(scope_y h).
Proof. eapply resources_ready;apply scope_resources. Qed.
Lemma scope_second_ready h:warm_ready(scope_mr h)(scope_br1 h)(scope_bs h)(scope_sb h)(scope_tb h)2858 2858.
Proof. eapply two_second_ready;apply scope_packet. Qed.
Lemma scope_first_pre h:warm_precondition[Vptr(scope_br h)Ptrofs.zero;Vptr(scope_bs h)Ptrofs.zero](scope_m0 h).
Proof. exists(scope_br h),(scope_bs h),(scope_sb h),(scope_tb h),(scope_x h),(scope_y h);split;[reflexivity|apply scope_first_ready]. Qed.
Lemma scope_second_pre h:warm_precondition[Vptr(scope_br1 h)Ptrofs.zero;Vptr(scope_bs h)Ptrofs.zero](scope_mr h).
Proof. exists(scope_br1 h),(scope_bs h),(scope_sb h),(scope_tb h),2858,2858;split;[reflexivity|apply scope_second_ready]. Qed.
Lemma scope_observation h origin:HarnessObservation(scope_e h)(source_base h origin)(scope_bo h)(scope_bs h)(scope_ba h)(scope_bw h)(scope_br h)(scope_br1 h)(scope_bx h)(scope_by h)(scope_sb h)(scope_tb h)(scope_x h)(scope_y h).
Proof.
 destruct origin;cbn[source_base].
 - apply resources_observation;apply scope_resources.
 - eapply two_reset_observation;apply scope_packet.
 - eapply first_observation;eapply two_first_packet;apply scope_packet.
Qed.
Theorem original_scope_inhabited x y:command_bound x->command_bound y->exists h:OriginalScope,scope_x h=x/\scope_y h=y.
Proof.
 intros BX BY;destruct(raw_harness_prefix_inhabited x y BX BY)as[e[m0[m1[m7[mr[m2[mc[bo[bs[ba[bw[br[br1[bx[byloc[sb[tb RAW]]]]]]]]]]]]]]]]].
 exists{|scope_e:=e;scope_m0:=m0;scope_m1:=m1;scope_m7:=m7;scope_mr:=mr;scope_m2:=m2;scope_mc:=mc;scope_bo:=bo;scope_bs:=bs;scope_ba:=ba;scope_bw:=bw;scope_br:=br;scope_br1:=br1;scope_bx:=bx;scope_by:=byloc;scope_sb:=sb;scope_tb:=tb;scope_x:=x;scope_y:=y;scope_raw:=RAW|};split;reflexivity.
Qed.
Theorem original_assertion_goal n:(1<=n<=9)%nat->AssertionGoal n.
Proof.
 intros N h;destruct(packet_all_original_assertions _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _(scope_packet h)n N)as[TRUTH FREE].
 split;[eapply assertion_observer_exists|intros t v mf PATH;eapply assertion_observer_all_returns];eauto.
Qed.
Lemma scope_memcpy_safety h:MemcpySafety12(scope_m2 h)(scope_ba h)(scope_bw h).
Proof. eapply copy_guard_receipt;eapply two_memcpy_observation;apply scope_packet. Qed.
Theorem original_memcpy_goal slot:(1<=slot<=9)%nat->MemcpyGoal slot.
Proof.
 intros N h;destruct(scope_memcpy_safety h)as[A B C D F G H I J].
 destruct slot as[|[|[|[|[|[|[|[|[|[|slot]]]]]]]]]];cbn[MemcpyComponent]in *;try lia;assumption.
Qed.
Lemma scope_original_assertion_math n h k mf residual:
 n=1%nat\/n=2%nat->expression_prefix E.ge H.f_main k(scope_e h)(scope_m1 h)(original_assertion_expr n)mf residual->full_math_guarded E.ge(scope_e h)mf residual.
Proof.
 intros N PATH;pose proof(scope_observation h LookupArgument)as O.
 pose proof(observation_environment _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)as ENV.
 pose proof(scope_first_ready h)as READY.
 destruct N as[N|N];subst n.
 - eapply original_main_overflow_prefix with(b:=scope_by h)(z:=scope_y h);[left;split;[reflexivity|rewrite ENV;reflexivity]|exact(observation_y _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|exact(ready_y_bound _ _ _ _ _ _ _ READY)|exact PATH].
 - eapply original_main_overflow_prefix with(b:=scope_bx h)(z:=scope_x h);[right;split;[reflexivity|rewrite ENV;reflexivity]|exact(observation_x _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|exact(ready_x_bound _ _ _ _ _ _ _ READY)|exact PATH].
Qed.
Theorem original_main_binary_goal n:(n=1%nat\/n=2%nat)->MainOverflowGoal n false.
Proof.
 intros N h k mf residual PATH v w OCC;eapply full_current_binary_guard;[eapply scope_original_assertion_math;eauto|exact OCC].
Qed.
Theorem original_main_unary_goal:MainOverflowGoal 2 true.
Proof.
 intros h k mf residual PATH v OCC;eapply full_current_unary_guard;[eapply scope_original_assertion_math;[right;reflexivity|exact PATH]|exact OCC].
Qed.
Print Assumptions original_scope_inhabited.
Print Assumptions original_assertion_goal.
Print Assumptions original_memcpy_goal.
Print Assumptions original_main_binary_goal.
