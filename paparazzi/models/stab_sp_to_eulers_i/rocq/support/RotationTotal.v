From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Determinism Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From FiveGuidanceAllocation Require Import StackAllocation.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter AttitudeRotate.
From StabWarmSupport Require Import WarmMemory WarmFrame WarmState WarmCos RotationCalls.
Import ListNotations.
Open Scope Z_scope.
Local Transparent Archi.ptr64.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

Definition warm_phi(y:Z):int:=Int.shr(Int.mul(Int.repr 16383)(Int.repr y))(Int.repr 14).
Definition warm_theta(x:Z):int:=Int.shr(Int.neg(Int.mul(Int.repr 16383)(Int.repr x)))(Int.repr 14).
Definition warm_rotation_bytes(x y:Z):list memval:=
 encode_val Mint32(Vint(warm_phi y))++encode_val Mint32(Vint(warm_theta x))++encode_val Mint32(Vint Int.zero).

Lemma big_pure : forall ge e m,
 (forall a v,eval_simple_rvalue ge e m a v ->pure_rval ge e m a=Some v) /\
 (forall a b ofs bf,eval_simple_lvalue ge e m a b ofs bf ->pure_lval ge e m a=Some(b,ofs,bf)).
Proof.
 intros ge e m;apply eval_simple_rvalue_lvalue_ind;intros;cbn[pure_rval pure_lval].
 all:fold(pure_rval ge e m);fold(pure_lval ge e m).
 all:repeat match goal with H:pure_rval _ _ _ _=Some _|-_=>rewrite H end.
 all:repeat match goal with H:pure_lval _ _ _ _=Some _|-_=>rewrite H end.
 all:try solve[rewrite ?dec_eq_true;reflexivity].
 all:try solve[rewrite ?H,?H0,?H1,?H2,?H3,?dec_eq_true;reflexivity].
 - rewrite <-H1,dec_eq_true.
   rewrite(do_deref_loc_complete ge PureEval.quiet_world _ _ _ _ _ PureEval.quiet_world E0 _ H3(possible_trace_nil _));reflexivity.
 - rewrite H1,H3,H2;reflexivity.
Qed.

Lemma symbolic_rotation_arithmetic e m bv bs bc src x y :
 e!S._vect=Some(bv,tptr vty) ->e!S._s_psi=Some(bs,tint) ->e!S._c_psi=Some(bc,tint) ->
 Mem.load Mint64 m bv 0=Some(Vptr src(Ptrofs.repr 8)) ->
 Mem.load Mint32 m bs 0=Some(Vint Int.zero) ->Mem.load Mint32 m bc 0=Some(Vint(Int.repr 16383)) ->
 Mem.load Mint32 m src 8=Some(Vint(Int.repr x)) ->Mem.load Mint32 m src 12=Some(Vint(Int.repr y)) ->
 eval_simple_rvalue ge e m(rot_rhs 3)(Vint(warm_phi y)) /\
 eval_simple_rvalue ge e m(rot_rhs 4)(Vint(warm_theta x)).
Proof.
 intros EV ES EC PV LS LC LX LY;split.
 - unfold warm_phi.
   replace(Int.mul(Int.repr 16383)(Int.repr y))with
     (Int.add(Int.mul(Int.neg Int.zero)(Int.repr x))(Int.mul(Int.repr 16383)(Int.repr y)))by(rewrite Int.neg_zero,(Int.mul_commut Int.zero(Int.repr x)),Int.mul_zero,Int.add_zero_l;reflexivity).
   cbn[rot_rhs rot_stmt stmt_nth rotfun S.f_stab_sp_rotate_i fn_body];simple_rv.
 - unfold warm_theta.
   replace(Int.mul(Int.repr 16383)(Int.repr x))with
     (Int.add(Int.mul(Int.repr 16383)(Int.repr x))(Int.mul Int.zero(Int.repr y)))by(rewrite(Int.mul_commut Int.zero(Int.repr y)),Int.mul_zero,Int.add_zero;reflexivity).
   cbn[rot_rhs rot_stmt stmt_nth rotfun S.f_stab_sp_rotate_i fn_body];simple_rv.
Qed.

Lemma assignment_value : forall ge e m l r ty b ofs bf v vc mf result,
 typeof l=ty ->eval_simple_lvalue ge e m l b ofs bf ->eval_simple_rvalue ge e m r v ->
 sem_cast v(typeof r)ty m=Some vc ->assign_loc ge ty m b ofs bf vc E0 mf result ->
 flat_eval ge e m(Eassign l r ty)=Some(result,mf).
Proof.
 intros ge e m l r ty b ofs bf v vc mf result LT LV RV CAST STORE.
 cbn[flat_eval]. rewrite LT,dec_eq_true.
 rewrite(proj2(big_pure ge e m) _ _ _ _ LV),(proj1(big_pure ge e m) _ _ RV),CAST.
 rewrite(do_assign_loc_complete ge PureEval.quiet_world _ _ _ _ _ _ PureEval.quiet_world E0 _ _ STORE(possible_trace_nil _));reflexivity.
Qed.

Lemma assignment_total : forall ge Q f e m k l r ty b ofs bf v vc mf result,
 simple l=true ->simple r=true ->core_expr(Eassign l r ty)=true ->
 typeof l=ty ->eval_simple_lvalue ge e m l b ofs bf ->eval_simple_rvalue ge e m r v ->
 sem_cast v(typeof r)ty m=Some vc ->assign_loc ge ty m b ofs bf vc E0 mf result ->
 total ge Q(ExprState f(Eval result ty)k e mf) ->
 total ge Q(ExprState f(Eassign l r ty)k e m).
Proof.
 intros ge Q f e m k l r ty b ofs bf v vc mf result SL SR CORE LT LV RV CAST STORE END.
 eapply flat_prefix_total.
 - cbn[flat_expr]. rewrite SL,SR;reflexivity.
 - exact CORE.
 - eapply assignment_value;eauto.
 - exact END.
Qed.

Lemma scalar_assign_loc ge m b ofs i mf :
 Ptrofs.unsigned ofs+4<=Ptrofs.modulus ->
 Mem.store Mint32 m b(Ptrofs.unsigned ofs)(Vint i)=Some mf ->
 assign_loc ge tint m b ofs Full(Vint i)E0 mf(Vint i).
Proof.
 intros B STORE;eapply assign_loc_value;try reflexivity.
 cbn[Mem.storev size_chunk]. rewrite zle_true by exact B;exact STORE.
Qed.

Lemma symbolic_packed_bytes m0 m1 m2 m3 b x y :
 Mem.store Mint32 m0 b 0(Vint(warm_phi y))=Some m1 ->
 Mem.store Mint32 m1 b 4(Vint(warm_theta x))=Some m2 ->
 Mem.store Mint32 m2 b 8(Vint Int.zero)=Some m3 ->
 Mem.loadbytes m3 b 0 12=Some(warm_rotation_bytes x y).
Proof.
 intros P T H.
 assert(PB:Mem.loadbytes m3 b 0 4=Some(encode_val Mint32(Vint(warm_phi y)))).
 { erewrite Mem.loadbytes_store_other by(exact H||(cbn[size_chunk];intuition lia)).
   erewrite Mem.loadbytes_store_other by(exact T||(cbn[size_chunk];intuition lia)).
   exact(Mem.loadbytes_store_same _ _ _ _ _ _ P). }
 assert(TB:Mem.loadbytes m3 b 4 4=Some(encode_val Mint32(Vint(warm_theta x)))).
 { erewrite Mem.loadbytes_store_other by(exact H||(cbn[size_chunk];intuition lia)).
   exact(Mem.loadbytes_store_same _ _ _ _ _ _ T). }
 assert(HB:Mem.loadbytes m3 b 8 4=Some(encode_val Mint32(Vint Int.zero)))by(exact(Mem.loadbytes_store_same _ _ _ _ _ _ H)).
 unfold warm_rotation_bytes.
 replace 12 with(4+8)by lia;eapply Mem.loadbytes_concat;[exact PB| |lia|lia].
 replace(0+4)with 4 by lia;replace 8 with(4+4)by lia.
 eapply Mem.loadbytes_concat;[exact TB|exact HB|lia|lia].
Qed.

Lemma warm_ready_old_frame m mf ret src sb tb x y :
 warm_ready m ret src sb tb x y ->Mem.unchanged_on(old_region m)m mf ->warm_ready mf ret src sb tb x y.
Proof.
 intros [ST SYM TAB ZR EN STAT YAW TAG FORMAT XX YY HD WP RP ND VB BX BY] F.
 inversion VB as[|? ? VR REST];subst;inversion REST as[|? ? VS REST2];subst;inversion REST2 as[|? ? VSB REST3];subst;inversion REST3 as[|? ? VT REST4];subst.
 constructor;try assumption.
 - intros n B;rewrite(old_frame_load m mf Mint16signed tb(2*n) F VT);apply TAB;exact B.
 - rewrite(old_frame_load m mf Mint16signed tb 0 F VT);exact ZR.
 - rewrite(old_frame_load m mf Mint16signed tb 12866 F VT);exact EN.
 - rewrite(old_frame_load m mf Mint8unsigned sb 436 F VSB);exact STAT.
 - rewrite(old_frame_load m mf Mint32 sb 464 F VSB);exact YAW.
 - rewrite(old_frame_load m mf Mint32 src 0 F VS);exact TAG.
 - rewrite(old_frame_load m mf Mint32 src 4 F VS);exact FORMAT.
 - rewrite(old_frame_load m mf Mint32 src 8 F VS);exact XX.
 - rewrite(old_frame_load m mf Mint32 src 12 F VS);exact YY.
 - rewrite(old_frame_load m mf Mint32 src 16 F VS);exact HD.
 - eapply old_frame_range;eauto.
 - eapply old_frame_range;eauto.
 - eapply Forall_impl;[|exact VB]. intros b V;eapply Mem.valid_block_unchanged_on;[exact F|exact V].
Qed.

Lemma warm_sin_total_cont Q k m ret src sb tb x y :
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.unchanged_on(old_region m)m mf ->total ge Q(Returnstate(Vint Int.zero)(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_sin)[Vint Int.zero]k m).
Proof.
 intros READY END.
 assert(ZERO:actual_lookup 0=Int.zero).
 { pose proof(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY 0 ltac:(lia))as A.
   change(Mem.load Mint16signed m tb 0=Some(Vint(actual_lookup 0)))in A.
   rewrite(WarmMemory.ready_table_zero _ _ _ _ _ _ _ READY)in A;congruence. }
 eapply sin_entry_total_cont with(table:=tb)(lookup:=actual_lookup).
 - rewrite Int.signed_zero;lia.
 - exact(WarmMemory.ready_table_symbol _ _ _ _ _ _ _ READY).
 - exact(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY).
 - intros mf F;change(total ge Q(Returnstate(Vint(actual_lookup 0))(call_cont k)mf)).
   rewrite ZERO;apply END;exact F.
Qed.

Lemma warm_cos_total_cont Q k m ret src sb tb x y :
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.unchanged_on(old_region m)m mf ->total ge Q(Returnstate(Vint(Int.repr 16383))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_cos)[Vint Int.zero]k m).
Proof.
 intros READY END.
 assert(LAST:actual_lookup 6433=Int.repr 16383).
 { pose proof(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY 6433 ltac:(lia))as A.
   change(Mem.load Mint16signed m tb 12866=Some(Vint(actual_lookup 6433)))in A.
   rewrite(WarmMemory.ready_table_end _ _ _ _ _ _ _ READY)in A;congruence. }
 destruct actual_sine_target as[bsin[SYMBOL FN]].
 eapply cos_zero_total_cont with(table:=tb)(bsin:=bsin)(lookup:=actual_lookup).
 - exact(WarmMemory.ready_table_symbol _ _ _ _ _ _ _ READY).
 - exact SYMBOL.
 - exact FN.
 - exact(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY).
 - intros mf F;rewrite LAST;apply END;exact F.
Qed.

Fixpoint rot_tail(n:nat)(s:statement):statement:=
 match n,s with O,s=>s|S n,Ssequence _ b=>rot_tail n b|_,_=>Sskip end.
Definition rotation_tail(n:nat):statement:=rot_tail n(fn_body rotfun).

Lemma local_tint_lvalue ge0 e m id b l :
 e!id=Some(b,tint) ->(l=Evar id tint \/ l=Eloc b Ptrofs.zero Full tint) ->
 typeof l=tint /\ simple l=true /\eval_simple_lvalue ge0 e m l b Ptrofs.zero Full.
Proof. intros L[EQ|EQ];subst l;repeat split;try reflexivity;eauto using esl_var_local,esl_loc. Qed.

(** Every original Csem successor is covered. Nested calls quantify over
    every returned memory satisfying their proved frame, then all remaining
    assignment orders are discharged by flat_prefix_total. *)
Theorem warm_rotation_total_cont : forall Q k m ret src sb tb x y,
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.loadbytes mf ret 0 12=Some(warm_rotation_bytes x y) ->
 access_preserved m mf ->Mem.unchanged_on(fun b _=>Mem.valid_block m b /\b<>ret)m mf ->
 total ge Q(Returnstate Vundef(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_stab_sp_rotate_i)
 [Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]k m).
Proof.
 intros Q k m ret src sb tb x y READY END.
 destruct(rotate_stack_exists m ret src)as[e[ma[mb[br[bv[bh[bsp[bp[bs[bc STACK]]]]]]]]]].
 destruct STACK as[ALLOC BIND ER EV EH ESP EP ES EC FRESH FREE SEP DOM LR LV LH FSTACK].
 set(A:=fun b=>b=bp\/b=bs\/b=bc\/b=bsp).
 assert(AFRESH:forall b,A b->~Mem.valid_block m b).
 { intros b IN;unfold A in IN;destruct IN as [H|[H|[H|H]]];subst b;eapply FRESH;eauto. }
 assert(GLOBAL:forall mm,memory_updates A mb mm ->Mem.unchanged_on(old_region m)m mm).
 { intros mm U;eapply Mem.unchanged_on_trans;[exact FSTACK|].
   eapply updates_frame;[exact U|intros b IN z;exact(AFRESH b IN)]. }
 assert(RMB:warm_ready mb ret src sb tb x y)by(eapply warm_ready_old_frame;eauto).
 assert(FP:Mem.range_perm mb bp 0 4 Cur Freeable)by(exact(FREE S._psi bp tint EP)).
 assert(FS:Mem.range_perm mb bs 0 4 Cur Freeable)by(exact(FREE S._s_psi bs tint ES)).
 assert(FC:Mem.range_perm mb bc 0 4 Cur Freeable)by(exact(FREE S._c_psi bc tint EC)).
 assert(FSP:Mem.range_perm mb bsp 0 12 Cur Freeable).
 { pose proof(FREE S._sp bsp euty ESP)as H;rewrite ge_ce in H;exact H. }
 assert(VR:Mem.valid_block m ret).
 { pose proof(WarmMemory.ready_valid _ _ _ _ _ _ _ READY)as V;inversion V;assumption. }
 assert(VBR:Mem.valid_block mb br)by(eapply loaded_valid;exact LR).
 assert(VBV:Mem.valid_block mb bv)by(eapply loaded_valid;exact LV).
 assert(VBH:Mem.valid_block mb bh)by(eapply loaded_valid;exact LH).
 assert(DRP:br<>bp)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact EP];discriminate).
 assert(DRS:br<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact ES];discriminate).
 assert(DRC:br<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact EC];discriminate).
 assert(DRSP:br<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact ESP];discriminate).
 assert(DVP:bv<>bp)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact EP];discriminate).
 assert(DVS:bv<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact ES];discriminate).
 assert(DVC:bv<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact EC];discriminate).
 assert(DVSP:bv<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact ESP];discriminate).
 assert(DHP:bh<>bp)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact EP];discriminate).
 assert(DHS:bh<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact ES];discriminate).
 assert(DHC:bh<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact EC];discriminate).
 assert(DHSP:bh<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact ESP];discriminate).
 assert(DPS:bp<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact EP|exact ES];discriminate).
 assert(DPC:bp<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact EP|exact EC];discriminate).
 assert(DSC:bs<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact ES|exact EC];discriminate).
 assert(DSSP:bs<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact ES|exact ESP];discriminate).
 assert(DCSP:bc<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact EC|exact ESP];discriminate).
 assert(NBR:~A br)by(unfold A;intuition congruence).
 assert(NBV:~A bv)by(unfold A;intuition congruence).
 assert(NBH:~A bh)by(unfold A;intuition congruence).
 assert(BSPA:forall mm,memory_updates A mb mm->forall ofs,0<=ofs<=8->(4|ofs)->Mem.valid_access mm Mint32 bsp ofs Writable).
 { intros mm U ofs B AL;apply(updates_access _ _ _ U);apply Mem.valid_access_freeable_any;split;[|exact AL].
   intros z Z;apply FSP;apply(scalar_inside12 ofs z B);exact Z. }

 assert(NOFUN:forall id,~In id(map fst rotate_decls)->e!id=None).
 { intros id NO;destruct(e!id)as[[b ty]|]eqn:L;[|reflexivity]. exfalso;apply NO.
   pose proof(DOM id b ty L)as IN;apply in_map with(f:=fst)in IN;exact IN. }
 destruct actual_getter_target as[gb[GS GF]];destruct actual_sine_target as[sinb[SS SD]];destruct actual_cosine_target as[cosb[CS CD]].
 assert(EG:e!S._stateGetNedToBodyEulers_i=None)by(apply NOFUN;unfold rotate_decls,rotfun;cbn;intuition discriminate).
 assert(ES0:e!S._pprz_itrig_sin=None)by(apply NOFUN;unfold rotate_decls,rotfun;cbn;intuition discriminate).
 assert(EC0:e!S._pprz_itrig_cos=None)by(apply NOFUN;unfold rotate_decls,rotfun;cbn;intuition discriminate).
 eapply internal_function_total with(e:=e)(m1:=ma)(m2:=mb).
 - unfold rotfun;cbn;repeat constructor;simpl;intuition discriminate.
 - apply Cexec.do_alloc_variables_complete;exact ALLOC.
 - apply Cexec.sem_bind_parameters_complete;exact BIND.
 - change(total ge Q(State rotfun(Ssequence(rot_stmt 0)(rotation_tail 1))k e mb)).
   apply sequence_total;apply do_total.
   change(total ge Q(ExprState rotfun(Eassign(Evar S._psi tint)(getter_call euty S._stateGetNedToBodyEulers_i S._psi)tint)(Kdo(Kseq(rotation_tail 1)k))e mb)).
   eapply getter_assignment_prefix_total with(lb:=bp)(fb:=gb)(fd:=S.f_stateGetNedToBodyEulers_i);try reflexivity;try eassumption.
   intros l0 L0.
   eapply state_getter_total_cont;[exact(WarmMemory.ready_state_symbol _ _ _ _ _ _ _ RMB)|exact(WarmMemory.ready_status _ _ _ _ _ _ _ RMB)|].
   intros mg FG;cbn[call_cont];apply return_to_caller_total.
   assert(UG:memory_updates A mb mg)by(eapply mu_call;[exact FG|constructor]).
   assert(AP:Mem.valid_access mg Mint32 bp 0 Writable)by(eapply updates_writable;[exact UG|exact FP|cbn;lia]).
   destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)AP)as[m1 SP].
   assert(U1:memory_updates A mb m1).
   { eapply updates_trans;[exact UG|eapply mu_store with(b:=bp);[unfold A;auto|exact SP|constructor]]. }
   assert(R1:warm_ready m1 ret src sb tb x y)by(eapply warm_ready_old_frame;[exact READY|apply GLOBAL;exact U1]).
   assert(YAW:Mem.load Mint32 mg sb 464=Some(Vint Int.zero)).
   { rewrite(old_frame_load mb mg Mint32 sb 464 FG(loaded_valid _ _ _ _ _ (WarmMemory.ready_yaw _ _ _ _ _ _ _ RMB)));exact(WarmMemory.ready_yaw _ _ _ _ _ _ _ RMB). }
   destruct(local_tint_lvalue ge e mg S._psi bp l0 EP L0)as[LT0[SL0 LV0]].
   eapply assignment_total with(b:=bp)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint Int.zero)(vc:=Vint Int.zero)(mf:=m1)(result:=Vint Int.zero).
   + exact SL0.
   + reflexivity.
   + destruct L0 as[EQ|EQ];subst l0;reflexivity.
   + exact LT0.
   + exact LV0.
   + apply getter_after_value;exact YAW.
   + reflexivity.
   + apply scalar_assign_loc;[change(4<=18446744073709551616);lia|exact SP].
   + apply do_value_total;apply skip_sequence_total.
     assert(PZERO:Mem.load Mint32 m1 bp 0=Some(Vint Int.zero))by(exact(Mem.load_store_same _ _ _ _ _ _ SP)).
     change(total ge Q(State rotfun(Ssequence(rot_stmt 1)(rotation_tail 2))k e m1)).
     apply sequence_total;apply do_total.
     change(total ge Q(ExprState rotfun(Eassign(Evar S._s_psi tint)(int_call S._pprz_itrig_sin S._psi)tint)(Kdo(Kseq(rotation_tail 2)k))e m1)).
     eapply int_call_assignment_prefix_total with(lb:=bs)(fb:=sinb)(ab:=bp)(fd:=S.f_pprz_itrig_sin)(a:=Int.zero);try reflexivity;try eassumption.
     * eapply deref_value;[reflexivity|reflexivity|change(4<=18446744073709551616);lia|exact PZERO].
     * intros l1 L1;eapply warm_sin_total_cont;[exact R1|].
       intros ms SF;cbn[call_cont];apply return_to_caller_total.
       assert(US:memory_updates A mb ms)by(eapply updates_trans;[exact U1|eapply mu_call;[exact SF|constructor]]).
       assert(AS:Mem.valid_access ms Mint32 bs 0 Writable)by(eapply updates_writable;[exact US|exact FS|cbn;lia]).
       destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)AS)as[m2 SZ].
       assert(U2:memory_updates A mb m2).
       { eapply updates_trans;[exact US|eapply mu_store with(b:=bs);[unfold A;auto|exact SZ|constructor]]. }
       assert(R2:warm_ready m2 ret src sb tb x y)by(eapply warm_ready_old_frame;[exact READY|apply GLOBAL;exact U2]).
       destruct(local_tint_lvalue ge e ms S._s_psi bs l1 ES L1)as[LT1[SL1 LV1]].
       eapply assignment_total with(b:=bs)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint Int.zero)(vc:=Vint Int.zero)(mf:=m2)(result:=Vint Int.zero).
       -- exact SL1.
       -- reflexivity.
       -- destruct L1 as[EQ|EQ];subst l1;reflexivity.
       -- exact LT1.
       -- exact LV1.
       -- constructor.
       -- reflexivity.
       -- apply scalar_assign_loc;[change(4<=18446744073709551616);lia|exact SZ].
       -- apply do_value_total;apply skip_sequence_total.
          assert(PZERO2:Mem.load Mint32 m2 bp 0=Some(Vint Int.zero)).
          { erewrite Mem.load_store_other by(exact SZ||(left;congruence)).
            rewrite(old_frame_load m1 ms Mint32 bp 0 SF(loaded_valid _ _ _ _ _ PZERO));exact PZERO. }
          change(total ge Q(State rotfun(Ssequence(rot_stmt 2)(rotation_tail 3))k e m2)).
          apply sequence_total;apply do_total.
          change(total ge Q(ExprState rotfun(Eassign(Evar S._c_psi tint)(int_call S._pprz_itrig_cos S._psi)tint)(Kdo(Kseq(rotation_tail 3)k))e m2)).
          eapply int_call_assignment_prefix_total with(lb:=bc)(fb:=cosb)(ab:=bp)(fd:=S.f_pprz_itrig_cos)(a:=Int.zero);try reflexivity;try eassumption.
          ++ eapply deref_value;[reflexivity|reflexivity|change(4<=18446744073709551616);lia|exact PZERO2].
          ++ intros l2 L2;eapply warm_cos_total_cont;[exact R2|].
             intros mc CF;cbn[call_cont];apply return_to_caller_total.
             assert(UC:memory_updates A mb mc)by(eapply updates_trans;[exact U2|eapply mu_call;[exact CF|constructor]]).
             assert(AC:Mem.valid_access mc Mint32 bc 0 Writable)by(eapply updates_writable;[exact UC|exact FC|cbn;lia]).
             destruct(Mem.valid_access_store _ _ _ _ (Vint(Int.repr 16383))AC)as[m3 CZ].
             assert(U3:memory_updates A mb m3).
             { eapply updates_trans;[exact UC|eapply mu_store with(b:=bc);[unfold A;auto|exact CZ|constructor]]. }
             destruct(local_tint_lvalue ge e mc S._c_psi bc l2 EC L2)as[LT2[SL2 LV2]].
             eapply assignment_total with(b:=bc)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint(Int.repr 16383))(vc:=Vint(Int.repr 16383))(mf:=m3)(result:=Vint(Int.repr 16383)).
             ** exact SL2.
             ** reflexivity.
             ** destruct L2 as[EQ|EQ];subst l2;reflexivity.
             ** exact LT2.
             ** exact LV2.
             ** constructor.
             ** reflexivity.
             ** apply scalar_assign_loc;[change(4<=18446744073709551616);lia|exact CZ].
             ** apply do_value_total;apply skip_sequence_total.
 assert(R3:warm_ready m3 ret src sb tb x y)by(eapply warm_ready_old_frame;[exact READY|apply GLOBAL;exact U3]).
 assert(SZERO:Mem.load Mint32 m2 bs 0=Some(Vint Int.zero))by(exact(Mem.load_store_same _ _ _ _ _ _ SZ)).
 assert(S3:Mem.load Mint32 m3 bs 0=Some(Vint Int.zero)).
 { erewrite Mem.load_store_other by(exact CZ||(left;congruence)).
   rewrite(old_frame_load m2 mc Mint32 bs 0 CF(loaded_valid _ _ _ _ _ SZERO));exact SZERO. }
 assert(C3:Mem.load Mint32 m3 bc 0=Some(Vint(Int.repr 16383)))by(exact(Mem.load_store_same _ _ _ _ _ _ CZ)).
 assert(PV3:Mem.load Mint64 m3 bv 0=Some(Vptr src(Ptrofs.repr 8)))by(rewrite(updates_load _ _ _ _ _ _ U3 VBV NBV);exact LV).
 pose proof(proj1(symbolic_rotation_arithmetic e m3 bv bs bc src x y EV ES EC PV3 S3 C3(WarmMemory.ready_x _ _ _ _ _ _ _ R3)(WarmMemory.ready_y _ _ _ _ _ _ _ R3)))as PHI.
 destruct(Mem.valid_access_store _ _ _ _ (Vint(warm_phi y))(BSPA m3 U3 0 ltac:(lia)ltac:(exists 0;lia)))as[m4 PH].
 assert(U4:memory_updates A mb m4).
 { eapply updates_trans;[exact U3|eapply mu_store with(b:=bsp);[unfold A;auto|exact PH|constructor]]. }
 assert(R4:warm_ready m4 ret src sb tb x y)by(eapply warm_ready_old_frame;[exact READY|apply GLOBAL;exact U4]).
 assert(PV4:Mem.load Mint64 m4 bv 0=Some(Vptr src(Ptrofs.repr 8)))by(rewrite(updates_load _ _ _ _ _ _ U4 VBV NBV);exact LV).
 assert(S4:Mem.load Mint32 m4 bs 0=Some(Vint Int.zero))by(erewrite Mem.load_store_other by(exact PH||(left;congruence));exact S3).
 assert(C4:Mem.load Mint32 m4 bc 0=Some(Vint(Int.repr 16383)))by(erewrite Mem.load_store_other by(exact PH||(left;congruence));exact C3).
 pose proof(proj2(symbolic_rotation_arithmetic e m4 bv bs bc src x y EV ES EC PV4 S4 C4(WarmMemory.ready_x _ _ _ _ _ _ _ R4)(WarmMemory.ready_y _ _ _ _ _ _ _ R4)))as THETA.
 destruct(Mem.valid_access_store _ _ _ _ (Vint(warm_theta x))(BSPA m4 U4 4 ltac:(lia)ltac:(exists 1;lia)))as[m5 TH].
 assert(U5:memory_updates A mb m5).
 { eapply updates_trans;[exact U4|eapply mu_store with(b:=bsp);[unfold A;auto|exact TH|constructor]]. }
 assert(H5:Mem.load Mint32 m5 bh 0=Some(Vint Int.zero))by(rewrite(updates_load _ _ _ _ _ _ U5 VBH NBH);exact LH).
 destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)(BSPA m5 U5 8 ltac:(lia)ltac:(exists 2;lia)))as[m6 SH].
 assert(U6:memory_updates A mb m6).
 { eapply updates_trans;[exact U5|eapply mu_store with(b:=bsp);[unfold A;auto|exact SH|constructor]]. }
 assert(R6:warm_ready m6 ret src sb tb x y)by(eapply warm_ready_old_frame;[exact READY|apply GLOBAL;exact U6]).
 assert(RES:Mem.load Mint64 m6 br 0=Some(Vptr ret Ptrofs.zero))by(rewrite(updates_load _ _ _ _ _ _ U6 VBR NBR);exact LR).
 assert(BY:Mem.loadbytes m6 bsp 0 12=Some (warm_rotation_bytes x y))by(eapply symbolic_packed_bytes;eauto).
 assert(LEN:Z.of_nat(length (warm_rotation_bytes x y))=12)by(vm_compute;reflexivity).
 assert(WRET:Mem.range_perm m6 ret 0(0+Z.of_nat(length (warm_rotation_bytes x y)))Cur Writable)by(rewrite LEN;exact(WarmMemory.ready_output_perm _ _ _ _ _ _ _ R6)).
 destruct(Mem.range_perm_storebytes m6 ret 0 (warm_rotation_bytes x y) WRET)as[m7 COPY].
 assert(NORET:ret<>bsp)by(intro EQ;subst;exact(FRESH S._sp bsp euty ESP VR)).

 assert(AC7:access_preserved mb m7).
 { intros ch b ofs p VA;eapply Mem.storebytes_valid_access_1;[exact COPY|apply(updates_access _ _ _ U6);exact VA]. }
 assert(FREEBODY:forall id b ty,e!id=Some(b,ty)->Mem.range_perm m7 b 0(sizeof ge ty)Cur Freeable).
 { intros id b ty LOOK;eapply range_perm_access_preserved;[exact AC7|exact(FREE id b ty LOOK)]. }
 destruct(free_environment ge e m7 SEP FREEBODY)as[mf[FF[LOADFREE ACCESSFREE]]].
 assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False)by(intros b VB id ty L;exact(FRESH id b ty L VB)).
 assert(FIN:total ge Q(Returnstate Vundef(call_cont k)mf)).
 { apply END.
   - rewrite(free_environment_bytes_frame ge e m7 mf FF ret 0 12)by(apply OUT;exact VR).
     pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ COPY)as B;rewrite LEN in B;exact B.
   - intros ch b ofs p VA.
     assert(VB:Mem.valid_block m b)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|destruct p;constructor]).
     apply ACCESSFREE;[apply OUT;exact VB|apply AC7;apply(old_frame_access _ _ FSTACK);exact VA].
   - eapply Mem.unchanged_on_trans;[apply old_frame_any;apply GLOBAL;exact U6|].
     eapply Mem.unchanged_on_trans.
     + eapply Mem.storebytes_unchanged_on;[exact COPY|intros z B[V NE];apply NE;reflexivity].
     + eapply free_environment_frame;[exact FF|].
       intros id b ty L z[V NE];exact(FRESH id b ty L V). }
 { change(total ge Q(State rotfun(Ssequence(rot_stmt 3)(rotation_tail 4))k e m3)).
 apply sequence_total;apply do_total.
 eapply assignment_total with(b:=bsp)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint(warm_phi y))(vc:=Vint(warm_phi y))(mf:=m4)(result:=Vint(warm_phi y));try reflexivity.
 - replace Ptrofs.zero with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 0))by(apply Ptrofs.add_zero_l);simple_lv.
 - exact PHI.
 - apply scalar_assign_loc;[change(4<=18446744073709551616);lia|exact PH].
 - apply do_value_total;apply skip_sequence_total.
   change(total ge Q(State rotfun(Ssequence(rot_stmt 4)(rotation_tail 5))k e m4)).
   apply sequence_total;apply do_total.
   eapply assignment_total with(b:=bsp)(ofs:=Ptrofs.repr 4)(bf:=Full)(v:=Vint(warm_theta x))(vc:=Vint(warm_theta x))(mf:=m5)(result:=Vint(warm_theta x));try reflexivity.
   + replace(Ptrofs.repr 4)with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 4))by(apply Ptrofs.add_zero_l);simple_lv.
   + exact THETA.
   + apply scalar_assign_loc;[change(8<=18446744073709551616);lia|exact TH].
   + apply do_value_total;apply skip_sequence_total.
     change(total ge Q(State rotfun(Ssequence(rot_stmt 5)(rotation_tail 6))k e m5)).
     apply sequence_total;apply do_total.
     eapply assignment_total with(b:=bsp)(ofs:=Ptrofs.repr 8)(bf:=Full)(v:=Vint Int.zero)(vc:=Vint Int.zero)(mf:=m6)(result:=Vint Int.zero);try reflexivity.
     * replace(Ptrofs.repr 8)with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 8))by(apply Ptrofs.add_zero_l);simple_lv.
     * simple_rv.
     * apply scalar_assign_loc;[change(12<=18446744073709551616);lia|exact SH].
     * apply do_value_total;apply skip_sequence_total.
       change(total ge Q(State rotfun(Ssequence(rot_stmt 6)(rotation_tail 7))k e m6)).
       apply sequence_total;apply do_total.
       eapply assignment_total with(b:=ret)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vptr bsp Ptrofs.zero)(vc:=Vptr bsp Ptrofs.zero)(mf:=m7)(result:=Vptr bsp Ptrofs.zero);try reflexivity.
       -- simple_lv.
       -- simple_rv.
       -- eapply assign_loc_copy with(bytes:=warm_rotation_bytes x y).
          ++ reflexivity.
          ++ rewrite ge_ce;change(4|0);exists 0;reflexivity.
          ++ rewrite ge_ce;change(4|0);exists 0;reflexivity.
          ++ left;congruence.
          ++ rewrite ge_ce;exact BY.
          ++ exact COPY.
       -- apply do_value_total;apply skip_sequence_total.
          apply return_none_total with(mf:=mf);[exact FF|exact FIN]. }
Qed.
 
Print Assumptions warm_rotation_total_cont.
