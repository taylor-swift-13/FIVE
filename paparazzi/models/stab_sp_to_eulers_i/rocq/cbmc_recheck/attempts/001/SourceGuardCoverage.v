From Stdlib Require Import List ZArith Lia Bool String FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Determinism Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter AttitudeRotate AttitudeEntry.
From StabWarmSupport Require Import WarmMemory WarmFrame WarmGetter WarmState WarmCosPreparation RotationCalls RotationTotal EntryControl EntryTotal CallPrefix CallComma.
Import ListNotations.
Open Scope Z_scope.
Local Open Scope string_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

From StabCbmcAttempt001 Require Import SourceControlFoundation.
From StabCbmcAttempt001 Require Import SourceControlCos.

Module Replay.

From compcert Require Import Floats.



Theorem cos_zero_total_cont : forall (ge:Csem.genv) Q k m table bsin lookup,
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf ->
   total ge Q(Returnstate(Vint(lookup 6433))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_cos)[Vint Int.zero]k m).
Proof.
 intros ge Q k m table bsin lookup TABLESYM SINSYM SINDEF TABLE END. all: control_auto.
 destruct(Mem.alloc m 0 4)as[m1 local]eqn:ALLOC. all: control_auto.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;control_auto;exact ALLOC). all: control_auto.
 assert(TVALID:Mem.valid_block m table). all: control_auto.
 { eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;
   [eapply Mem.load_valid_access;control_auto;apply(TABLE 0);control_auto;lia|constructor]. all: control_auto. }
 assert(NE:table<>local)by(congruence). all: control_auto.
 assert(VAF:Mem.valid_access m1 Mint32 local 0 Freeable). all: control_auto.
 { eapply Mem.valid_access_alloc_same;control_auto;[exact ALLOC|lia|cbn;control_auto;lia|exists 0;control_auto;reflexivity]. all: control_auto. }
 assert(VAW:Mem.valid_access m1 Mint32 local 0 Writable)by(eapply Mem.valid_access_freeable_any;control_auto;exact VAF). all: control_auto.
 destruct(Mem.valid_access_store _ _ _ _(Vint Int.zero)VAW)as[m2 STORE]. all: control_auto.
 assert(LOAD:Mem.load Mint32 m2 local 0=Some(Vint Int.zero))by exact(Mem.load_store_same _ _ _ _ _ _ STORE). all: control_auto.
 assert(LOCAL:Mem.valid_block m2 local). all: control_auto.
 { eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;[eapply Mem.load_valid_access;control_auto;exact LOAD|constructor]. all: control_auto. }
 assert(PERM:Mem.range_perm m2 local 0 4 Cur Freeable). all: control_auto.
 { intros ofs RANGE;control_auto;eapply Mem.perm_store_1;control_auto;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. all: control_auto. }
 assert(TABLE2:forall n,0<=n<6434 ->Mem.load Mint16signed m2 table(2*n)=Some(Vint(lookup n))). all: control_auto.
 { intros n NB;control_auto;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto. all: control_auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID;control_auto;apply TABLE;control_auto;exact NB. all: control_auto. }
 eapply internal_function_total with(e:=angle_env local)(m1:=m1)(m2:=m2). all: control_auto.
 - cbn[S.f_pprz_itrig_cos fn_params fn_vars var_names];control_auto;repeat constructor;control_auto;cbn;control_auto;auto. all: control_auto.
 - change(Cexec.do_alloc_variables ge empty_env m[(S._angle,tint)]=(angle_env local,m1)). all: control_auto.
   cbn[Cexec.do_alloc_variables]. all: control_auto.
   change(match Mem.alloc m 0 4 with |(mm,bb)=>(PTree.set S._angle(bb,tint)empty_env,mm)end=(angle_env local,m1)). all: control_auto.
   rewrite ALLOC;control_auto;reflexivity. all: control_auto.
 - apply bind_angle;control_auto;exact STORE. all: control_auto.
 - rewrite cos_call_shape;control_auto;apply return_start_total. all: control_auto.
   apply cos_call_preparation_total with(bsin:=bsin);control_auto;auto. all: control_auto.
   apply sin_entry_total_cont with(table:=table)(lookup:=lookup);control_auto;auto. all: control_auto.
   + change(0<=6433<=6433);control_auto;lia. all: control_auto.
   + intros ms SINFRAME. all: control_auto.
     change(total ge Q(Returnstate(Vint(lookup 6433))
       (Kcall S.f_pprz_itrig_cos(angle_env local)(fun x=>x)tint(Kreturn k))ms)). all: control_auto.
     apply return_to_caller_total. all: control_auto.
     assert(PERMS:Mem.range_perm ms local 0 4 Cur Freeable). all: control_auto.
     { intros ofs RANGE;control_auto;eapply Mem.perm_unchanged_on;control_auto;[exact SINFRAME|exact LOCAL|apply PERM;control_auto;exact RANGE]. all: control_auto. }
     destruct(Mem.range_perm_free _ _ _ _ PERMS)as[mf FREE]. all: control_auto.
     apply return_value_total with(res:=Vint(lookup 6433))(mf:=mf). all: control_auto.
     * reflexivity. all: control_auto.
     * rewrite angle_env_blocks;control_auto;cbn[Mem.free_list];control_auto;rewrite FREE;control_auto;reflexivity. all: control_auto.
     * apply END. all: control_auto.
       eapply Mem.unchanged_on_trans with(m2:=m1);control_auto;[eapply Mem.alloc_unchanged_on;control_auto;exact ALLOC|]. all: control_auto.
       eapply Mem.unchanged_on_trans with(m2:=m2). all: control_auto.
       -- eapply Mem.store_unchanged_on;control_auto;[exact STORE|intros;control_auto;exact FRESH]. all: control_auto.
       -- eapply Mem.unchanged_on_trans with(m2:=ms). all: control_auto.
          ++ eapply Mem.unchanged_on_implies;control_auto;[exact SINFRAME|]. all: control_auto. intros b ofs OLD VALID;control_auto;exact VALID. all: control_auto.
          ++ eapply Mem.free_unchanged_on;control_auto;[exact FREE|intros;control_auto;exact FRESH]. all: control_auto.
Qed.

Lemma assignment_total : forall ge Q f, forall {CF:WarmFunction f}, forall e m k l r ty b ofs bf v vc mf result,
 simple l=true ->simple r=true ->core_expr(Eassign l r ty)=true ->
 typeof l=ty ->eval_simple_lvalue ge e m l b ofs bf ->eval_simple_rvalue ge e m r v ->
 sem_cast v(typeof r)ty m=Some vc ->assign_loc ge ty m b ofs bf vc E0 mf result ->
 total ge Q(ExprState f(Eval result ty)k e mf) ->
 total ge Q(ExprState f(Eassign l r ty)k e m).
Proof.
 intros ge Q f CF e m k l r ty b ofs bf v vc mf result SL SR CORE LT LV RV CAST STORE END. all: control_auto.
 eapply flat_prefix_total. all: control_auto.
 - cbn[flat_expr]. all: control_auto. rewrite SL,SR;control_auto;reflexivity. all: control_auto.
 - exact CORE. all: control_auto.
 - eapply assignment_value;control_auto;eauto. all: control_auto.
 - exact END. all: control_auto.
Qed.

Lemma warm_sin_total_cont Q k m ret src sb tb x y :
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.unchanged_on(old_region m)m mf ->total ge Q(Returnstate(Vint Int.zero)(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_sin)[Vint Int.zero]k m).
Proof.
 intros READY END. all: control_auto.
 assert(ZERO:actual_lookup 0=Int.zero). all: control_auto.
 { pose proof(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY 0 ltac:(lia))as A. all: control_auto.
   change(Mem.load Mint16signed m tb 0=Some(Vint(actual_lookup 0)))in A. all: control_auto.
   rewrite(WarmMemory.ready_table_zero _ _ _ _ _ _ _ READY)in A;control_auto;congruence. all: control_auto. }
 eapply sin_entry_total_cont with(table:=tb)(lookup:=actual_lookup). all: control_auto.
 - rewrite Int.signed_zero;control_auto;lia. all: control_auto.
 - exact(WarmMemory.ready_table_symbol _ _ _ _ _ _ _ READY). all: control_auto.
 - exact(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY). all: control_auto.
 - intros mf F;control_auto;change(total ge Q(Returnstate(Vint(actual_lookup 0))(call_cont k)mf)). all: control_auto.
   rewrite ZERO;control_auto;apply END;control_auto;exact F. all: control_auto.
Qed.

Lemma warm_cos_total_cont Q k m ret src sb tb x y :
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.unchanged_on(old_region m)m mf ->total ge Q(Returnstate(Vint(Int.repr 16383))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_cos)[Vint Int.zero]k m).
Proof.
 intros READY END. all: control_auto.
 assert(LAST:actual_lookup 6433=Int.repr 16383). all: control_auto.
 { pose proof(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY 6433 ltac:(lia))as A. all: control_auto.
   change(Mem.load Mint16signed m tb 12866=Some(Vint(actual_lookup 6433)))in A. all: control_auto.
   rewrite(WarmMemory.ready_table_end _ _ _ _ _ _ _ READY)in A;control_auto;congruence. all: control_auto. }
 destruct actual_sine_target as[bsin[SYMBOL FN]]. all: control_auto.
 eapply cos_zero_total_cont with(table:=tb)(bsin:=bsin)(lookup:=actual_lookup). all: control_auto.
 - exact(WarmMemory.ready_table_symbol _ _ _ _ _ _ _ READY). all: control_auto.
 - exact SYMBOL. all: control_auto.
 - exact FN. all: control_auto.
 - exact(WarmMemory.ready_table_all _ _ _ _ _ _ _ READY). all: control_auto.
 - intros mf F;control_auto;rewrite LAST;control_auto;apply END;control_auto;exact F. all: control_auto.
Qed.

Theorem warm_rotation_total_cont : forall Q k m ret src sb tb x y,
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.loadbytes mf ret 0 12=Some(warm_rotation_bytes x y) ->
 access_preserved m mf ->Mem.unchanged_on(fun b _=>Mem.valid_block m b /\b<>ret)m mf ->
 total ge Q(Returnstate Vundef(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_stab_sp_rotate_i)
 [Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]k m).
Proof.
 intros Q k m ret src sb tb x y READY END. all: control_auto.
 destruct(rotate_stack_exists m ret src)as[e[ma[mb[br[bv[bh[bsp[bp[bs[bc STACK]]]]]]]]]]. all: control_auto.
 destruct STACK as[ALLOC BIND ER EV EH ESP EP ES EC FRESH FREE SEP DOM LR LV LH FSTACK]. all: control_auto.
 set(A:=fun b=>b=bp\/b=bs\/b=bc\/b=bsp). all: control_auto.
 assert(AFRESH:forall b,A b->~Mem.valid_block m b). all: control_auto.
 { intros b IN;control_auto;unfold A in IN;control_auto;destruct IN as [H|[H|[H|H]]];control_auto;subst b;control_auto;eapply FRESH;control_auto;eauto. all: control_auto. }
 assert(GLOBAL:forall mm,memory_updates A mb mm ->Mem.unchanged_on(old_region m)m mm). all: control_auto.
 { intros mm U;control_auto;eapply Mem.unchanged_on_trans;control_auto;[exact FSTACK|]. all: control_auto.
   eapply updates_frame;control_auto;[exact U|intros b IN z;control_auto;exact(AFRESH b IN)]. all: control_auto. }
 assert(RMB:warm_ready mb ret src sb tb x y)by(eapply warm_ready_old_frame;control_auto;eauto). all: control_auto.
 assert(FP:Mem.range_perm mb bp 0 4 Cur Freeable)by(exact(FREE S._psi bp tint EP)). all: control_auto.
 assert(FS:Mem.range_perm mb bs 0 4 Cur Freeable)by(exact(FREE S._s_psi bs tint ES)). all: control_auto.
 assert(FC:Mem.range_perm mb bc 0 4 Cur Freeable)by(exact(FREE S._c_psi bc tint EC)). all: control_auto.
 assert(FSP:Mem.range_perm mb bsp 0 12 Cur Freeable). all: control_auto.
 { pose proof(FREE S._sp bsp euty ESP)as H;control_auto;rewrite ge_ce in H;control_auto;exact H. all: control_auto. }
 assert(VR:Mem.valid_block m ret). all: control_auto.
 { pose proof(WarmMemory.ready_valid _ _ _ _ _ _ _ READY)as V;control_auto;inversion V;control_auto;assumption. all: control_auto. }
 assert(VBR:Mem.valid_block mb br)by(eapply loaded_valid;control_auto;exact LR). all: control_auto.
 assert(VBV:Mem.valid_block mb bv)by(eapply loaded_valid;control_auto;exact LV). all: control_auto.
 assert(VBH:Mem.valid_block mb bh)by(eapply loaded_valid;control_auto;exact LH). all: control_auto.
 assert(DRP:br<>bp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact ER|exact EP];control_auto;discriminate). all: control_auto.
 assert(DRS:br<>bs)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact ER|exact ES];control_auto;discriminate). all: control_auto.
 assert(DRC:br<>bc)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact ER|exact EC];control_auto;discriminate). all: control_auto.
 assert(DRSP:br<>bsp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact ER|exact ESP];control_auto;discriminate). all: control_auto.
 assert(DVP:bv<>bp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EV|exact EP];control_auto;discriminate). all: control_auto.
 assert(DVS:bv<>bs)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EV|exact ES];control_auto;discriminate). all: control_auto.
 assert(DVC:bv<>bc)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EV|exact EC];control_auto;discriminate). all: control_auto.
 assert(DVSP:bv<>bsp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EV|exact ESP];control_auto;discriminate). all: control_auto.
 assert(DHP:bh<>bp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EH|exact EP];control_auto;discriminate). all: control_auto.
 assert(DHS:bh<>bs)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EH|exact ES];control_auto;discriminate). all: control_auto.
 assert(DHC:bh<>bc)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EH|exact EC];control_auto;discriminate). all: control_auto.
 assert(DHSP:bh<>bsp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EH|exact ESP];control_auto;discriminate). all: control_auto.
 assert(DPS:bp<>bs)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EP|exact ES];control_auto;discriminate). all: control_auto.
 assert(DPC:bp<>bc)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EP|exact EC];control_auto;discriminate). all: control_auto.
 assert(DSC:bs<>bc)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact ES|exact EC];control_auto;discriminate). all: control_auto.
 assert(DSSP:bs<>bsp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact ES|exact ESP];control_auto;discriminate). all: control_auto.
 assert(DCSP:bc<>bsp)by(eapply stack_environment_distinct;control_auto;[exact SEP| |exact EC|exact ESP];control_auto;discriminate). all: control_auto.
 assert(NBR:~A br)by(unfold A;control_auto;intuition congruence). all: control_auto.
 assert(NBV:~A bv)by(unfold A;control_auto;intuition congruence). all: control_auto.
 assert(NBH:~A bh)by(unfold A;control_auto;intuition congruence). all: control_auto.
 assert(BSPA:forall mm,memory_updates A mb mm->forall ofs,0<=ofs<=8->(4|ofs)->Mem.valid_access mm Mint32 bsp ofs Writable). all: control_auto.
 { intros mm U ofs B AL;control_auto;apply(updates_access _ _ _ U);control_auto;apply Mem.valid_access_freeable_any;control_auto;split;control_auto;[|exact AL]. all: control_auto.
   intros z Z;control_auto;apply FSP;control_auto;apply(scalar_inside12 ofs z B);control_auto;exact Z. all: control_auto. }

 assert(NOFUN:forall id,~In id(map fst rotate_decls)->e!id=None). all: control_auto.
 { intros id NO;control_auto;destruct(e!id)as[[b ty]|]eqn:L;control_auto;[|reflexivity]. all: control_auto. exfalso;control_auto;apply NO. all: control_auto.
   pose proof(DOM id b ty L)as IN;control_auto;apply in_map with(f:=fst)in IN;control_auto;exact IN. all: control_auto. }
 destruct actual_getter_target as[gb[GS GF]];control_auto;destruct actual_sine_target as[sinb[SS SD]];control_auto;destruct actual_cosine_target as[cosb[CS CD]]. all: control_auto.
 assert(EG:e!S._stateGetNedToBodyEulers_i=None)by(apply NOFUN;control_auto;unfold rotate_decls,rotfun;control_auto;cbn;control_auto;intuition discriminate). all: control_auto.
 assert(ES0:e!S._pprz_itrig_sin=None)by(apply NOFUN;control_auto;unfold rotate_decls,rotfun;control_auto;cbn;control_auto;intuition discriminate). all: control_auto.
 assert(EC0:e!S._pprz_itrig_cos=None)by(apply NOFUN;control_auto;unfold rotate_decls,rotfun;control_auto;cbn;control_auto;intuition discriminate). all: control_auto.
 eapply internal_function_total with(e:=e)(m1:=ma)(m2:=mb). all: control_auto.
 - unfold rotfun;control_auto;cbn;control_auto;repeat constructor;control_auto;simpl;control_auto;intuition discriminate. all: control_auto.
 - apply Cexec.do_alloc_variables_complete;control_auto;exact ALLOC. all: control_auto.
 - apply Cexec.sem_bind_parameters_complete;control_auto;exact BIND. all: control_auto.
 - change(total ge Q(State rotfun(Ssequence(rot_stmt 0)(rotation_tail 1))k e mb)). all: control_auto.
   apply sequence_total;control_auto;apply do_total. all: control_auto.
   change(total ge Q(ExprState rotfun(Eassign(Evar S._psi tint)(getter_call euty S._stateGetNedToBodyEulers_i S._psi)tint)(Kdo(Kseq(rotation_tail 1)k))e mb)). all: control_auto.
   eapply getter_assignment_prefix_total with(lb:=bp)(fb:=gb)(fd:=S.f_stateGetNedToBodyEulers_i);control_auto;try reflexivity;control_auto;try eassumption. all: control_auto.
   intros l0 L0. all: control_auto.
   eapply state_getter_total_cont;control_auto;[exact(WarmMemory.ready_state_symbol _ _ _ _ _ _ _ RMB)|exact(WarmMemory.ready_status _ _ _ _ _ _ _ RMB)|]. all: control_auto.
   intros mg FG;control_auto;cbn[call_cont];control_auto;apply return_to_caller_total. all: control_auto.
   assert(UG:memory_updates A mb mg)by(eapply mu_call;control_auto;[exact FG|constructor]). all: control_auto.
   assert(AP:Mem.valid_access mg Mint32 bp 0 Writable)by(eapply updates_writable;control_auto;[exact UG|exact FP|cbn;control_auto;lia]). all: control_auto.
   destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)AP)as[m1 SP]. all: control_auto.
   assert(U1:memory_updates A mb m1). all: control_auto.
   { eapply updates_trans;control_auto;[exact UG|eapply mu_store with(b:=bp);control_auto;[unfold A;control_auto;auto|exact SP|constructor]]. all: control_auto. }
   assert(R1:warm_ready m1 ret src sb tb x y)by(eapply warm_ready_old_frame;control_auto;[exact READY|apply GLOBAL;control_auto;exact U1]). all: control_auto.
   assert(YAW:Mem.load Mint32 mg sb 464=Some(Vint Int.zero)). all: control_auto.
   { rewrite(old_frame_load mb mg Mint32 sb 464 FG(loaded_valid _ _ _ _ _ (WarmMemory.ready_yaw _ _ _ _ _ _ _ RMB)));control_auto;exact(WarmMemory.ready_yaw _ _ _ _ _ _ _ RMB). all: control_auto. }
   destruct(local_tint_lvalue ge e mg S._psi bp l0 EP L0)as[LT0[SL0 LV0]]. all: control_auto.
   eapply assignment_total with(b:=bp)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint Int.zero)(vc:=Vint Int.zero)(mf:=m1)(result:=Vint Int.zero). all: control_auto.
   + exact SL0. all: control_auto.
   + reflexivity. all: control_auto.
   + destruct L0 as[EQ|EQ];control_auto;subst l0;control_auto;reflexivity. all: control_auto.
   + exact LT0. all: control_auto.
   + exact LV0. all: control_auto.
   + apply getter_after_value;control_auto;exact YAW. all: control_auto.
   + reflexivity. all: control_auto.
   + apply scalar_assign_loc;control_auto;[change(4<=18446744073709551616);control_auto;lia|exact SP]. all: control_auto.
   + apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
     assert(PZERO:Mem.load Mint32 m1 bp 0=Some(Vint Int.zero))by(exact(Mem.load_store_same _ _ _ _ _ _ SP)). all: control_auto.
     change(total ge Q(State rotfun(Ssequence(rot_stmt 1)(rotation_tail 2))k e m1)). all: control_auto.
     apply sequence_total;control_auto;apply do_total. all: control_auto.
     change(total ge Q(ExprState rotfun(Eassign(Evar S._s_psi tint)(int_call S._pprz_itrig_sin S._psi)tint)(Kdo(Kseq(rotation_tail 2)k))e m1)). all: control_auto.
     eapply int_call_assignment_prefix_total with(lb:=bs)(fb:=sinb)(ab:=bp)(fd:=S.f_pprz_itrig_sin)(a:=Int.zero);control_auto;try reflexivity;control_auto;try eassumption. all: control_auto.
     * eapply deref_value;control_auto;[reflexivity|reflexivity|change(4<=18446744073709551616);control_auto;lia|exact PZERO]. all: control_auto.
     * intros l1 L1;control_auto;eapply warm_sin_total_cont;control_auto;[exact R1|]. all: control_auto.
       intros ms SF;control_auto;cbn[call_cont];control_auto;apply return_to_caller_total. all: control_auto.
       assert(US:memory_updates A mb ms)by(eapply updates_trans;control_auto;[exact U1|eapply mu_call;control_auto;[exact SF|constructor]]). all: control_auto.
       assert(AS:Mem.valid_access ms Mint32 bs 0 Writable)by(eapply updates_writable;control_auto;[exact US|exact FS|cbn;control_auto;lia]). all: control_auto.
       destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)AS)as[m2 SZ]. all: control_auto.
       assert(U2:memory_updates A mb m2). all: control_auto.
       { eapply updates_trans;control_auto;[exact US|eapply mu_store with(b:=bs);control_auto;[unfold A;control_auto;auto|exact SZ|constructor]]. all: control_auto. }
       assert(R2:warm_ready m2 ret src sb tb x y)by(eapply warm_ready_old_frame;control_auto;[exact READY|apply GLOBAL;control_auto;exact U2]). all: control_auto.
       destruct(local_tint_lvalue ge e ms S._s_psi bs l1 ES L1)as[LT1[SL1 LV1]]. all: control_auto.
       eapply assignment_total with(b:=bs)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint Int.zero)(vc:=Vint Int.zero)(mf:=m2)(result:=Vint Int.zero). all: control_auto.
       -- exact SL1. all: control_auto.
       -- reflexivity. all: control_auto.
       -- destruct L1 as[EQ|EQ];control_auto;subst l1;control_auto;reflexivity. all: control_auto.
       -- exact LT1. all: control_auto.
       -- exact LV1. all: control_auto.
       -- constructor. all: control_auto.
       -- reflexivity. all: control_auto.
       -- apply scalar_assign_loc;control_auto;[change(4<=18446744073709551616);control_auto;lia|exact SZ]. all: control_auto.
       -- apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
          assert(PZERO2:Mem.load Mint32 m2 bp 0=Some(Vint Int.zero)). all: control_auto.
          { erewrite Mem.load_store_other by(exact SZ||(left;control_auto;congruence)). all: control_auto.
            rewrite(old_frame_load m1 ms Mint32 bp 0 SF(loaded_valid _ _ _ _ _ PZERO));control_auto;exact PZERO. all: control_auto. }
          change(total ge Q(State rotfun(Ssequence(rot_stmt 2)(rotation_tail 3))k e m2)). all: control_auto.
          apply sequence_total;control_auto;apply do_total. all: control_auto.
          change(total ge Q(ExprState rotfun(Eassign(Evar S._c_psi tint)(int_call S._pprz_itrig_cos S._psi)tint)(Kdo(Kseq(rotation_tail 3)k))e m2)). all: control_auto.
          eapply int_call_assignment_prefix_total with(lb:=bc)(fb:=cosb)(ab:=bp)(fd:=S.f_pprz_itrig_cos)(a:=Int.zero);control_auto;try reflexivity;control_auto;try eassumption. all: control_auto.
          ++ eapply deref_value;control_auto;[reflexivity|reflexivity|change(4<=18446744073709551616);control_auto;lia|exact PZERO2]. all: control_auto.
          ++ intros l2 L2;control_auto;eapply warm_cos_total_cont;control_auto;[exact R2|]. all: control_auto.
             intros mc CF;control_auto;cbn[call_cont];control_auto;apply return_to_caller_total. all: control_auto.
             assert(UC:memory_updates A mb mc)by(eapply updates_trans;control_auto;[exact U2|eapply mu_call;control_auto;[exact CF|constructor]]). all: control_auto.
             assert(AC:Mem.valid_access mc Mint32 bc 0 Writable)by(eapply updates_writable;control_auto;[exact UC|exact FC|cbn;control_auto;lia]). all: control_auto.
             destruct(Mem.valid_access_store _ _ _ _ (Vint(Int.repr 16383))AC)as[m3 CZ]. all: control_auto.
             assert(U3:memory_updates A mb m3). all: control_auto.
             { eapply updates_trans;control_auto;[exact UC|eapply mu_store with(b:=bc);control_auto;[unfold A;control_auto;auto|exact CZ|constructor]]. all: control_auto. }
             destruct(local_tint_lvalue ge e mc S._c_psi bc l2 EC L2)as[LT2[SL2 LV2]]. all: control_auto.
             eapply assignment_total with(b:=bc)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint(Int.repr 16383))(vc:=Vint(Int.repr 16383))(mf:=m3)(result:=Vint(Int.repr 16383)). all: control_auto.
             ** exact SL2. all: control_auto.
             ** reflexivity. all: control_auto.
             ** destruct L2 as[EQ|EQ];control_auto;subst l2;control_auto;reflexivity. all: control_auto.
             ** exact LT2. all: control_auto.
             ** exact LV2. all: control_auto.
             ** constructor. all: control_auto.
             ** reflexivity. all: control_auto.
             ** apply scalar_assign_loc;control_auto;[change(4<=18446744073709551616);control_auto;lia|exact CZ]. all: control_auto.
             ** apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
 assert(R3:warm_ready m3 ret src sb tb x y)by(eapply warm_ready_old_frame;control_auto;[exact READY|apply GLOBAL;control_auto;exact U3]). all: control_auto.
 assert(SZERO:Mem.load Mint32 m2 bs 0=Some(Vint Int.zero))by(exact(Mem.load_store_same _ _ _ _ _ _ SZ)). all: control_auto.
 assert(S3:Mem.load Mint32 m3 bs 0=Some(Vint Int.zero)). all: control_auto.
 { erewrite Mem.load_store_other by(exact CZ||(left;control_auto;congruence)). all: control_auto.
   rewrite(old_frame_load m2 mc Mint32 bs 0 CF(loaded_valid _ _ _ _ _ SZERO));control_auto;exact SZERO. all: control_auto. }
 assert(C3:Mem.load Mint32 m3 bc 0=Some(Vint(Int.repr 16383)))by(exact(Mem.load_store_same _ _ _ _ _ _ CZ)). all: control_auto.
 assert(PV3:Mem.load Mint64 m3 bv 0=Some(Vptr src(Ptrofs.repr 8)))by(rewrite(updates_load _ _ _ _ _ _ U3 VBV NBV);control_auto;exact LV). all: control_auto.
 pose proof(proj1(symbolic_rotation_arithmetic e m3 bv bs bc src x y EV ES EC PV3 S3 C3(WarmMemory.ready_x _ _ _ _ _ _ _ R3)(WarmMemory.ready_y _ _ _ _ _ _ _ R3)))as PHI. all: control_auto.
 destruct(Mem.valid_access_store _ _ _ _ (Vint(warm_phi y))(BSPA m3 U3 0 ltac:(lia)ltac:(exists 0;control_auto;lia)))as[m4 PH]. all: control_auto.
 assert(U4:memory_updates A mb m4). all: control_auto.
 { eapply updates_trans;control_auto;[exact U3|eapply mu_store with(b:=bsp);control_auto;[unfold A;control_auto;auto|exact PH|constructor]]. all: control_auto. }
 assert(R4:warm_ready m4 ret src sb tb x y)by(eapply warm_ready_old_frame;control_auto;[exact READY|apply GLOBAL;control_auto;exact U4]). all: control_auto.
 assert(PV4:Mem.load Mint64 m4 bv 0=Some(Vptr src(Ptrofs.repr 8)))by(rewrite(updates_load _ _ _ _ _ _ U4 VBV NBV);control_auto;exact LV). all: control_auto.
 assert(S4:Mem.load Mint32 m4 bs 0=Some(Vint Int.zero))by(erewrite Mem.load_store_other by(exact PH||(left;control_auto;congruence));control_auto;exact S3). all: control_auto.
 assert(C4:Mem.load Mint32 m4 bc 0=Some(Vint(Int.repr 16383)))by(erewrite Mem.load_store_other by(exact PH||(left;control_auto;congruence));control_auto;exact C3). all: control_auto.
 pose proof(proj2(symbolic_rotation_arithmetic e m4 bv bs bc src x y EV ES EC PV4 S4 C4(WarmMemory.ready_x _ _ _ _ _ _ _ R4)(WarmMemory.ready_y _ _ _ _ _ _ _ R4)))as THETA. all: control_auto.
 destruct(Mem.valid_access_store _ _ _ _ (Vint(warm_theta x))(BSPA m4 U4 4 ltac:(lia)ltac:(exists 1;control_auto;lia)))as[m5 TH]. all: control_auto.
 assert(U5:memory_updates A mb m5). all: control_auto.
 { eapply updates_trans;control_auto;[exact U4|eapply mu_store with(b:=bsp);control_auto;[unfold A;control_auto;auto|exact TH|constructor]]. all: control_auto. }
 assert(H5:Mem.load Mint32 m5 bh 0=Some(Vint Int.zero))by(rewrite(updates_load _ _ _ _ _ _ U5 VBH NBH);control_auto;exact LH). all: control_auto.
 destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)(BSPA m5 U5 8 ltac:(lia)ltac:(exists 2;control_auto;lia)))as[m6 SH]. all: control_auto.
 assert(U6:memory_updates A mb m6). all: control_auto.
 { eapply updates_trans;control_auto;[exact U5|eapply mu_store with(b:=bsp);control_auto;[unfold A;control_auto;auto|exact SH|constructor]]. all: control_auto. }
 assert(R6:warm_ready m6 ret src sb tb x y)by(eapply warm_ready_old_frame;control_auto;[exact READY|apply GLOBAL;control_auto;exact U6]). all: control_auto.
 assert(RES:Mem.load Mint64 m6 br 0=Some(Vptr ret Ptrofs.zero))by(rewrite(updates_load _ _ _ _ _ _ U6 VBR NBR);control_auto;exact LR). all: control_auto.
 assert(BY:Mem.loadbytes m6 bsp 0 12=Some (warm_rotation_bytes x y))by(eapply symbolic_packed_bytes;control_auto;eauto). all: control_auto.
 assert(LEN:Z.of_nat(length (warm_rotation_bytes x y))=12)by(vm_compute;control_auto;reflexivity). all: control_auto.
 assert(WRET:Mem.range_perm m6 ret 0(0+Z.of_nat(length (warm_rotation_bytes x y)))Cur Writable)by(rewrite LEN;control_auto;exact(WarmMemory.ready_output_perm _ _ _ _ _ _ _ R6)). all: control_auto.
 destruct(Mem.range_perm_storebytes m6 ret 0 (warm_rotation_bytes x y) WRET)as[m7 COPY]. all: control_auto.
 assert(NORET:ret<>bsp)by(intro EQ;control_auto;subst;control_auto;exact(FRESH S._sp bsp euty ESP VR)). all: control_auto.

 assert(AC7:access_preserved mb m7). all: control_auto.
 { intros ch b ofs p VA;control_auto;eapply Mem.storebytes_valid_access_1;control_auto;[exact COPY|apply(updates_access _ _ _ U6);control_auto;exact VA]. all: control_auto. }
 assert(FREEBODY:forall id b ty,e!id=Some(b,ty)->Mem.range_perm m7 b 0(sizeof ge ty)Cur Freeable). all: control_auto.
 { intros id b ty LOOK;control_auto;eapply range_perm_access_preserved;control_auto;[exact AC7|exact(FREE id b ty LOOK)]. all: control_auto. }
 destruct(free_environment ge e m7 SEP FREEBODY)as[mf[FF[LOADFREE ACCESSFREE]]]. all: control_auto.
 assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False)by(intros b VB id ty L;control_auto;exact(FRESH id b ty L VB)). all: control_auto.
 assert(FIN:total ge Q(Returnstate Vundef(call_cont k)mf)). all: control_auto.
 { apply END. all: control_auto.
   - rewrite(free_environment_bytes_frame ge e m7 mf FF ret 0 12)by(apply OUT;control_auto;exact VR). all: control_auto.
     pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ COPY)as B;control_auto;rewrite LEN in B;control_auto;exact B. all: control_auto.
   - intros ch b ofs p VA. all: control_auto.
     assert(VB:Mem.valid_block m b)by(eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;[exact VA|destruct p;control_auto;constructor]). all: control_auto.
     apply ACCESSFREE;control_auto;[apply OUT;control_auto;exact VB|apply AC7;control_auto;apply(old_frame_access _ _ FSTACK);control_auto;exact VA]. all: control_auto.
   - eapply Mem.unchanged_on_trans;control_auto;[apply old_frame_any;control_auto;apply GLOBAL;control_auto;exact U6|]. all: control_auto.
     eapply Mem.unchanged_on_trans. all: control_auto.
     + eapply Mem.storebytes_unchanged_on;control_auto;[exact COPY|intros z B[V NE];control_auto;apply NE;control_auto;reflexivity]. all: control_auto.
     + eapply free_environment_frame;control_auto;[exact FF|]. all: control_auto.
       intros id b ty L z[V NE];control_auto;exact(FRESH id b ty L V). all: control_auto. }
 { change(total ge Q(State rotfun(Ssequence(rot_stmt 3)(rotation_tail 4))k e m3)). all: control_auto.
 apply sequence_total;control_auto;apply do_total. all: control_auto.
 eapply assignment_total with(b:=bsp)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vint(warm_phi y))(vc:=Vint(warm_phi y))(mf:=m4)(result:=Vint(warm_phi y));control_auto;try reflexivity. all: control_auto.
 - replace Ptrofs.zero with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 0))by(apply Ptrofs.add_zero_l);control_auto;simple_lv. all: control_auto.
 - exact PHI. all: control_auto.
 - apply scalar_assign_loc;control_auto;[change(4<=18446744073709551616);control_auto;lia|exact PH]. all: control_auto.
 - apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
   change(total ge Q(State rotfun(Ssequence(rot_stmt 4)(rotation_tail 5))k e m4)). all: control_auto.
   apply sequence_total;control_auto;apply do_total. all: control_auto.
   eapply assignment_total with(b:=bsp)(ofs:=Ptrofs.repr 4)(bf:=Full)(v:=Vint(warm_theta x))(vc:=Vint(warm_theta x))(mf:=m5)(result:=Vint(warm_theta x));control_auto;try reflexivity. all: control_auto.
   + replace(Ptrofs.repr 4)with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 4))by(apply Ptrofs.add_zero_l);control_auto;simple_lv. all: control_auto.
   + exact THETA. all: control_auto.
   + apply scalar_assign_loc;control_auto;[change(8<=18446744073709551616);control_auto;lia|exact TH]. all: control_auto.
   + apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
     change(total ge Q(State rotfun(Ssequence(rot_stmt 5)(rotation_tail 6))k e m5)). all: control_auto.
     apply sequence_total;control_auto;apply do_total. all: control_auto.
     eapply assignment_total with(b:=bsp)(ofs:=Ptrofs.repr 8)(bf:=Full)(v:=Vint Int.zero)(vc:=Vint Int.zero)(mf:=m6)(result:=Vint Int.zero);control_auto;try reflexivity. all: control_auto.
     * replace(Ptrofs.repr 8)with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 8))by(apply Ptrofs.add_zero_l);control_auto;simple_lv. all: control_auto.
     * simple_rv. all: control_auto.
     * apply scalar_assign_loc;control_auto;[change(12<=18446744073709551616);control_auto;lia|exact SH]. all: control_auto.
     * apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
       change(total ge Q(State rotfun(Ssequence(rot_stmt 6)(rotation_tail 7))k e m6)). all: control_auto.
       apply sequence_total;control_auto;apply do_total. all: control_auto.
       eapply assignment_total with(b:=ret)(ofs:=Ptrofs.zero)(bf:=Full)(v:=Vptr bsp Ptrofs.zero)(vc:=Vptr bsp Ptrofs.zero)(mf:=m7)(result:=Vptr bsp Ptrofs.zero);control_auto;try reflexivity. all: control_auto.
       -- simple_lv. all: control_auto.
       -- simple_rv. all: control_auto.
       -- eapply assign_loc_copy with(bytes:=warm_rotation_bytes x y). all: control_auto.
          ++ reflexivity. all: control_auto.
          ++ rewrite ge_ce;control_auto;change(4|0);control_auto;exists 0;control_auto;reflexivity. all: control_auto.
          ++ rewrite ge_ce;control_auto;change(4|0);control_auto;exists 0;control_auto;reflexivity. all: control_auto.
          ++ left;control_auto;congruence. all: control_auto.
          ++ rewrite ge_ce;control_auto;exact BY. all: control_auto.
          ++ exact COPY. all: control_auto.
       -- apply do_value_total;control_auto;apply skip_sequence_total. all: control_auto.
          apply return_none_total with(mf:=mf);control_auto;[exact FF|exact FIN]. all: control_auto. }
Qed.


Lemma comma_head_total : forall ge Q f v ty1 a ty k e m, forall {CF:WarmFunction f},
  nv ty=true -> nv ty1=true -> quiet_expr a=true -> typeof a=ty ->
  total ge Q (ExprState f a k e m) ->
  total ge Q (ExprState f (Ecomma (Eval v ty1) a ty) k e m).
Proof.
  intros ge Q f v ty1 a ty k e m CF NV NV1 QUIET TY END.
  eapply quiet_singleton_total;control_auto.
  - cbn [quiet_expr]; rewrite NV,NV1,QUIET; reflexivity.
  - cbn [Cexec.do_step Cexec.step_expr Cexec.is_val Cexec.is_loc].
    rewrite TY,dec_eq_true; reflexivity.
  - exact END.
Qed.

Lemma paren_head_total : forall ge Q f v ty1 castty ty k e m res, forall {CF:WarmFunction f},
  nv ty=true -> nv ty1=true ->
  sem_cast v ty1 castty m=Some res ->
  total ge Q (ExprState f (Eval res ty) k e m) ->
  total ge Q (ExprState f (Eparen (Eval v ty1) castty ty) k e m).
Proof.
  intros ge Q f v ty1 castty ty k e m res CF NV NV1 CAST END.
  eapply quiet_singleton_total;control_auto.
  - cbn [quiet_expr]; rewrite NV,NV1; reflexivity.
  - cbn [Cexec.do_step Cexec.step_expr Cexec.is_val Cexec.is_loc].
    rewrite CAST; reflexivity.
  - exact END.
Qed.

Close Scope string_scope.
Definition entry_rotation_total_contract:Prop := forall Q k m ret src sb tb x y,
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.loadbytes mf ret 0 12=Some(entry_symbolic_bytes x y) ->
 access_preserved m mf ->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>ret)m mf ->
 total X.ge Q(Returnstate Vundef(call_cont k)mf)) ->
 total X.ge Q(Callstate(Internal A.f_stab_sp_rotate_i)
 [Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]k m).


Lemma copy_eulers_total Q f {CF:WarmFunction f} k e m lhs rhs src dst bytes mf :
 typeof lhs=eu_ty ->typeof rhs=eu_ty ->
 flat_expr(Eassign lhs rhs eu_ty)=true ->core_expr(Eassign lhs rhs eu_ty)=true ->
 pure_lval X.ge e m lhs=Some(dst,Ptrofs.zero,Full) ->
 pure_rval X.ge e m rhs=Some(Vptr src Ptrofs.zero) ->
 src<>dst ->Mem.loadbytes m src 0 12=Some bytes ->Mem.storebytes m dst 0 bytes=Some mf ->
 total X.ge Q(ExprState f(Eval(Vptr src Ptrofs.zero)eu_ty)k e mf) ->
 total X.ge Q(ExprState f(Eassign lhs rhs eu_ty)k e m).
Proof.
 intros TL TR FL CO LL RR NE BYTES STORE END. all: control_auto.
 assert(ASS:assign_loc X.ge eu_ty m dst Ptrofs.zero Full(Vptr src Ptrofs.zero)E0 mf(Vptr src Ptrofs.zero)). all: control_auto.
 { eapply assign_loc_copy with(bytes:=bytes);control_auto;try reflexivity. all: control_auto.
   - change(4|0);control_auto;exists 0;control_auto;lia. all: control_auto.
   - change(4|0);control_auto;exists 0;control_auto;lia. all: control_auto.
   - left;control_auto;exact NE. all: control_auto.
   - exact BYTES. all: control_auto.
   - exact STORE. all: control_auto. }
 pose proof(Cexec.do_assign_loc_complete X.ge PureEval.quiet_world eu_ty m dst Ptrofs.zero Full
  (Vptr src Ptrofs.zero)PureEval.quiet_world E0 mf(Vptr src Ptrofs.zero)ASS ltac:(constructor))as ASN. all: control_auto.
 eapply flat_prefix_total;control_auto;[exact FL|exact CO| |exact END]. all: control_auto.
 unfold flat_eval;control_auto;rewrite TL,dec_eq_true,LL,RR,TR. all: control_auto.
 change(match Cexec.do_assign_loc X.ge PureEval.quiet_world eu_ty m dst Ptrofs.zero Full(Vptr src Ptrofs.zero)with
 |Some(_,_,mm,v)=>Some(v,mm)|_=>None end=Some(Vptr src Ptrofs.zero,mf)). all: control_auto.
 rewrite ASN;control_auto;reflexivity. all: control_auto.
Qed.

Lemma entry_guard_total Q k e m local bs :
 e!A._sp=Some(local,tptr sp_ty) ->
 Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2)) ->
 Mem.load Mint32 m bs 4=Some(Vint Int.zero) ->
 total X.ge Q(State A.f_stab_sp_to_eulers_i ltp_selected k e m) ->
 total X.ge Q(State A.f_stab_sp_to_eulers_i(fn_body A.f_stab_sp_to_eulers_i)k e m).
Proof.
 intros LOOK PTR TAG FORMAT BODY;control_auto;rewrite actual_entry_body_shape. all: control_auto.
 eapply if_pure_total with(v:=Vint Int.zero)(choice:=false). all: control_auto.
 - reflexivity. all: control_auto.
 - rewrite(tag_test_value e m local bs 1 LOOK PTR TAG);control_auto;reflexivity. all: control_auto.
 - reflexivity. all: control_auto.
 - apply if_start_total. all: control_auto.
   eapply pure_seqor_false_total. all: control_auto.
   + reflexivity. all: control_auto.
   + rewrite(tag_test_value e m local bs 0 LOOK PTR TAG);control_auto;reflexivity. all: control_auto.
   + reflexivity. all: control_auto.
   + reflexivity. all: control_auto.
   + eapply pure_paren_zero_total. all: control_auto.
     * reflexivity. all: control_auto.
     * rewrite(tag_test_value e m local bs 4 LOOK PTR TAG);control_auto;reflexivity. all: control_auto.
     * reflexivity. all: control_auto.
     * eapply if_value_total with(choice:=false);control_auto;[reflexivity|]. all: control_auto.
       eapply if_pure_total with(v:=Vint Int.one)(choice:=true). all: control_auto.
       -- reflexivity. all: control_auto.
       -- rewrite(tag_test_value e m local bs 2 LOOK PTR TAG);control_auto;reflexivity. all: control_auto.
       -- reflexivity. all: control_auto.
       -- eapply if_pure_total with(v:=Vint Int.one)(choice:=true). all: control_auto.
          ++ reflexivity. all: control_auto.
          ++ apply format_test_value with(local:=local)(bs:=bs);control_auto;assumption. all: control_auto.
          ++ reflexivity. all: control_auto.
          ++ exact BODY. all: control_auto.
Qed.

Lemma ltp_selected_total_cont Q k e m bo bs sb tb bpout bpsp br bc x y :
 entry_rotation_total_contract ->warm_ready m br bs sb tb x y ->
 e!A.__res=Some(bpout,tptr eu_ty) ->e!A._sp=Some(bpsp,tptr sp_ty) ->
 e!A.__res__2=Some(br,eu_ty) ->e!A._eulers__3=Some(bc,eu_ty) ->
 e!A._stab_sp_rotate_i=None ->
 Mem.load Mint64 m bpout 0=Some(Vptr bo Ptrofs.zero) ->
 Mem.load Mint64 m bpsp 0=Some(Vptr bs Ptrofs.zero) ->
 bpout<>br ->bpsp<>br ->bc<>br ->bpout<>bc ->br<>bc ->bc<>bo ->
 Mem.range_perm m bc 0 12 Cur Writable ->Mem.range_perm m bo 0 12 Cur Writable ->
 (forall mf,Mem.loadbytes mf bo 0 12=Some(entry_symbolic_bytes x y) ->
 access_preserved m mf ->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>br /\ b<>bc /\ b<>bo)m mf ->
 total X.ge Q(State A.f_stab_sp_to_eulers_i(Sreturn None)k e mf)) ->
 total X.ge Q(State A.f_stab_sp_to_eulers_i ltp_selected k e m).
Proof.
 intros CONTRACT READY LO LS LR LC NONE OUTPTR SPPTR DPR DPS DCR DPC DRC DCO PC PO END. all: control_auto.
 destruct actual_rotate_symbol_exists as[bf[FS FD]]. all: control_auto.
 unfold ltp_selected;control_auto;apply sequence_total;control_auto;apply do_total. all: control_auto.
 eapply pure_call_comma_total with(fd:=Internal A.f_stab_sp_rotate_i)
  (vs:=[Vptr br Ptrofs.zero;Vptr bs(Ptrofs.repr 8);Vint Int.zero])(ret:=tvoid). all: control_auto.
 - exists rotate_rf,rotate_args,(Vptr bf Ptrofs.zero),
   (Econs(Eval(Vptr br Ptrofs.zero)(tptr eu_ty))
    (Econs(Eval(Vptr bs(Ptrofs.repr 8))(tptr vec_ty))(Econs(Eval(Vint Int.zero)tint)Enil))). all: control_auto.
   split;control_auto;[reflexivity|]. all: control_auto. split;control_auto;[reflexivity|]. all: control_auto. split;control_auto;[reflexivity|]. all: control_auto.
   split;control_auto;[apply rotate_rf_value;control_auto;assumption|]. all: control_auto.
   split. all: control_auto.
   + cbn[pure_args rotate_args]. all: control_auto.
     rewrite(result_ptr_value e m br LR),(vector_ptr_value e m bpsp bs LS SPPTR),
      (heading_value e m bpsp bs LS SPPTR(WarmMemory.ready_heading _ _ _ _ _ _ _ READY));control_auto;reflexivity. all: control_auto.
   + eapply red_call with(tyargs:=[tptr eu_ty;tptr vec_ty;tint])(tyres:=tvoid)(cconv:=struct_cc);control_auto;
      [exact FD| |reflexivity|reflexivity]. all: control_auto.
     repeat(econstructor;control_auto;[reflexivity|]);control_auto;constructor. all: control_auto.
 - eapply CONTRACT;control_auto;[exact READY|]. all: control_auto.
   intros mr RB KEEP RF;control_auto;cbn[call_cont];control_auto;apply return_to_caller_total. all: control_auto.
   assert(OUTPTRR:Mem.load Mint64 mr bpout 0=Some(Vptr bo Ptrofs.zero)). all: control_auto.
   { eapply Mem.load_unchanged_on;control_auto;[exact RF| |exact OUTPTR]. all: control_auto.
     intros i HI;control_auto;split;control_auto;[eapply entry_loaded_valid;control_auto;exact OUTPTR|exact DPR]. all: control_auto. }
   assert(PC_R:Mem.range_perm mr bc 0 12 Cur Writable)by(eapply range_perm_access_preserved;control_auto;[exact KEEP|exact PC]). all: control_auto.
   assert(PO_R:Mem.range_perm mr bo 0 12 Cur Writable)by(eapply range_perm_access_preserved;control_auto;[exact KEEP|exact PO]). all: control_auto.
   destruct(Mem.range_perm_storebytes mr bc 0(entry_symbolic_bytes x y))as[mc SC1]. all: control_auto.
   { rewrite entry_symbolic_bytes_length;control_auto;exact PC_R. all: control_auto. }
   assert(BC:Mem.loadbytes mc bc 0 12=Some(entry_symbolic_bytes x y)). all: control_auto.
   { exact(Mem.loadbytes_storebytes_same _ _ _ _ _ SC1). all: control_auto. }
   assert(KEEP1:access_preserved mr mc)by(intros ch b ofs p VA;control_auto;eapply Mem.storebytes_valid_access_1;control_auto;eauto). all: control_auto.
   assert(OUTPTRC:Mem.load Mint64 mc bpout 0=Some(Vptr bo Ptrofs.zero)). all: control_auto.
   { rewrite(Mem.load_storebytes_other _ _ _ _ _ SC1 Mint64 bpout 0)by auto;control_auto;exact OUTPTRR. all: control_auto. }
   assert(PO_C:Mem.range_perm mc bo 0 12 Cur Writable)by(eapply range_perm_access_preserved;control_auto;[exact KEEP1|exact PO_R]). all: control_auto.
   destruct(Mem.range_perm_storebytes mc bo 0(entry_symbolic_bytes x y))as[mf SC2]. all: control_auto.
   { rewrite entry_symbolic_bytes_length;control_auto;exact PO_C. all: control_auto. }
   eapply comma_head_total;control_auto;try reflexivity. all: control_auto.
   eapply copy_eulers_total with(src:=br)(dst:=bc)(mf:=mc)(bytes:=entry_symbolic_bytes x y);control_auto;try reflexivity. all: control_auto.
   + apply local_euler_lvalue;control_auto;exact LC. all: control_auto.
   + apply local_euler_value;control_auto;exact LR. all: control_auto.
   + exact DRC. all: control_auto.
   + exact RB. all: control_auto.
   + exact SC1. all: control_auto.
   + apply do_value_total;control_auto;apply skip_sequence_total;control_auto;apply sequence_total;control_auto;apply do_total. all: control_auto.
     eapply copy_eulers_total with(src:=bc)(dst:=bo)(mf:=mf)(bytes:=entry_symbolic_bytes x y);control_auto;try reflexivity. all: control_auto.
     * eapply output_lvalue;control_auto;eauto. all: control_auto.
     * apply local_euler_value;control_auto;exact LC. all: control_auto.
     * exact DCO. all: control_auto.
     * exact BC. all: control_auto.
     * exact SC2. all: control_auto.
     * apply do_value_total;control_auto;apply skip_sequence_total;control_auto;apply END. all: control_auto.
       -- exact(Mem.loadbytes_storebytes_same _ _ _ _ _ SC2). all: control_auto.
       -- intros ch b ofs p VA;control_auto;eapply Mem.storebytes_valid_access_1;control_auto;[exact SC2|]. all: control_auto. apply KEEP1,KEEP;control_auto;exact VA. all: control_auto.
       -- eapply Mem.unchanged_on_trans with(m2:=mr). all: control_auto.
          ++ eapply Mem.unchanged_on_implies;control_auto;[exact RF|]. all: control_auto. intros b ofs H VB;control_auto;tauto. all: control_auto.
          ++ eapply Mem.unchanged_on_trans with(m2:=mc). all: control_auto.
             ** eapply Mem.storebytes_unchanged_on;control_auto;[exact SC1|]. all: control_auto. intros i HI H;control_auto;tauto. all: control_auto.
             ** eapply Mem.storebytes_unchanged_on;control_auto;[exact SC2|]. all: control_auto. intros i HI H;control_auto;tauto. all: control_auto.
Qed.

Theorem entry_total_from_rotation_cont : forall Q k m bo bs sb tb x y,
 entry_rotation_total_contract ->warm_ready m bo bs sb tb x y ->
 (forall mf,Mem.loadbytes mf bo 0 12=Some(entry_symbolic_bytes x y) ->
 access_preserved m mf ->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>bo)m mf ->
 total X.ge Q(Returnstate Vundef(call_cont k)mf)) ->
 total X.ge Q(Callstate(Internal A.f_stab_sp_to_eulers_i)
  [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]k m).
Proof.
 intros Q k m bo bs sb tb x y CONTRACT READY END. all: control_auto.
 set(decl:=fn_params A.f_stab_sp_to_eulers_i++fn_vars A.f_stab_sp_to_eulers_i). all: control_auto.
 assert(ND:NoDup(map fst decl))by(unfold decl;control_auto;repeat constructor;control_auto;cbn;control_auto;intuition discriminate). all: control_auto.
 destruct(Cexec.do_alloc_variables X.ge empty_env m decl)as[e ma]eqn:ALLOC. all: control_auto.
 assert(AV:alloc_variables X.ge empty_env m decl e ma). all: control_auto.
 { pose proof(Cexec.do_alloc_variables_sound X.ge decl empty_env m)as H;control_auto;rewrite ALLOC in H;control_auto;exact H. all: control_auto. }
 assert(ALL:forall id ty,In(id,ty)decl ->exists b,
 e!id=Some(b,ty) /\~Mem.valid_block m b /\Mem.range_perm ma b 0(sizeof X.ge ty)Cur Freeable). all: control_auto.
 { intros id ty IN;control_auto;pose proof(allocated_variable X.ge decl empty_env m id ty ND IN)as H. all: control_auto.
   rewrite ALLOC in H;control_auto;destruct H as(b&L&F&V&P);control_auto;exists b;control_auto;auto. all: control_auto. }
 destruct(ALL A.__res(tptr eu_ty)ltac:(unfold decl;control_auto;cbn;control_auto;intuition congruence))as(bpout&LO&FPO&PPO). all: control_auto.
 destruct(ALL A._sp(tptr sp_ty)ltac:(unfold decl;control_auto;cbn;control_auto;intuition congruence))as(bpsp&LS&FPS&PPS). all: control_auto.
 destruct(ALL A.__res__2 eu_ty ltac:(unfold decl;control_auto;cbn;control_auto;intuition congruence))as(br&LR&FR&PR). all: control_auto.
 destruct(ALL A._eulers__3 eu_ty ltac:(unfold decl;control_auto;cbn;control_auto;intuition congruence))as(bc&LC&FC&PC). all: control_auto.
 assert(SEP:env_separated e). all: control_auto.
 { pose proof(allocation_env_separated X.ge decl empty_env m
   ltac:(intros id b ty H;control_auto;discriminate H)ltac:(intros id1 id2 b t1 t2 H;control_auto;discriminate H))as H. all: control_auto.
   rewrite ALLOC in H;control_auto;exact H. all: control_auto. }
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block m b). all: control_auto.
 { intros id b ty LOOK;control_auto;pose proof(allocated_environment_origin X.ge decl m e ma AV id b ty LOOK)as IN. all: control_auto.
   destruct(ALL id ty IN)as(bx&LX&FX&PX);control_auto;rewrite LOOK in LX;control_auto;injection LX as EQ;control_auto;subst bx;control_auto;exact FX. all: control_auto. }
 assert(FREEA:forall id b ty,e!id=Some(b,ty)->Mem.range_perm ma b 0(sizeof X.ge ty)Cur Freeable). all: control_auto.
 { intros id b ty LOOK;control_auto;pose proof(allocated_environment_origin X.ge decl m e ma AV id b ty LOOK)as IN. all: control_auto.
   destruct(ALL id ty IN)as(bx&LX&FX&PX);control_auto;rewrite LOOK in LX;control_auto;injection LX as EQ;control_auto;subst bx;control_auto;exact PX. all: control_auto. }
 assert(NONE:e!A._stab_sp_rotate_i=None). all: control_auto.
 { pose proof(allocation_keeps_binding X.ge decl empty_env m A._stab_sp_rotate_i
    ltac:(unfold decl;control_auto;cbn;control_auto;intuition discriminate))as H;control_auto;rewrite ALLOC in H;control_auto;exact H. all: control_auto. }
 assert(DPSPO:bpsp<>bpout)by(eapply entry_environment_distinct;control_auto;[exact SEP| |exact LS|exact LO];control_auto;discriminate). all: control_auto.
 assert(DPOR:bpout<>br)by(eapply entry_environment_distinct;control_auto;[exact SEP| |exact LO|exact LR];control_auto;discriminate). all: control_auto.
 assert(DPSR:bpsp<>br)by(eapply entry_environment_distinct;control_auto;[exact SEP| |exact LS|exact LR];control_auto;discriminate). all: control_auto.
 assert(DCR:bc<>br)by(eapply entry_environment_distinct;control_auto;[exact SEP| |exact LC|exact LR];control_auto;discriminate). all: control_auto.
 assert(DPOC:bpout<>bc)by(eapply entry_environment_distinct;control_auto;[exact SEP| |exact LO|exact LC];control_auto;discriminate). all: control_auto.
 assert(DRC:br<>bc)by(congruence). all: control_auto.
 pose proof(WarmMemory.ready_valid m bo bs sb tb x y READY)as VALID. all: control_auto.
 inversion VALID as[|? ? VBO REST];control_auto;subst. all: control_auto.
 inversion REST as[|? ? VBS REST1];control_auto;subst. all: control_auto.
 inversion REST1 as[|? ? VSB REST2];control_auto;subst. all: control_auto.
 inversion REST2 as[|? ? VTB REST3];control_auto;subst. all: control_auto.
 assert(DCO:bc<>bo)by(congruence). all: control_auto.
 assert(DRBS:br<>bs)by(congruence). all: control_auto.
 assert(DRSB:br<>sb)by(congruence). all: control_auto.
 assert(DRTB:br<>tb)by(congruence). all: control_auto.
 assert(APO:Mem.valid_access ma Mint64 bpout 0 Writable)by(apply entry_pointer_access;control_auto;exact PPO). all: control_auto.
 assert(APS:Mem.valid_access ma Mint64 bpsp 0 Writable)by(apply entry_pointer_access;control_auto;exact PPS). all: control_auto.
 destruct(Mem.valid_access_store ma Mint64 bpout 0(Vptr bo Ptrofs.zero)APO)as[mb0 SO]. all: control_auto.
 assert(APS0:Mem.valid_access mb0 Mint64 bpsp 0 Writable)by(eapply Mem.store_valid_access_1;control_auto;eauto). all: control_auto.
 destruct(Mem.valid_access_store mb0 Mint64 bpsp 0(Vptr bs Ptrofs.zero)APS0)as[mb SP]. all: control_auto.
 assert(BIND:bind_parameters X.ge e ma(fn_params A.f_stab_sp_to_eulers_i)
   [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]mb). all: control_auto.
 { eapply bind_parameters_cons with(v1':=Vptr bo Ptrofs.zero)(b:=bpout)(m1:=mb0). all: control_auto.
   - exact LO. all: control_auto.
   - apply assign_scalar with(chunk:=Mint64);control_auto;try reflexivity. all: control_auto.
     change(Mem.store Mint64 ma bpout 0(Vptr bo Ptrofs.zero)=Some mb0);control_auto;exact SO. all: control_auto.
   - eapply bind_parameters_cons with(v1':=Vptr bs Ptrofs.zero)(b:=bpsp)(m1:=mb). all: control_auto.
     + exact LS. all: control_auto.
     + apply assign_scalar with(chunk:=Mint64);control_auto;try reflexivity. all: control_auto.
       change(Mem.store Mint64 mb0 bpsp 0(Vptr bs Ptrofs.zero)=Some mb);control_auto;exact SP. all: control_auto.
     + constructor. all: control_auto. }
 assert(OPTR:Mem.load Mint64 mb bpout 0=Some(Vptr bo Ptrofs.zero)). all: control_auto.
 { rewrite(Mem.load_store_other _ _ _ _ _ _ SP Mint64 bpout 0)by auto. all: control_auto.
   exact(Mem.load_store_same _ _ _ _ _ _ SO). all: control_auto. }
 assert(SPTR:Mem.load Mint64 mb bpsp 0=Some(Vptr bs Ptrofs.zero))by exact(Mem.load_store_same _ _ _ _ _ _ SP). all: control_auto.
 assert(FRAMEB:Mem.unchanged_on(entry_old m)m mb). all: control_auto.
 { eapply Mem.unchanged_on_trans with(m2:=ma). all: control_auto.
   - pose proof(entry_allocation_frame X.ge decl empty_env m)as H;control_auto;rewrite ALLOC in H;control_auto;exact H. all: control_auto.
   - eapply Mem.unchanged_on_trans with(m2:=mb0). all: control_auto.
     + eapply Mem.store_unchanged_on;control_auto;[exact SO|intros i HI;control_auto;exact FPO]. all: control_auto.
     + eapply Mem.store_unchanged_on;control_auto;[exact SP|intros i HI;control_auto;exact FPS]. all: control_auto. }
 assert(PRB:Mem.range_perm mb br 0 12 Cur Writable). all: control_auto.
 { intros ofs BO;control_auto;eapply Mem.perm_store_1;control_auto;[exact SP|]. all: control_auto.
   eapply Mem.perm_store_1;control_auto;[exact SO|]. all: control_auto.
   eapply Mem.perm_implies;control_auto;[apply PR;control_auto;exact BO|constructor]. all: control_auto. }
 assert(PCB:Mem.range_perm mb bc 0 12 Cur Writable). all: control_auto.
 { intros ofs BO;control_auto;eapply Mem.perm_store_1;control_auto;[exact SP|]. all: control_auto.
   eapply Mem.perm_store_1;control_auto;[exact SO|]. all: control_auto.
   eapply Mem.perm_implies;control_auto;[apply PC;control_auto;exact BO|constructor]. all: control_auto. }
 assert(POB:Mem.range_perm mb bo 0 12 Cur Writable). all: control_auto.
 { intros ofs BO;control_auto;eapply Mem.perm_unchanged_on;control_auto;[exact FRAMEB|exact VBO|apply(WarmMemory.ready_output_perm m bo bs sb tb x y READY);control_auto;exact BO]. all: control_auto. }
 assert(READYB:warm_ready mb br bs sb tb x y). all: control_auto.
 { eapply warm_ready_after_frame;control_auto;[exact READY|exact FRAMEB|exact PRB|exact DRBS|exact DRSB|exact DRTB]. all: control_auto. }
 eapply internal_function_total with(e:=e)(m1:=ma)(m2:=mb). all: control_auto.
 - cbn[fn_params fn_vars var_names];control_auto;repeat constructor;control_auto;cbn;control_auto;intuition discriminate. all: control_auto.
 - exact ALLOC. all: control_auto.
 - apply Cexec.sem_bind_parameters_complete;control_auto;exact BIND. all: control_auto.
 - eapply entry_guard_total;control_auto;[exact LS|exact SPTR|exact(WarmMemory.ready_tag _ _ _ _ _ _ _ READYB)|exact(WarmMemory.ready_format _ _ _ _ _ _ _ READYB)|]. all: control_auto.
   eapply ltp_selected_total_cont with(bpout:=bpout)(bpsp:=bpsp)(br:=br)(bc:=bc)(sb:=sb)(tb:=tb)(x:=x)(y:=y);control_auto;
    [exact CONTRACT|exact READYB|exact LO|exact LS|exact LR|exact LC|exact NONE|exact OPTR|exact SPTR|
     exact DPOR|exact DPSR|exact DCR|exact DPOC|exact DRC|exact DCO|exact PCB|exact POB|]. all: control_auto.
   intros bodym BODYBYTES BODYKEEP BODYFRAME. all: control_auto.
   assert(FREEBODY:forall id b ty,e!id=Some(b,ty)->Mem.range_perm bodym b 0(sizeof X.ge ty)Cur Freeable). all: control_auto.
   { intros id b ty LOOK;control_auto;eapply range_perm_access_preserved;control_auto;[exact BODYKEEP|]. all: control_auto.
     intros ofs BO;control_auto;eapply Mem.perm_store_1;control_auto;[exact SP|]. all: control_auto.
     eapply Mem.perm_store_1;control_auto;[exact SO|]. all: control_auto. apply(FREEA id b ty LOOK);control_auto;exact BO. all: control_auto. }
   destruct(free_environment X.ge e bodym SEP FREEBODY)as[mf[FREE[LOADFREE ACCESSFREE]]]. all: control_auto.
   assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False). all: control_auto.
   { intros b VB id ty LOOK;control_auto;exact(FRESH id b ty LOOK VB). all: control_auto. }
   eapply return_none_total;control_auto;[exact FREE|]. all: control_auto. apply END. all: control_auto.
   + rewrite(free_environment_bytes_frame X.ge e bodym mf FREE bo 0 12)by(apply OUT;control_auto;exact VBO). all: control_auto.
     exact BODYBYTES. all: control_auto.
   + intros ch b ofs p VA. all: control_auto.
     assert(VB:Mem.valid_block m b)by(eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;[exact VA|constructor]). all: control_auto.
     apply ACCESSFREE;control_auto;[apply OUT;control_auto;exact VB|]. all: control_auto. apply BODYKEEP. all: control_auto.
     eapply Mem.store_valid_access_1;control_auto;[exact SP|]. all: control_auto.
     eapply Mem.store_valid_access_1;control_auto;[exact SO|]. all: control_auto.
     pose proof(allocation_access X.ge decl empty_env m ch b ofs p VA)as H;control_auto;rewrite ALLOC in H;control_auto;exact H. all: control_auto.
   + eapply Mem.unchanged_on_trans with(m2:=mb). all: control_auto.
     * eapply Mem.unchanged_on_implies;control_auto;[exact FRAMEB|]. all: control_auto. intros b ofs H VB;control_auto;tauto. all: control_auto.
     * eapply Mem.unchanged_on_trans with(m2:=bodym). all: control_auto.
       -- eapply Mem.unchanged_on_implies;control_auto;[exact BODYFRAME|]. all: control_auto.
          intros b ofs[VB NE]VBM;control_auto;repeat split;control_auto;try assumption;control_auto;intro EQ;control_auto;subst b;control_auto;contradiction. all: control_auto.
       -- eapply Mem.unchanged_on_implies. all: control_auto.
          ++ eapply entry_free_environment_frame;control_auto;[exact FREE|exact FRESH]. all: control_auto.
          ++ intros b ofs H VB;control_auto;tauto. all: control_auto.
Qed.

Theorem actual_entry_rotation_total_contract : entry_rotation_total_contract.
Proof.
 intros Q k m ret src sb tb x y READY END. all: control_auto.
 eapply warm_rotation_total_cont;control_auto;[exact READY|]. all: control_auto.
 intros mf BYTES KEEP FRAME;control_auto;apply END;control_auto;[exact BYTES|exact KEEP|exact FRAME]. all: control_auto.
Qed.

Theorem warm_entry_total_cont : forall Q k m bo bs sb tb x y,
 warm_ready m bo bs sb tb x y ->
 (forall mf,Mem.loadbytes mf bo 0 12=Some(entry_symbolic_bytes x y) ->
 access_preserved m mf ->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>bo)m mf ->
 total X.ge Q(Returnstate Vundef(call_cont k)mf)) ->
 total X.ge Q(Callstate(Internal A.f_stab_sp_to_eulers_i)
  [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]k m).
Proof.
 intros;control_auto;eapply entry_total_from_rotation_cont;control_auto;[exact actual_entry_rotation_total_contract|eassumption|eassumption]. all: control_auto.
Qed.

Theorem warm_entry_total : forall args m,
 warm_precondition args m ->total X.ge(fun _ _=>True)(X.entry args m).
Proof.
 intros args m(bo&bs&sb&tb&x&y&EQ&READY);control_auto;subst args. all: control_auto.
 eapply warm_entry_total_cont;control_auto;[exact READY|]. all: control_auto.
 intros mf BYTES KEEP FRAME;control_auto;cbn[call_cont];control_auto;constructor;control_auto;exact I. all: control_auto.
Qed.

End Replay.

Definition SourceControl:=SourceControlFoundation.SourceControl.
Theorem warm_entry_source_total : forall args m,warm_precondition args m ->
 source_total E.ge(fun _ _=>True)(E.entry args m).
Proof. intros;apply Replay.warm_entry_total;assumption. Qed.
Theorem warm_entry_source_control : forall args m,
 warm_precondition args m ->forall prefix current,
 star Csem.step E.ge(E.entry args m)prefix current ->SourceControl current.
Proof.
 intros args m PRE prefix current PATH.
 eapply source_total_every_prefix;[apply warm_entry_source_total;exact PRE|exact PATH].
Qed.
Print Assumptions warm_entry_source_total.
Print Assumptions warm_entry_source_control.

From StabCbmcAttempt001 Require Import StackPermissions.

Lemma allowed_statement_not_goto f st:allowed_statement f st->not_goto st.
Proof.
 intros[[ORD NG]|[[EQ IN]|[[EQ IN]|[EQ IN]]]];[exact NG| | |].
 - assert(ALL:Forall not_goto warm_entry_statements)by(repeat constructor).
   rewrite Forall_forall in ALL;exact(ALL st IN).
 - assert(ALL:Forall not_goto warm_orientation_statements)by(repeat constructor).
   rewrite Forall_forall in ALL;exact(ALL st IN).
 - assert(ALL:Forall not_goto warm_sine_statements)by(repeat constructor).
   rewrite Forall_forall in ALL;exact(ALL st IN).
Qed.

Theorem source_control_administrative current:
 SourceControl current->StackPermissions.administrative_safe current.
Proof.
 destruct current as[f st k e m|f a k e m|fd args k m|v k m|];
 cbn[SourceControl SourceControlFoundation.SourceControl StackPermissions.administrative_safe];intros SC;auto.
 - destruct st;cbn[StackPermissions.administrative_safe];try exact I.
   exact(allowed_statement_not_goto _ _ SC).
 - exact(proj2 SC).
 - destruct fd;cbn[SourceControlFoundation.SourceControl StackPermissions.administrative_safe]in *;tauto.
Qed.

Theorem warm_entry_administrative : forall args base,
 warm_precondition args base->forall prefix current,
 star Csem.step E.ge(E.entry args base)prefix current->administrative_safe current.
Proof. intros;apply source_control_administrative;eapply warm_entry_source_control;eauto. Qed.

Theorem warm_entry_initial_range : forall args base,
 warm_precondition args base->forall prefix current m,
 star Csem.step E.ge(E.entry args base)prefix current->state_memory current=Some m ->
 forall b lo hi p,Mem.range_perm base b lo hi Cur p->Mem.range_perm m b lo hi Cur p.
Proof.
 intros args base PRE prefix current m PATH MEMORY b lo hi p RANGE.
 eapply all_reachable_initial_range;[|exact RANGE|exact PATH|exact MEMORY].
 intros t reached STAR;eapply warm_entry_administrative;eauto.
Qed.

Theorem warm_entry_initial_max_bound : forall args base,
 warm_precondition args base->forall prefix current m,
 star Csem.step E.ge(E.entry args base)prefix current->state_memory current=Some m ->
 forall b ofs p,Mem.valid_block base b->Mem.perm m b ofs Max p->Mem.perm base b ofs Max p.
Proof.
 intros args base PRE prefix current m PATH MEMORY b ofs p VALID PERM.
 eapply all_reachable_initial_max_bound;[|exact PATH|exact MEMORY|exact VALID|exact PERM].
 intros t reached STAR;eapply warm_entry_administrative;eauto.
Qed.

Lemma allowed_statement_function f st:allowed_statement f st->In f warm_functions.
Proof.
 intros[[ORD NG]|[[EQ IN]|[[EQ IN]|[EQ IN]]]];unfold warm_functions;cbn;auto.
Qed.

Theorem cold_function_call_unreachable : forall args base,
 warm_precondition args base->forall prefix f values k m,
 ~In f warm_functions->
 star Csem.step E.ge(E.entry args base)prefix(Callstate(Internal f)values k m)->False.
Proof.
 intros args base PRE prefix f values k m COLD PATH.
 apply COLD;exact(warm_entry_source_control args base PRE prefix _ PATH).
Qed.
Theorem cold_function_expression_unreachable : forall args base,
 warm_precondition args base->forall prefix f a k e m,
 ~In f warm_functions->
 star Csem.step E.ge(E.entry args base)prefix(ExprState f a k e m)->False.
Proof.
 intros args base PRE prefix f a k e m COLD PATH.
 apply COLD;exact(proj1(warm_entry_source_control args base PRE prefix _ PATH)).
Qed.
Theorem cold_function_statement_unreachable : forall args base,
 warm_precondition args base->forall prefix f st k e m,
 ~In f warm_functions->
 star Csem.step E.ge(E.entry args base)prefix(State f st k e m)->False.
Proof.
 intros args base PRE prefix f st k e m COLD PATH.
 apply COLD;eapply allowed_statement_function;exact(warm_entry_source_control args base PRE prefix _ PATH).
Qed.

(** These are source statements extracted from the unchanged generated AST. *)
Definition discarded_entry_branches:list statement:=
 [euler_branch;quat_branch;ltp_float_branch;fallback_branch].
Definition discarded_sine_statements:list statement:=
 [upper_body;lower_body;fold_yes;fold_negative_yes;return_negative].
Lemma discarded_entry_disjoint st:In st discarded_entry_branches->~In st warm_entry_statements.
Proof.
 intros[EQ|[EQ|[EQ|[EQ|[]]]]];subst st;vm_compute;
 intros H;repeat destruct H as[H|H];try contradiction;discriminate.
Qed.
Lemma orientation_cold_disjoint:~In ori_cold_stmt warm_orientation_statements.
Proof. vm_compute;intros H;repeat destruct H as[H|H];try contradiction;discriminate. Qed.
Lemma discarded_sine_disjoint st:In st discarded_sine_statements->~In st warm_sine_statements.
Proof.
 intros[EQ|[EQ|[EQ|[EQ|[EQ|[]]]]]];subst st;vm_compute;
 intros H;repeat destruct H as[H|H];try contradiction;discriminate.
Qed.
Lemma selected_function_distinct:
 ~In S.f_stab_sp_to_eulers_i ordinary_warm_functions /\
 ~In S.f_orientationGetEulers_i ordinary_warm_functions /\
 ~In S.f_pprz_itrig_sin ordinary_warm_functions /\
 S.f_stab_sp_to_eulers_i<>S.f_orientationGetEulers_i /\
 S.f_stab_sp_to_eulers_i<>S.f_pprz_itrig_sin /\
 S.f_orientationGetEulers_i<>S.f_pprz_itrig_sin.
Proof. vm_compute;repeat split;intros H;repeat destruct H as[H|H];try contradiction;discriminate. Qed.

Theorem discarded_entry_unreachable : forall args base,
 warm_precondition args base->forall prefix st k e m,
 In st discarded_entry_branches->
 star Csem.step E.ge(E.entry args base)prefix(State S.f_stab_sp_to_eulers_i st k e m)->False.
Proof.
 intros args base PRE prefix st k e m DEAD PATH.
 pose proof(warm_entry_source_control args base PRE prefix _ PATH)as CONTROL.
 destruct selected_function_distinct as[NENTRY[NORI[NSIN[EO[ES OS]]]]].
 destruct CONTROL as[[IN NG]|[[EQ IN]|[[EQ IN]|[EQ IN]]]];try congruence.
 exact(discarded_entry_disjoint st DEAD IN).
Qed.
Theorem orientation_cold_unreachable : forall args base,
 warm_precondition args base->forall prefix k e m,
 star Csem.step E.ge(E.entry args base)prefix(State S.f_orientationGetEulers_i ori_cold_stmt k e m)->False.
Proof.
 intros args base PRE prefix k e m PATH.
 pose proof(warm_entry_source_control args base PRE prefix _ PATH)as CONTROL.
 destruct selected_function_distinct as[NENTRY[NORI[NSIN[EO[ES OS]]]]].
 destruct CONTROL as[[IN NG]|[[EQ IN]|[[EQ IN]|[EQ IN]]]];try congruence.
 exact(orientation_cold_disjoint IN).
Qed.
Theorem discarded_sine_unreachable : forall args base,
 warm_precondition args base->forall prefix st k e m,
 In st discarded_sine_statements->
 star Csem.step E.ge(E.entry args base)prefix(State S.f_pprz_itrig_sin st k e m)->False.
Proof.
 intros args base PRE prefix st k e m DEAD PATH.
 pose proof(warm_entry_source_control args base PRE prefix _ PATH)as CONTROL.
 destruct selected_function_distinct as[NENTRY[NORI[NSIN[EO[ES OS]]]]].
 destruct CONTROL as[[IN NG]|[[EQ IN]|[[EQ IN]|[EQ IN]]]];try congruence.
 exact(discarded_sine_disjoint st DEAD IN).
Qed.

(** Source origins remain explicit.  A residual equality alone is not a PC. *)
Definition SourceStatementPC(args:list val)(base:mem)(f:function)(st:statement)(current:Csem.state):Prop:=
 exists before after k e m,
 star Csem.step E.ge(E.entry args base)before(State f st k e m) /\
 star Csem.step E.ge(State f st k e m)after current.
Theorem discarded_entry_episode_unreachable : forall args base current st,
 warm_precondition args base->In st discarded_entry_branches->
 SourceStatementPC args base S.f_stab_sp_to_eulers_i st current->False.
Proof. intros args base current st PRE DEAD(before&after&k&e&m&PATH&REST);eapply discarded_entry_unreachable;eauto. Qed.
Theorem orientation_cold_episode_unreachable : forall args base current,
 warm_precondition args base->
 SourceStatementPC args base S.f_orientationGetEulers_i ori_cold_stmt current->False.
Proof. intros args base current PRE(before&after&k&e&m&PATH&REST);eapply orientation_cold_unreachable;eauto. Qed.
Theorem discarded_sine_episode_unreachable : forall args base current st,
 warm_precondition args base->In st discarded_sine_statements->
 SourceStatementPC args base S.f_pprz_itrig_sin st current->False.
Proof. intros args base current st PRE DEAD(before&after&k&e&m&PATH&REST);eapply discarded_sine_unreachable;eauto. Qed.
Print Assumptions warm_entry_administrative.
Print Assumptions discarded_entry_episode_unreachable.
Print Assumptions orientation_cold_episode_unreachable.
Print Assumptions discarded_sine_episode_unreachable.
