From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib AST Integers Values Memory Globalenvs Ctypes Csyntax Csem Maps.
Require PidTiltAttitude.Source PidTiltAttitude.Execution.
From PidTotalTiltSupport Require Export AttitudeInitialMemory.
Import ListNotations.
Open Scope Z_scope.
Module S := PidTiltAttitude.Source.
Module E := PidTiltAttitude.Execution.
Definition attitude_table_values := AttitudeInitialMemory.attitude_table_values.
Local Opaque S.prog S.v_pprz_trig_int AttitudeInitialMemory.attitude_table_values.
Definition attitude_writes (bs sb:block)(x y:Z) : list memory_write :=
 [(Mint8unsigned,sb,436,Vint(Int.repr 2));
  (Mint32,sb,464,Vint Int.zero);
  (Mint32,bs,0,Vint(Int.repr 2));
  (Mint32,bs,4,Vint Int.zero);
  (Mint32,bs,8,Vint(Int.repr x));
  (Mint32,bs,12,Vint(Int.repr y));
  (Mint32,bs,16,Vint Int.zero)].
Definition outside_written_bytes (bs sb b:block)(o:Z) : Prop :=
 ~(b=bs /\ 0<=o<20) /\
 ~(b=sb /\ (436<=o<437 \/ 464<=o<468)).

Lemma access_from_range m c b lo hi o :
 Mem.range_perm m b lo hi Cur Writable ->
 lo<=o -> o+size_chunk c<=hi -> (align_chunk c|o) ->
 Mem.valid_access m c b o Writable.
Proof. intros H Hl Hu D. split;[intros i HI;apply H;lia|exact D]. Qed.

Lemma attitude_writes_access m bs sb x y :
 Mem.range_perm m sb 0 656 Cur Writable ->
 Mem.range_perm m bs 0 36 Cur Writable ->
 Forall (write_access m)(attitude_writes bs sb x y).
Proof.
 intros HS HP. apply Forall_forall;intros w HW.
 cbn [attitude_writes] in HW.
 destruct HW as[H|[H|[H|[H|[H|[H|[H|[]]]]]]]];subst w.
 all:unfold write_access;cbn [write_chunk write_block write_offset].
 all:eapply access_from_range;[first[exact HS|exact HP]|lia|cbn;lia|].
 all:cbn;try(exists 436;lia);try(exists 116;lia);try(exists 0;lia);
   try(exists 1;lia);try(exists 2;lia);try(exists 3;lia);try(exists 4;lia).
Qed.

Lemma attitude_writes_loads m m' bs sb x y :
 apply_writes(attitude_writes bs sb x y)m=Some m' ->
 Mem.load Mint8unsigned m' sb 436=Some(Vint(Int.repr 2)) /\
 Mem.load Mint32 m' sb 464=Some(Vint Int.zero) /\
 Mem.load Mint32 m' bs 0=Some(Vint(Int.repr 2)) /\
 Mem.load Mint32 m' bs 4=Some(Vint Int.zero) /\
 Mem.load Mint32 m' bs 8=Some(Vint(Int.repr x)) /\
 Mem.load Mint32 m' bs 12=Some(Vint(Int.repr y)) /\
 Mem.load Mint32 m' bs 16=Some(Vint Int.zero).
Proof.
 intros H. repeat split.
 - change(Mem.load Mint8unsigned m' sb 436=Some(Val.load_result Mint8unsigned(Vint(Int.repr 2)))).
   eapply(apply_writes_written_load(firstn 0 (attitude_writes bs sb x y))
     (skipn 1 (attitude_writes bs sb x y)) m m' Mint8unsigned sb 436(Vint(Int.repr 2))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' sb 464=Some(Val.load_result Mint32(Vint(Int.zero)))).
   eapply(apply_writes_written_load(firstn 1 (attitude_writes bs sb x y))
     (skipn 2 (attitude_writes bs sb x y)) m m' Mint32 sb 464(Vint(Int.zero))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 0=Some(Val.load_result Mint32(Vint(Int.repr 2)))).
   eapply(apply_writes_written_load(firstn 2 (attitude_writes bs sb x y))
     (skipn 3 (attitude_writes bs sb x y)) m m' Mint32 bs 0(Vint(Int.repr 2))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 4=Some(Val.load_result Mint32(Vint(Int.zero)))).
   eapply(apply_writes_written_load(firstn 3 (attitude_writes bs sb x y))
     (skipn 4 (attitude_writes bs sb x y)) m m' Mint32 bs 4(Vint(Int.zero))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 8=Some(Val.load_result Mint32(Vint(Int.repr x)))).
   eapply(apply_writes_written_load(firstn 4 (attitude_writes bs sb x y))
     (skipn 5 (attitude_writes bs sb x y)) m m' Mint32 bs 8(Vint(Int.repr x))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 12=Some(Val.load_result Mint32(Vint(Int.repr y)))).
   eapply(apply_writes_written_load(firstn 5 (attitude_writes bs sb x y))
     (skipn 6 (attitude_writes bs sb x y)) m m' Mint32 bs 12(Vint(Int.repr y))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 16=Some(Val.load_result Mint32(Vint(Int.zero)))).
   eapply(apply_writes_written_load(firstn 6 (attitude_writes bs sb x y))
     (skipn 7 (attitude_writes bs sb x y)) m m' Mint32 bs 16(Vint(Int.zero))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
Qed.

Lemma attitude_writes_frame m m' bs sb x y :
 apply_writes(attitude_writes bs sb x y)m=Some m' ->
 Mem.unchanged_on(outside_written_bytes bs sb)m m'.
Proof.
 intros H. eapply apply_writes_frame;[exact H|].
 unfold attitude_writes.
 repeat constructor;unfold outside_written_bytes;
 cbn [write_offset write_chunk write_block size_chunk];intros i HI BAD;intuition lia.
Qed.

Record warm_ready (m:mem)(bo bs sb tb:block)(x y:Z) : Prop := {
 ready_state_symbol : Genv.find_symbol E.ge S._state=Some sb;
 ready_table_symbol : Genv.find_symbol E.ge S._pprz_trig_int=Some tb;
 ready_table_all : forall n,0<=n<6434 ->
   Mem.load Mint16signed m tb (2*n)=Some(Vint(Int.repr(nth(Z.to_nat n)attitude_table_values 0)));
 ready_table_zero : Mem.load Mint16signed m tb 0=Some(Vint Int.zero);
 ready_table_end : Mem.load Mint16signed m tb 12866=Some(Vint(Int.repr 16383));
 ready_status : Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2));
 ready_yaw : Mem.load Mint32 m sb 464=Some(Vint Int.zero);
 ready_tag : Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2));
 ready_format : Mem.load Mint32 m bs 4=Some(Vint Int.zero);
 ready_x : Mem.load Mint32 m bs 8=Some(Vint(Int.repr x));
 ready_y : Mem.load Mint32 m bs 12=Some(Vint(Int.repr y));
 ready_heading : Mem.load Mint32 m bs 16=Some(Vint Int.zero);
 ready_output_perm : Mem.range_perm m bo 0 12 Cur Writable;
 ready_setpoint_perm : Mem.range_perm m bs 0 36 Cur Readable;
 ready_distinct : NoDup[bo;bs;sb;tb];
 ready_valid : Forall(Mem.valid_block m)[bo;bs;sb;tb];
 ready_x_bound : -2858<=x<=2858;
 ready_y_bound : -2858<=y<=2858
}.

Theorem actual_warm_memory_exists : forall x y,
 -2858<=x<=2858 -> -2858<=y<=2858 ->
 exists m0 m1 m2 m bo bs sb tb,
 Genv.init_mem S.prog=Some m0 /\
 Mem.alloc m0 0 12=(m1,bo) /\
 Mem.alloc m1 0 36=(m2,bs) /\
 apply_writes(attitude_writes bs sb x y)m2=Some m /\
 warm_ready m bo bs sb tb x y /\
 Mem.unchanged_on(outside_written_bytes bs sb)m2 m.
Proof.
 intros x y BX BY.
 destruct actual_initial_memory_exists as[m0 INIT].
 destruct actual_state_symbol_exists as[sb [SS SV]].
 destruct actual_table_symbol_exists as[tb [TS TV]].
 destruct (Mem.alloc m0 0 12) as[m1 bo]eqn:A1.
 destruct (Mem.alloc m1 0 36) as[m2 bs]eqn:A2.
 assert (VS0:Mem.valid_block m0 sb).
 { eapply (@Genv.find_var_info_not_fresh Csyntax.fundef Ctypes.type
      (Ctypes.program_of_program S.prog));eauto. }
 assert (VT0:Mem.valid_block m0 tb).
 { eapply (@Genv.find_var_info_not_fresh Csyntax.fundef Ctypes.type
      (Ctypes.program_of_program S.prog));eauto. }
 assert (VS1:Mem.valid_block m1 sb) by(eapply Mem.valid_block_alloc;eauto).
 assert (VT1:Mem.valid_block m1 tb) by(eapply Mem.valid_block_alloc;eauto).
 assert (VBO1:Mem.valid_block m1 bo) by(eapply Mem.valid_new_block;eauto).
 assert (VS2:Mem.valid_block m2 sb) by(eapply Mem.valid_block_alloc;eauto).
 assert (VT2:Mem.valid_block m2 tb) by(eapply Mem.valid_block_alloc;eauto).
 assert (VBO2:Mem.valid_block m2 bo) by(eapply Mem.valid_block_alloc;eauto).
 assert (VBS2:Mem.valid_block m2 bs) by(eapply Mem.valid_new_block;eauto).
 assert (FBO:~Mem.valid_block m0 bo) by(eapply Mem.fresh_block_alloc;eauto).
 assert (FBS:~Mem.valid_block m1 bs) by(eapply Mem.fresh_block_alloc;eauto).
 assert (DST:sb<>tb).
 { intros EQ. subst tb.
   assert (S._state=S._pprz_trig_int) by(exact(Senv.find_symbol_injective E.ge S._state S._pprz_trig_int SS TS)).
   discriminate. }
 assert (DBOS:bo<>sb) by(congruence).
 assert (DBOT:bo<>tb) by(congruence).
 assert (DBSS:bs<>sb) by(congruence).
 assert (DBST:bs<>tb) by(congruence).
 assert (DBOBS:bo<>bs) by(congruence).
 assert (HS0:Mem.range_perm m0 sb 0 656 Cur Writable).
 { pose proof(source_initial_range S.prog m0 sb S.v_state INIT SV) as H.
   exact H. }
 assert (HS2:Mem.range_perm m2 sb 0 656 Cur Writable).
 { intros i HI. eapply Mem.perm_alloc_1;[exact A2|].
   eapply Mem.perm_alloc_1;[exact A1|]. apply HS0;exact HI. }
 assert (HP2:Mem.range_perm m2 bs 0 36 Cur Writable).
 { intros i HI. eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact A2|exact HI]|constructor]. }
 assert (HO2:Mem.range_perm m2 bo 0 12 Cur Writable).
 { intros i HI. eapply Mem.perm_alloc_1;[exact A2|].
   eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact A1|exact HI]|constructor]. }
 destruct(apply_writes_exists(attitude_writes bs sb x y)m2
   (attitude_writes_access m2 bs sb x y HS2 HP2))as[m WR].
 pose proof(attitude_writes_loads m2 m bs sb x y WR)as[ST[YW[TG[FM[X[Y HD]]]]]].
 assert (TABLEALL:forall n,0<=n<6434 ->
   Mem.load Mint16signed m tb (2*n)=Some(Vint(Int.repr(nth(Z.to_nat n)attitude_table_values 0)))).
 { intros n HN.
   rewrite(apply_writes_load_other(attitude_writes bs sb x y)m2 m Mint16signed tb(2*n)WR).
   - eapply Mem.load_alloc_other;[exact A2|].
     eapply Mem.load_alloc_other;[exact A1|]. eapply initial_table_all;eauto.
   - unfold attitude_writes. repeat constructor;
       unfold write_disjoint;cbn [write_block write_offset write_chunk];intuition congruence. }
 assert (TABLE0:Mem.load Mint16signed m tb 0=Some(Vint Int.zero)).
 { pose proof(TABLEALL 0 ltac:(lia))as H.
   change(Mem.load Mint16signed m tb 0=Some(Vint(Int.repr(nth 0 attitude_table_values 0))))in H.
   unfold attitude_table_values in H;rewrite table_first_value in H;exact H. }
 assert (TABLEEND:Mem.load Mint16signed m tb 12866=Some(Vint(Int.repr 16383))).
 { pose proof(TABLEALL 6433 ltac:(lia))as H.
   change(Mem.load Mint16signed m tb 12866=Some(Vint(Int.repr(nth 6433 attitude_table_values 0))))in H.
   unfold attitude_table_values in H;rewrite table_last_value in H;exact H. }
 exists m0,m1,m2,m,bo,bs,sb,tb.
 split;[exact INIT|]. split;[exact A1|]. split;[exact A2|]. split;[exact WR|].
 split;[|eapply attitude_writes_frame;exact WR].
 constructor.
 - exact SS.
 - exact TS.
 - exact TABLEALL.
 - exact TABLE0.
 - exact TABLEEND.
 - exact ST.
 - exact YW.
 - exact TG.
 - exact FM.
 - exact X.
 - exact Y.
 - exact HD.
 - intros i HI. eapply apply_writes_perm;[exact WR|apply HO2;exact HI].
 - intros i HI. eapply apply_writes_perm;[exact WR|].
   eapply Mem.perm_implies;[apply HP2;exact HI|constructor].
 - repeat constructor;cbn;intuition congruence.
 - apply Forall_forall;intros b HB.
   cbn in HB;destruct HB as[HB|[HB|[HB|[HB|[]]]]];subst b;
     eapply apply_writes_valid;eauto.
 - exact BX.
 - exact BY.
Qed.

Definition warm_precondition (args:list val)(m:mem):Prop :=
 exists bo bs sb tb x y,
 args=[Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero] /\ warm_ready m bo bs sb tb x y.

Theorem warm_precondition_inhabited : forall x y,
 -2858<=x<=2858 -> -2858<=y<=2858 ->
 exists m bo bs sb tb, warm_ready m bo bs sb tb x y /\
 warm_precondition [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero] m.
Proof.
 intros x y BX BY.
 destruct(actual_warm_memory_exists x y BX BY) as(m0&m1&m2&m&bo&bs&sb&tb&I&A&B&W&R&F).
 exists m,bo,bs,sb,tb;split;[exact R|].
 exists bo,bs,sb,tb,x,y;auto.
Qed.
Print Assumptions actual_warm_memory_exists.
Print Assumptions warm_precondition_inhabited.
