From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Events Globalenvs Ctypes Csyntax Csem Cstrategy Smallstep.
From FiveGuidanceEntry Require Import BigstepSupport.
From PprzTrigRelationSupport Require Import PlainCore Total PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTotalTiltSupport Require Import AttitudeEntry AttitudeRotate.
From StabWarmSupport Require Import WarmMemory EntryTotal.
From StabCbmcAttempt001 Require Import ByteCopy ObserverExpressions BoolTree LookupAssertion HarnessCopies ObservationLoads HarnessPrefix.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.

(** Only initialized resources and actual original semantic operations occur
    in this scope. Output values, assertion truth, cache preservation, frames,
    and termination are conclusions of the bridge below. *)
Record RawHarnessPrefix(e:env)(m0 m1 m7 mr m2 mcopy:mem)(bo bs ba bw br br1 bx b_y sb tb:block)(x y:Z):Prop:={
 raw_initial_resources:HarnessResources e m0 bo bs ba bw br br1 bx b_y sb tb x y;
 raw_first_component:exists v mh t,
  star Csem.step X.ge(X.entry[Vptr br Ptrofs.zero;Vptr bs Ptrofs.zero]m0)t(Returnstate v Kstop mh)/\
  assign_loc X.ge eu_ty mh bo Ptrofs.zero Full(Vptr br Ptrofs.zero)E0 m1(Vptr br Ptrofs.zero);
 raw_lookup_component:exists v t,star Csem.step X.ge
  (ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m1)t(Returnstate v Kstop m7);
 raw_reset_component:exists mx,Mem.store Mint32 m7 bs 8(Vint(Int.repr 2858))=Some mx/\Mem.store Mint32 mx bs 12(Vint(Int.repr 2858))=Some mr;
 raw_second_component:exists v mh t,
  star Csem.step X.ge(X.entry[Vptr br1 Ptrofs.zero;Vptr bs Ptrofs.zero]mr)t(Returnstate v Kstop mh)/\
  assign_loc X.ge eu_ty mh ba Ptrofs.zero Full(Vptr br1 Ptrofs.zero)E0 m2(Vptr br1 Ptrofs.zero);
 raw_memcpy_component:exists t v,extcall_memcpy_sem 12 1(Genv.to_senv(Csem.genv_genv X.ge))
  [Vptr bw Ptrofs.zero;Vptr ba Ptrofs.zero]m2 t v mcopy
}.
Lemma raw_euler_copy m src dst bytes mf:
 Mem.loadbytes m src 0 12=Some bytes->
 assign_loc X.ge eu_ty m dst Ptrofs.zero Full(Vptr src Ptrofs.zero)E0 mf(Vptr src Ptrofs.zero)->
 EulerCopy m src dst bytes mf.
Proof.
 intros LOAD COPY.
 assert(STORE:Mem.storebytes m dst 0 bytes=Some mf).
 { inversion COPY;subst;try discriminate.
   match goal with L:Mem.loadbytes _ _ _ _=Some ?bs,S:Mem.storebytes _ _ _ ?bs=Some _|-_=>
    change(Mem.loadbytes m src 0 12=Some bs)in L;rewrite LOAD in L;injection L as EQ;subst bs;
    change(Mem.storebytes m dst 0 bytes=Some mf)in S;exact S end. }
 pose proof(Mem.loadbytes_length _ _ _ _ _ LOAD)as LEN.
 constructor.
 - exact STORE.
 - exact COPY.
 - pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ STORE)as B;rewrite LEN in B;exact B.
 - eapply access_storebytes;exact STORE.
 - eapply Mem.storebytes_unchanged_on;[exact STORE|].
   intros ofs B [D|[L|U]];try contradiction;rewrite LEN in B;cbn in B;lia.
Qed.
Lemma raw_memcpy_observation m src dst mf t v:
 src<>dst->Mem.loadbytes m src 0 12=Some witness_bytes->Mem.range_perm m dst 0 12 Cur Writable->
 extcall_memcpy_sem 12 1(Genv.to_senv(Csem.genv_genv X.ge))[Vptr dst Ptrofs.zero;Vptr src Ptrofs.zero]m t v mf->
 ByteCopyObservation X.ge m src dst mf.
Proof.
 intros NE LOAD WRITE EXT.
 destruct(byte_copy_observation X.ge m src dst NE LOAD WRITE)as[mc OBS].
 inversion EXT;subst.
 match goal with L:Mem.loadbytes _ _ _ _=Some ?bs,S:Mem.storebytes _ _ _ ?bs=Some _|-_=>
  change(Mem.loadbytes m src 0 12=Some bs)in L;rewrite LOAD in L;injection L as EQ;subst bs;
  change(Mem.storebytes m dst 0 witness_bytes=Some mf)in S;
  rewrite(copy_store_prefix _ _ _ _ _ OBS)in S;injection S as EQ;subst mc;exact OBS end.
Qed.
Lemma raw_first_packet e m0 mh m1 bo bs ba bw br br1 bx b_y sb tb x y v t:
 HarnessResources e m0 bo bs ba bw br br1 bx b_y sb tb x y->
 star Csem.step X.ge(X.entry[Vptr br Ptrofs.zero;Vptr bs Ptrofs.zero]m0)t(Returnstate v Kstop mh)->
 assign_loc X.ge eu_ty mh bo Ptrofs.zero Full(Vptr br Ptrofs.zero)E0 m1(Vptr br Ptrofs.zero)->
 FirstCallPacket e m0 m1 bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros R RUN ASSIGN.
 pose proof(resources_ready _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as READY.
 pose proof(resources_distinct _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as ND.
 pose proof(resources_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as O0.
 pose proof(ready_input_values _ _ _ _ _ _ _ READY)as I0.
 pose proof(original_warm_call_total _ _ _ _ _ _ _ READY)as TC.
 destruct(warm_call_all_returns _ _ _ _ _ _ _ _ TC RUN)as[EQ[BYTES[ACCESS FRAME]]];subst v.
 assert(OR:HarnessObservation e mh bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=br);[exact O0|cbn;tauto|exact ACCESS|exact FRAME]. }
 assert(IR:InputValues mh bs x y).
 { eapply input_values_operation with(out:=br);[exact I0|eapply output_not_input;[exact ND|cbn;tauto]|exact FRAME]. }
 pose proof(raw_euler_copy _ _ _ _ _ BYTES ASSIGN)as COPY.
 pose proof(outside_frame _ _ _(euler_copy_frame _ _ _ _ _ COPY))as CF.
 assert(O1:HarnessObservation e m1 bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=bo);[exact OR|cbn;tauto|exact(euler_copy_access _ _ _ _ _ COPY)|exact CF]. }
 assert(I1:InputValues m1 bs x y).
 { eapply input_values_operation with(out:=bo);[exact IR|eapply output_not_input;[exact ND|cbn;tauto]|exact CF]. }
 constructor;try assumption.
 - exists mh,t;auto.
 - exact(euler_copy_bytes _ _ _ _ _ COPY).
Qed.
Lemma raw_lookup_result e m mf bo bs ba bw br br1 bx b_y sb tb x y v t:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->
 star Csem.step X.ge(ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m)t(Returnstate v Kstop mf)->
 v=Vint Int.one/\Mem.unchanged_on(fun b _=>Mem.valid_block m b)m mf.
Proof.
 intros O RUN.
 destruct actual_sine_target as[bsin[SS SF]]. destruct actual_cosine_target as[bcos[CS CF]].
 set(lookup:=fun n=>Int.repr(nth(Z.to_nat n)attitude_table_values 0)).
 assert(TABLE:forall n,0<=n<6434->Mem.load Mint16signed m tb(2*n)=Some(Vint(lookup n))).
 { intros n B;apply(observation_table _ _ _ _ _ _ _ _ _ _ _ _ _ _ O);exact B. }
 assert(L0:lookup 0=Int.zero).
 { pose proof(TABLE 0 ltac:(lia))as L;change(Mem.load Mint16signed m tb 0=Some(Vint(lookup 0)))in L;rewrite(observation_sin0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)in L;congruence. }
 assert(LE:lookup 6433=Int.repr 16383).
 { pose proof(TABLE 6433 ltac:(lia))as L;change(Mem.load Mint16signed m tb 12866=Some(Vint(lookup 6433)))in L;rewrite(observation_cos0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)in L;congruence. }
 assert(T:Total.total X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)
 (ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m)).
 { apply(original_lookup_assertion_total X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)H.f_main empty_env m(Kreturn Kstop)tb bsin bcos lookup).
   - reflexivity.
   - reflexivity.
   - exact(observation_table_symbol _ _ _ _ _ _ _ _ _ _ _ _ _ _ O).
   - exact SS.
   - exact SF.
   - exact CS.
   - exact CF.
   - exact TABLE.
   - exact L0.
   - exact LE.
   - intros mx FRAME;eapply return_value_total with(res:=Vint Int.one)(mf:=mx);[reflexivity|reflexivity|]. constructor;auto. }
 exact(Total.total_result X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)_ v mf t T RUN).
Qed.

Theorem raw_harness_prefix_packet e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y:
 RawHarnessPrefix e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y->
 OriginalHarnessPrefix e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros RAW;destruct RAW as[R FIRST LOOKUP RESET SECOND MEM].
 destruct FIRST as[v1[mh1[t1[PATH1 ASSIGN1]]]].
 assert(FP:FirstCallPacket e m0 m1 bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply raw_first_packet;eauto. }
 pose proof(first_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FP)as O1.
 pose proof(first_input_values _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FP)as I1.
 pose proof(resources_distinct _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as ND.
 destruct LOOKUP as[v7[t7 LOOKUP]].
 destruct(raw_lookup_result e m1 m7 bo bs ba bw br br1 bx b_y sb tb x y v7 t7 O1 LOOKUP)as[EQ7 LF].
 assert(O7:HarnessObservation e m7 bo bs ba bw br br1 bx b_y sb tb x y)by(eapply observation_old_frame;eauto).
 assert(I7:InputValues m7 bs x y)by(eapply input_old_frame;eauto).
 destruct RESET as[mx[SX SY]].
 destruct(reset_input_exists m7 bs x y I7(observation_input_range _ _ _ _ _ _ _ _ _ _ _ _ _ _ O7))as[mx'[mr'[SX'[SY'[IR[AR FR]]]]]].
 rewrite SX in SX';injection SX' as EQ;subst mx'.
 rewrite SY in SY';injection SY' as EQ;subst mr'.
 assert(OR:HarnessObservation e mr bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=bs);[exact O7|cbn;tauto|exact AR|exact FR]. }
 destruct(observation_outputs_writable _ _ _ _ _ _ _ _ _ _ _ _ _ _ OR)as[_[_[_[_ WR]]]].
 assert(READY:warm_ready mr br1 bs sb tb 2858 2858).
 { eapply observation_ready;[exact OR|exact IR|eapply second_return_nodup;exact ND|exact WR|lia|lia]. }
 pose proof(original_warm_call_total _ _ _ _ _ _ _ READY)as TC.
 destruct SECOND as[v2[mh2[t2[PATH2 ASSIGN2]]]].
 destruct(warm_call_all_returns mr br1 bs 2858 2858 v2 mh2 t2 TC PATH2)as[EQ2[BYTES[ACCESS FRAME]]];subst v2.
 assert(OH:HarnessObservation e mh2 bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=br1);[exact OR|cbn;tauto|exact ACCESS|exact FRAME]. }
 pose proof(raw_euler_copy _ _ _ _ _ BYTES ASSIGN2)as COPY.
 pose proof(outside_frame _ _ _(euler_copy_frame _ _ _ _ _ COPY))as CF.
 assert(O2:HarnessObservation e m2 bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=ba);[exact OH|cbn;tauto|exact(euler_copy_access _ _ _ _ _ COPY)|exact CF]. }
 assert(B2:Mem.loadbytes m2 ba 0 12=Some witness_bytes).
 { rewrite <-original_concrete_output_bytes;exact(euler_copy_bytes _ _ _ _ _ COPY). }
 destruct(observation_outputs_writable _ _ _ _ _ _ _ _ _ _ _ _ _ _ O2)as[_[_[WW _]]].
 destruct(harness_copy_separation _ _ _ _ _ _ _ _ _ _ ND)as[_[_ NBW]].
 destruct MEM as[tm[vm EXT]].
 pose proof(raw_memcpy_observation m2 ba bw mcopy tm vm NBW B2 WW EXT)as MEMCPY.
 assert(OC:HarnessObservation e mcopy bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=bw);[exact O2|cbn;tauto| |].
   - eapply access_storebytes;exact(copy_store_prefix _ _ _ _ _ MEMCPY).
   - eapply outside_frame;exact(copy_frame _ _ _ _ _ MEMCPY). }
 assert(TWO:TwoCallPacket e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y).
 { constructor;try assumption.
   - exists mx;auto.
   - exists mh2,t2;auto. }
 constructor;[exact TWO|exists t7;subst v7;exact LOOKUP].
Qed.
Theorem raw_harness_prefix_inhabited x y:
 -2858<=x<=2858->-2858<=y<=2858->
 exists e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb,
 RawHarnessPrefix e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros BX BY.
 destruct(original_harness_prefix_inhabited x y BX BY)as[e[m0[m1[m7[mr[m2[mcopy[bo[bs[ba[bw[br[br1[bx[b_y[sb[tb PREFIX]]]]]]]]]]]]]]]]].
 destruct PREFIX as[TWO LOOKUP].
 destruct TWO as[FIRST FRAME RESET OR READY TC CALL2 O2 B2 MEMCPY OC].
 destruct FIRST as[R TC1 CALL1 O1 I1 B1].
 exists e,m0,m1,m7,mr,m2,mcopy,bo,bs,ba,bw,br,br1,bx,b_y,sb,tb;constructor.
 - exact R.
 - destruct CALL1 as[mh[t[PATH[BYTES COPY]]]];exists Vundef,mh,t;split;[exact PATH|exact(euler_copy_assign _ _ _ _ _ COPY)].
 - destruct LOOKUP as[t LOOKUP];exists(Vint Int.one),t;exact LOOKUP.
 - exact RESET.
 - destruct CALL2 as[mh[t[PATH[BYTES COPY]]]];exists Vundef,mh,t;split;[exact PATH|exact(euler_copy_assign _ _ _ _ _ COPY)].
 - exists E0,Vundef;exact(copy_external_call _ _ _ _ _ MEMCPY).
Qed.
Print Assumptions raw_harness_prefix_packet.
Print Assumptions raw_harness_prefix_inhabited.
