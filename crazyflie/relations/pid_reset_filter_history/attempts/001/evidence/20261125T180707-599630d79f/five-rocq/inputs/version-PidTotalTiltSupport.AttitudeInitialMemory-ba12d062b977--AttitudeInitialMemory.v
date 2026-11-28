From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib AST Integers Values Memory Globalenvs Ctypes Csyntax Csem Maps.
Require PidTiltAttitude.Source PidTiltAttitude.Execution.
Import ListNotations.
Open Scope Z_scope.
Module S := PidTiltAttitude.Source.
Module E := PidTiltAttitude.Execution.

Definition data16 (xs:list Z) := map (fun z=>Init_int16(Int.repr z)) xs.
(* Reification reads the actual unchanged initializer, without constructing memory. *)
Definition attitude_table_values : list Z :=
 map (fun d=>match d with Init_int16 i=>Int.signed i | _=>0 end)
   (gvar_init S.v_pprz_trig_int).
Lemma table_data_reified :
 gvar_init S.v_pprz_trig_int = data16 attitude_table_values.
Proof. vm_compute; reflexivity. Qed.
Lemma table_values_length : length attitude_table_values=6434%nat.
Proof. vm_compute; reflexivity. Qed.
Lemma table_first_value : nth 0 attitude_table_values 0=0.
Proof. vm_compute; reflexivity. Qed.
Lemma table_last_value : nth 6433 attitude_table_values 0=16383.
Proof. vm_compute; reflexivity. Qed.
Lemma data16_aligned : forall xs p, (2|p) -> Genv.init_data_list_aligned p (data16 xs).
Proof.
 induction xs as [|x xs IH];intros p D;cbn [data16 map Genv.init_data_list_aligned];auto.
 split;[exact D|]. apply IH. cbn [init_data_size]. destruct D as [k H]. exists(k+1);lia.
Qed.
Lemma data16_no_addrof : forall xs i o, ~In (Init_addrof i o) (data16 xs).
Proof. intros xs i o H. apply in_map_iff in H as [x [H _]]. discriminate. Qed.
Definition initializable {V:Type} (v:globvar V) : Prop :=
 Genv.init_data_list_aligned 0 (gvar_init v) /\ forall i o, ~In (Init_addrof i o) (gvar_init v).
Definition global_initializable {F V:Type} (g:ident*globdef F V):Prop :=
 match snd g with Gfun _=>True | Gvar v=>initializable v end.
Lemma table_initializable : initializable S.v_pprz_trig_int.
Proof.
 unfold initializable;rewrite table_data_reified.
 split;[apply data16_aligned;exists 0;lia|apply data16_no_addrof].
Qed.
Lemma state_initializable : initializable S.v_state.
Proof.
 split;cbn [S.v_state gvar_init Genv.init_data_list_aligned Genv.init_data_alignment init_data_size].
 - split;[exists 0;lia|exact I].
 - intros i o [H|[]];discriminate.
Qed.
Lemma initializable_program_exists : forall (F V:Type) (p:AST.program F V),
 Forall global_initializable (AST.prog_defs p) -> exists m,Genv.init_mem p=Some m.
Proof.
 intros F V p ALL. apply Genv.init_mem_exists. intros id v IN.
 apply (proj1(Forall_forall _ _)) with (x:=(id,Gvar v)) in ALL;auto.
 destruct ALL as [A N]. split;[exact A|]. intros i o BAD;exfalso;exact(N i o BAD).
Qed.
Lemma actual_initial_memory_exists : exists m,Genv.init_mem S.prog=Some m.
Proof.
 apply initializable_program_exists.
 change (Forall global_initializable S.global_definitions).
 unfold S.global_definitions.
 repeat(apply Forall_cons;[first[exact I|exact table_initializable|exact state_initializable]|]).
 constructor.
Qed.
Lemma actual_table_symbol_exists : exists b,
 Genv.find_symbol E.ge S._pprz_trig_int=Some b /\
 Genv.find_var_info E.ge b=Some S.v_pprz_trig_int.
Proof.
 assert (D:(AST.prog_defmap S.prog)!S._pprz_trig_int=Some(Gvar S.v_pprz_trig_int))
   by(vm_compute;reflexivity).
 apply Genv.find_def_symbol in D. destruct D as [b [H V]].
 exists b;split;[exact H|apply Genv.find_var_info_iff;exact V].
Qed.
Lemma actual_state_symbol_exists : exists b,
 Genv.find_symbol E.ge S._state=Some b /\
 Genv.find_var_info E.ge b=Some S.v_state.
Proof.
 assert (D:(AST.prog_defmap S.prog)!S._state=Some(Gvar S.v_state))
   by(vm_compute;reflexivity).
 apply Genv.find_def_symbol in D. destruct D as [b [H V]].
 exists b;split;[exact H|apply Genv.find_var_info_iff;exact V].
Qed.
Definition extension_ok (v:Z):bool :=
 Int.eq (Int.sign_ext 16 (Int.zero_ext 16 (Int.repr v))) (Int.repr v).
Lemma table_literal_extensions : forallb extension_ok attitude_table_values=true.
Proof. vm_compute;reflexivity. Qed.
Lemma table_literal_extensions_Forall :
 Forall (fun v=>Int.sign_ext 16 (Int.zero_ext 16 (Int.repr v))=Int.repr v) attitude_table_values.
Proof.
 apply Forall_forall;intros v IN. pose proof table_literal_extensions as H.
 apply forallb_forall with(x:=v) in H;auto.
 unfold extension_ok in H. apply Int.same_if_eq in H;exact H.
Qed.
Lemma data16_load_at : forall (F V:Type) (ge:Genv.t F V) xs m b p,
 Forall (fun v=>Int.sign_ext 16 (Int.zero_ext 16 (Int.repr v))=Int.repr v) xs ->
 Genv.load_store_init_data ge m b p (data16 xs) ->
 forall n,(n<length xs)%nat ->
 Mem.load Mint16signed m b (p+2*Z.of_nat n)=Some(Vint(Int.repr(nth n xs 0))).
Proof.
 intros F V ge xs;induction xs as[|x xs IH];intros m b p EXT LOAD n N;destruct n;try(simpl in N;lia).
 - inversion EXT as[|? ? EX ES];subst.
   cbn [data16 map Genv.load_store_init_data] in LOAD.
   destruct LOAD as[L _]. replace(p+2*Z.of_nat 0)with p by lia.
   rewrite Mem.load_int16_signed_unsigned,L.
   cbn [option_map Val.sign_ext]. rewrite EX;reflexivity.
 - inversion EXT as[|? ? EX ES];subst.
   cbn [data16 map Genv.load_store_init_data] in LOAD.
   destruct LOAD as[_L LS]. rewrite Nat2Z.inj_succ.
   replace(p+2*Z.succ(Z.of_nat n))with((p+2)+2*Z.of_nat n)by lia.
   apply IH;auto. simpl in N;lia.
Qed.
Lemma source_initial_data : forall (p:Csyntax.program) m b (gv:globvar Ctypes.type),
 Genv.init_mem p=Some m -> Genv.find_var_info (Csem.globalenv p) b=Some gv ->
 gv.(gvar_volatile)=false ->
 Genv.load_store_init_data (Csem.globalenv p) m b 0 gv.(gvar_init).
Proof.
 intros p m b gv INIT VAR VOL.
 pose proof (@Genv.init_mem_characterization Csyntax.fundef Ctypes.type
   (Ctypes.program_of_program p) b gv m VAR INIT) as H.
 exact ((proj1 (proj2 (proj2 H))) VOL).
Qed.
Lemma source_initial_range : forall (p:Csyntax.program) m b (gv:globvar Ctypes.type),
 Genv.init_mem p=Some m -> Genv.find_var_info (Csem.globalenv p) b=Some gv ->
 Mem.range_perm m b 0 (init_data_list_size(gvar_init gv)) Cur (Genv.perm_globvar gv).
Proof.
 intros p m b gv INIT VAR.
 exact (proj1(@Genv.init_mem_characterization Csyntax.fundef Ctypes.type
   (Ctypes.program_of_program p) b gv m VAR INIT)).
Qed.
Local Opaque S.prog S.v_pprz_trig_int attitude_table_values.
Lemma initial_table_all : forall m b,
 Genv.init_mem S.prog=Some m ->
 Genv.find_var_info E.ge b=Some S.v_pprz_trig_int ->
 forall i,0<=i<6434 ->
 Mem.load Mint16signed m b (2*i)=Some(Vint(Int.repr(nth(Z.to_nat i)attitude_table_values 0))).
Proof.
 intros m b INIT VAR i HI.
 pose proof (source_initial_data S.prog m b S.v_pprz_trig_int INIT VAR eq_refl) as LOAD.
 rewrite table_data_reified in LOAD.
 replace (2*i) with (0+2*Z.of_nat(Z.to_nat i)) by (rewrite Z2Nat.id by lia;lia).
 eapply data16_load_at with(xs:=attitude_table_values)(ge:=E.ge).
 - exact table_literal_extensions_Forall.
 - exact LOAD.
 - rewrite table_values_length. apply Nat2Z.inj_lt. rewrite Z2Nat.id by lia. cbn;lia.
Qed.
Lemma initial_table_loads : forall m b,
 Genv.init_mem S.prog=Some m ->
 Genv.find_var_info E.ge b=Some S.v_pprz_trig_int ->
 Mem.load Mint16signed m b 0=Some(Vint Int.zero) /\
 Mem.load Mint16signed m b 12866=Some(Vint(Int.repr 16383)).
Proof.
 intros m b INIT VAR.
 pose proof(initial_table_all m b INIT VAR 0 ltac:(lia)) as H0.
 pose proof(initial_table_all m b INIT VAR 6433 ltac:(lia)) as H1.
 change (Mem.load Mint16signed m b 0=Some(Vint(Int.repr(nth 0 attitude_table_values 0)))) in H0.
 change (Mem.load Mint16signed m b 12866=Some(Vint(Int.repr(nth 6433 attitude_table_values 0)))) in H1.
 rewrite table_first_value in H0;rewrite table_last_value in H1.
 exact(conj H0 H1).
Qed.

Definition memory_write := (memory_chunk * block * Z * val)%type.
Definition write_chunk (w:memory_write) := let '(c,b,o,v):=w in c.
Definition write_block (w:memory_write) := let '(c,b,o,v):=w in b.
Definition write_offset (w:memory_write) := let '(c,b,o,v):=w in o.
Definition write_value (w:memory_write) := let '(c,b,o,v):=w in v.
Fixpoint apply_writes (ws:list memory_write)(m:mem) : option mem :=
 match ws with
 | [] => Some m
 | (c,b,o,v)::rest =>
   match Mem.store c m b o v with
   | Some m' => apply_writes rest m'
   | None => None
   end
 end.
Definition write_access (m:mem)(w:memory_write) : Prop :=
 Mem.valid_access m (write_chunk w)(write_block w)(write_offset w) Writable.
Lemma apply_writes_exists ws m :
 Forall (write_access m) ws -> exists m',apply_writes ws m=Some m'.
Proof.
 revert m;induction ws as[|[[[c b]o]v]ws IH];intros m ALL.
 - exists m;reflexivity.
 - inversion ALL as[|? ? ACCESS REST];subst.
   destruct (Mem.valid_access_store m c b o v ACCESS) as[m1 STORE].
   cbn [apply_writes]. rewrite STORE. apply IH.
   eapply Forall_impl;[|exact REST].
   intros [[[c' b']o']v'] H. eapply Mem.store_valid_access_1;eauto.
Qed.
Lemma apply_writes_perm ws m m' :
 apply_writes ws m=Some m' ->
 forall b o k p,Mem.perm m b o k p -> Mem.perm m' b o k p.
Proof.
 revert m;induction ws as[|[[[c b]o]v]ws IH];intros m H b' o' k p P.
 - inversion H;subst;exact P.
 - cbn [app apply_writes] in H.
   destruct (Mem.store c m b o v)as[m1|]eqn:STORE;try discriminate.
   eapply IH;eauto using Mem.perm_store_1.
Qed.
Lemma apply_writes_valid ws m m' :
 apply_writes ws m=Some m' ->
 forall b,Mem.valid_block m b -> Mem.valid_block m' b.
Proof.
 revert m;induction ws as[|[[[c b]o]v]ws IH];intros m H b' P.
 - inversion H;subst;exact P.
 - cbn [app apply_writes] in H.
   destruct (Mem.store c m b o v)as[m1|]eqn:STORE;try discriminate.
   eapply IH;eauto using Mem.store_valid_block_1.
Qed.
Definition write_disjoint (c:memory_chunk)(b:block)(o:Z)(w:memory_write) : Prop :=
 b<>write_block w \/ o+size_chunk c<=write_offset w \/
 write_offset w+size_chunk(write_chunk w)<=o.
Lemma apply_writes_load_other ws m m' c b o :
 apply_writes ws m=Some m' -> Forall (write_disjoint c b o) ws ->
 Mem.load c m' b o=Mem.load c m b o.
Proof.
 revert m;induction ws as[|[[[c' b']o']v']ws IH];intros m H ALL.
 - inversion H;reflexivity.
 - inversion ALL as[|? ? DIS REST];subst.
   cbn [app apply_writes] in H.
   destruct (Mem.store c' m b' o' v')as[m1|]eqn:STORE;try discriminate.
   rewrite (IH m1 H REST).
   eapply Mem.load_store_other;eauto.
Qed.
Lemma apply_writes_written_load pre post m m' c b o v :
 apply_writes (pre++(c,b,o,v)::post) m=Some m' ->
 Forall (write_disjoint c b o) post ->
 Mem.load c m' b o=Some(Val.load_result c v).
Proof.
 revert m;induction pre as[|[[[c' b']o']v']pre IH];intros m H DIS.
 - cbn [app apply_writes] in H.
   destruct (Mem.store c m b o v)as[m1|]eqn:STORE;try discriminate.
   rewrite (apply_writes_load_other post m1 m' c b o H DIS).
   eapply Mem.load_store_same;eauto.
 - cbn [app apply_writes] in H.
   destruct (Mem.store c' m b' o' v')as[m1|]eqn:STORE;try discriminate.
   eapply IH;eauto.
Qed.
Lemma apply_writes_frame ws m m' (P:block->Z->Prop) :
 apply_writes ws m=Some m' ->
 Forall (fun w=>forall i,write_offset w<=i<write_offset w+size_chunk(write_chunk w) ->
   ~P(write_block w)i) ws ->
 Mem.unchanged_on P m m'.
Proof.
 revert m;induction ws as[|[[[c b]o]v]ws IH];intros m H ALL.
 - inversion H;subst;apply Mem.unchanged_on_refl.
 - inversion ALL as[|? ? DIS REST];subst.
   cbn [app apply_writes] in H.
   destruct (Mem.store c m b o v)as[m1|]eqn:STORE;try discriminate.
   eapply Mem.unchanged_on_trans.
   + eapply Mem.store_unchanged_on;eauto.
   + eapply IH;eauto.
Qed.

Definition attitude_writes (bs sb:block) : list memory_write :=
 [(Mint8unsigned,sb,436,Vint(Int.repr 2));
  (Mint32,sb,464,Vint Int.zero);
  (Mint32,bs,0,Vint(Int.repr 2));
  (Mint32,bs,4,Vint Int.zero);
  (Mint32,bs,8,Vint(Int.repr 2858));
  (Mint32,bs,12,Vint(Int.repr 2858));
  (Mint32,bs,16,Vint Int.zero)].
Definition outside_written_bytes (bs sb b:block)(o:Z) : Prop :=
 ~(b=bs /\ 0<=o<20) /\
 ~(b=sb /\ (436<=o<437 \/ 464<=o<468)).

Lemma access_from_range m c b lo hi o :
 Mem.range_perm m b lo hi Cur Writable ->
 lo<=o -> o+size_chunk c<=hi -> (align_chunk c|o) ->
 Mem.valid_access m c b o Writable.
Proof. intros H Hl Hu D. split;[intros i HI;apply H;lia|exact D]. Qed.

Lemma attitude_writes_access m bs sb :
 Mem.range_perm m sb 0 656 Cur Writable ->
 Mem.range_perm m bs 0 36 Cur Writable ->
 Forall (write_access m)(attitude_writes bs sb).
Proof.
 intros HS HP. apply Forall_forall;intros w HW.
 cbn [attitude_writes] in HW.
 destruct HW as[H|[H|[H|[H|[H|[H|[H|[]]]]]]]];subst w.
 all:unfold write_access;cbn [write_chunk write_block write_offset].
 all:eapply access_from_range;[first[exact HS|exact HP]|lia|cbn;lia|].
 all:cbn;try(exists 436;lia);try(exists 116;lia);try(exists 0;lia);
   try(exists 1;lia);try(exists 2;lia);try(exists 3;lia);try(exists 4;lia).
Qed.

Lemma attitude_writes_loads m m' bs sb :
 apply_writes(attitude_writes bs sb)m=Some m' ->
 Mem.load Mint8unsigned m' sb 436=Some(Vint(Int.repr 2)) /\
 Mem.load Mint32 m' sb 464=Some(Vint Int.zero) /\
 Mem.load Mint32 m' bs 0=Some(Vint(Int.repr 2)) /\
 Mem.load Mint32 m' bs 4=Some(Vint Int.zero) /\
 Mem.load Mint32 m' bs 8=Some(Vint(Int.repr 2858)) /\
 Mem.load Mint32 m' bs 12=Some(Vint(Int.repr 2858)) /\
 Mem.load Mint32 m' bs 16=Some(Vint Int.zero).
Proof.
 intros H. repeat split.
 - change(Mem.load Mint8unsigned m' sb 436=Some(Val.load_result Mint8unsigned(Vint(Int.repr 2)))).
   eapply(apply_writes_written_load(firstn 0 (attitude_writes bs sb))
     (skipn 1 (attitude_writes bs sb)) m m' Mint8unsigned sb 436(Vint(Int.repr 2))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' sb 464=Some(Val.load_result Mint32(Vint(Int.zero)))).
   eapply(apply_writes_written_load(firstn 1 (attitude_writes bs sb))
     (skipn 2 (attitude_writes bs sb)) m m' Mint32 sb 464(Vint(Int.zero))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 0=Some(Val.load_result Mint32(Vint(Int.repr 2)))).
   eapply(apply_writes_written_load(firstn 2 (attitude_writes bs sb))
     (skipn 3 (attitude_writes bs sb)) m m' Mint32 bs 0(Vint(Int.repr 2))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 4=Some(Val.load_result Mint32(Vint(Int.zero)))).
   eapply(apply_writes_written_load(firstn 3 (attitude_writes bs sb))
     (skipn 4 (attitude_writes bs sb)) m m' Mint32 bs 4(Vint(Int.zero))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 8=Some(Val.load_result Mint32(Vint(Int.repr 2858)))).
   eapply(apply_writes_written_load(firstn 4 (attitude_writes bs sb))
     (skipn 5 (attitude_writes bs sb)) m m' Mint32 bs 8(Vint(Int.repr 2858))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 12=Some(Val.load_result Mint32(Vint(Int.repr 2858)))).
   eapply(apply_writes_written_load(firstn 5 (attitude_writes bs sb))
     (skipn 6 (attitude_writes bs sb)) m m' Mint32 bs 12(Vint(Int.repr 2858))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
 - change(Mem.load Mint32 m' bs 16=Some(Val.load_result Mint32(Vint(Int.zero)))).
   eapply(apply_writes_written_load(firstn 6 (attitude_writes bs sb))
     (skipn 7 (attitude_writes bs sb)) m m' Mint32 bs 16(Vint(Int.zero))).
   + exact H.
   + cbn [attitude_writes firstn skipn]. repeat constructor;
     unfold write_disjoint;cbn [write_block write_offset write_chunk size_chunk];intuition lia.
Qed.

Lemma attitude_writes_frame m m' bs sb :
 apply_writes(attitude_writes bs sb)m=Some m' ->
 Mem.unchanged_on(outside_written_bytes bs sb)m m'.
Proof.
 intros H. eapply apply_writes_frame;[exact H|].
 unfold attitude_writes.
 repeat constructor;unfold outside_written_bytes;
 cbn [write_offset write_chunk write_block size_chunk];intros i HI BAD;intuition lia.
Qed.

Record attitude_ready (m:mem)(bo bs sb tb:block) : Prop := {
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
 ready_x : Mem.load Mint32 m bs 8=Some(Vint(Int.repr 2858));
 ready_y : Mem.load Mint32 m bs 12=Some(Vint(Int.repr 2858));
 ready_heading : Mem.load Mint32 m bs 16=Some(Vint Int.zero);
 ready_output_perm : Mem.range_perm m bo 0 12 Cur Writable;
 ready_setpoint_perm : Mem.range_perm m bs 0 36 Cur Readable;
 ready_distinct : NoDup[bo;bs;sb;tb];
 ready_valid : Forall(Mem.valid_block m)[bo;bs;sb;tb]
}.

Theorem actual_attitude_memory_exists :
 exists m0 m1 m2 m bo bs sb tb,
 Genv.init_mem S.prog=Some m0 /\
 Mem.alloc m0 0 12=(m1,bo) /\
 Mem.alloc m1 0 36=(m2,bs) /\
 apply_writes(attitude_writes bs sb)m2=Some m /\
 attitude_ready m bo bs sb tb /\
 Mem.unchanged_on(outside_written_bytes bs sb)m2 m.
Proof.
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
 destruct(apply_writes_exists(attitude_writes bs sb)m2
   (attitude_writes_access m2 bs sb HS2 HP2))as[m WR].
 pose proof(attitude_writes_loads m2 m bs sb WR)as[ST[YW[TG[FM[X[Y HD]]]]]].
 assert (TABLEALL:forall n,0<=n<6434 ->
   Mem.load Mint16signed m tb (2*n)=Some(Vint(Int.repr(nth(Z.to_nat n)attitude_table_values 0)))).
 { intros n HN.
   rewrite(apply_writes_load_other(attitude_writes bs sb)m2 m Mint16signed tb(2*n)WR).
   - eapply Mem.load_alloc_other;[exact A2|].
     eapply Mem.load_alloc_other;[exact A1|]. eapply initial_table_all;eauto.
   - unfold attitude_writes. repeat constructor;
       unfold write_disjoint;cbn [write_block write_offset write_chunk];intuition congruence. }
 assert (TABLE0:Mem.load Mint16signed m tb 0=Some(Vint Int.zero)).
 { pose proof(TABLEALL 0 ltac:(lia))as H.
   change(Mem.load Mint16signed m tb 0=Some(Vint(Int.repr(nth 0 attitude_table_values 0))))in H.
   rewrite table_first_value in H;exact H. }
 assert (TABLEEND:Mem.load Mint16signed m tb 12866=Some(Vint(Int.repr 16383))).
 { pose proof(TABLEALL 6433 ltac:(lia))as H.
   change(Mem.load Mint16signed m tb 12866=Some(Vint(Int.repr(nth 6433 attitude_table_values 0))))in H.
   rewrite table_last_value in H;exact H. }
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
Qed.
