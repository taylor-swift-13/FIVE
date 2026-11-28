From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem.
From PprzTrigRelationSupport Require Import PlainEntry.
From PidTotalTiltSupport Require Import AttitudeInitialMemory AttitudeTrig AttitudeEntry AttitudeRotate.
From StabWarmSupport Require Import WarmMemory EntryTotal.
From StabCbmcAttempt001 Require Import ObserverExpressions RecheckArithmetic ByteCopy ObservationLoads AssertionTruth HarnessPrefix.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.
Definition assertion_memory(n:nat)(m1 m2 mc:mem):mem:=match n with 1%nat|2%nat|3%nat|4%nat|5%nat|6%nat|7%nat=>m1|8%nat=>m2|_=>mc end.
Lemma observation_observer_freeable e m bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->ObserverFreeable e m.
Proof.
 intros O;unfold ObserverFreeable;eapply observation_free_exists;
 [exact(observation_freeable _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|exact(observation_env_valid _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|exact(observation_env_separated _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)].
Qed.
Lemma observation_original_lookup_true e m bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->CsemAssertionTrue 7 e m.
Proof.
 intros O.
 pose proof(observation_environment _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)as ENV;subst e.
 destruct(harness_lookups bx b_y bs bo ba bw br br1)as[EX[EY[EI[EO[EA[EW[ER[ER1[ES[ESIN ECOS]]]]]]]]]].
 destruct actual_sine_target as[bsin[SS SF]];destruct actual_cosine_target as[bcos[CS CF]].
 set(lookup:=fun n=>Int.repr(nth(Z.to_nat n)attitude_table_values 0)).
 assert(TABLE:forall n,0<=n<6434->Mem.load Mint16signed m tb(2*n)=Some(Vint(lookup n)))by(intros;apply(observation_table _ _ _ _ _ _ _ _ _ _ _ _ _ _ O);assumption).
 assert(L0:lookup 0=Int.zero).
 { pose proof(TABLE 0 ltac:(lia))as L;change(Mem.load Mint16signed m tb 0=Some(Vint(lookup 0)))in L;rewrite(observation_sin0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)in L;congruence. }
 assert(LE:lookup 6433=Int.repr 16383).
 { pose proof(TABLE 6433 ltac:(lia))as L;change(Mem.load Mint16signed m tb 12866=Some(Vint(lookup 6433)))in L;rewrite(observation_cos0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)in L;congruence. }
 eapply original_assertion_7_true;[exact ESIN|exact ECOS|exact(observation_table_symbol _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)|exact SS|exact SF|exact CS|exact CF|exact TABLE|exact L0|exact LE].
Qed.
Theorem packet_all_original_assertions e m0 m1 m7 mr m2 mc bo bs ba bw br br1 bx b_y sb tb x y:
 TwoCallPacket e m0 m1 m7 mr m2 mc bo bs ba bw br br1 bx b_y sb tb x y->forall n,
 (1<=n<=9)%nat->CsemAssertionTrue n e(assertion_memory n m1 m2 mc)/\ObserverFreeable e(assertion_memory n m1 m2 mc).
Proof.
 intros PACK.
 pose proof(two_first_packet _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ PACK)as FIRST.
 pose proof(first_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST)as O1.
 pose proof(two_second_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ PACK)as O2.
 pose proof(two_copied_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ PACK)as OC.
 pose proof(first_initial_resources _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST)as R.
 pose proof(resources_ready _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as READY.
 pose proof(ready_x_bound _ _ _ _ _ _ _ READY)as BX;pose proof(ready_y_bound _ _ _ _ _ _ _ READY)as BY.
 pose proof(observation_environment _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)as ENV.
 assert(LOOK:e!H._output=Some(bo,eu_ty)/\e!H._actual=Some(ba,eu_ty)/\e!H._words=Some(bw,tarray tuint 3)/\e!H._x=Some(bx,tint)/\e!H._y=Some(b_y,tint)/\e!H._state=None).
 { rewrite ENV;repeat split;reflexivity. }
 destruct LOOK as[EO[EA[EW[EX[EY ES]]]]].
 destruct(original_symbolic_output_loads m1 bo x y(first_output_bytes _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST))as[PH[TH PS]].
 assert(T1:CsemAssertionTrue 1 e m1)by(eapply original_assertion_1_true;eauto;exact(observation_y _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)).
 assert(T2:CsemAssertionTrue 2 e m1)by(eapply original_assertion_2_true;eauto;exact(observation_x _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)).
 assert(T3:CsemAssertionTrue 3 e m1)by(eapply original_assertion_3_true;eauto).
 assert(T4:CsemAssertionTrue 4 e m1)by(eapply original_assertion_4_true;eauto).
 assert(T5:CsemAssertionTrue 5 e m1)by(eapply original_assertion_5_true;eauto).
 assert(T6:CsemAssertionTrue 6 e m1)by(eapply original_assertion_6_true;[exact ES|exact(observation_state_symbol _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)|exact(observation_status _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)|exact(observation_yaw _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)]).
 assert(T7:CsemAssertionTrue 7 e m1)by(eapply observation_original_lookup_true;exact O1).
 pose proof(two_second_bytes _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ PACK)as ACTUAL.
 rewrite <-original_concrete_output_bytes in ACTUAL.
 destruct(original_symbolic_output_loads m2 ba 2858 2858 ACTUAL)as[APH[ATH APS]].
 destruct original_concrete_witness as[RP RT];rewrite RP in APH;rewrite RT in ATH.
 assert(T8:CsemAssertionTrue 8 e m2)by(eapply original_assertion_8_true;eauto).
 pose proof(two_memcpy_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ PACK)as COPY.
 assert(T9:CsemAssertionTrue 9 e mc)by(eapply original_assertion_9_true;[exact EW|exact(copy_destination_bytes _ _ _ _ _ COPY)]).
 assert(F1:ObserverFreeable e m1)by(eapply observation_observer_freeable;exact O1).
 assert(F2:ObserverFreeable e m2)by(eapply observation_observer_freeable;exact O2).
 assert(FC:ObserverFreeable e mc)by(eapply observation_observer_freeable;exact OC).
 intros n N;destruct n as[|[|[|[|[|[|[|[|[|[|n]]]]]]]]]];cbn[assertion_memory]in *;try lia;auto.
Qed.
Print Assumptions packet_all_original_assertions.
