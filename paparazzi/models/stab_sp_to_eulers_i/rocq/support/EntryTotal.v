From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeEntry.
From StabWarmSupport Require Import WarmMemory WarmFrame CallPrefix CallComma EntryControl.
Import ListNotations.
Open Scope Z_scope.
Local Transparent Archi.ptr64.
Module A:=PidTiltAttitude.Source.
Module X:=PidTiltAttitude.Execution.
Local Opaque X.ge A.prog.

Definition entry_symbolic_bytes(x y:Z):list memval :=
 encode_val Mint32(Vint(Int.shr(Int.mul(Int.repr 16383)(Int.repr y))(Int.repr 14)))++
 encode_val Mint32(Vint(Int.shr(Int.neg(Int.mul(Int.repr 16383)(Int.repr x)))(Int.repr 14)))++
 encode_val Mint32(Vint Int.zero).
Lemma entry_symbolic_bytes_length x y:length(entry_symbolic_bytes x y)=12%nat.
Proof. reflexivity. Qed.
Definition entry_rotation_total_contract:Prop := forall Q k m ret src sb tb x y,
 warm_ready m ret src sb tb x y ->
 (forall mf,Mem.loadbytes mf ret 0 12=Some(entry_symbolic_bytes x y) ->
 access_preserved m mf ->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>ret)m mf ->
 total X.ge Q(Returnstate Vundef(call_cont k)mf)) ->
 total X.ge Q(Callstate(Internal A.f_stab_sp_rotate_i)
 [Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]k m).

Lemma copy_eulers_total Q f k e m lhs rhs src dst bytes mf :
 typeof lhs=eu_ty ->typeof rhs=eu_ty ->
 flat_expr(Eassign lhs rhs eu_ty)=true ->core_expr(Eassign lhs rhs eu_ty)=true ->
 pure_lval X.ge e m lhs=Some(dst,Ptrofs.zero,Full) ->
 pure_rval X.ge e m rhs=Some(Vptr src Ptrofs.zero) ->
 src<>dst ->Mem.loadbytes m src 0 12=Some bytes ->Mem.storebytes m dst 0 bytes=Some mf ->
 total X.ge Q(ExprState f(Eval(Vptr src Ptrofs.zero)eu_ty)k e mf) ->
 total X.ge Q(ExprState f(Eassign lhs rhs eu_ty)k e m).
Proof.
 intros TL TR FL CO LL RR NE BYTES STORE END.
 assert(ASS:assign_loc X.ge eu_ty m dst Ptrofs.zero Full(Vptr src Ptrofs.zero)E0 mf(Vptr src Ptrofs.zero)).
 { eapply assign_loc_copy with(bytes:=bytes);try reflexivity.
   - change(4|0);exists 0;lia.
   - change(4|0);exists 0;lia.
   - left;exact NE.
   - exact BYTES.
   - exact STORE. }
 pose proof(Cexec.do_assign_loc_complete X.ge PureEval.quiet_world eu_ty m dst Ptrofs.zero Full
  (Vptr src Ptrofs.zero)PureEval.quiet_world E0 mf(Vptr src Ptrofs.zero)ASS ltac:(constructor))as ASN.
 eapply flat_prefix_total;[exact FL|exact CO| |exact END].
 unfold flat_eval;rewrite TL,dec_eq_true,LL,RR,TR.
 change(match Cexec.do_assign_loc X.ge PureEval.quiet_world eu_ty m dst Ptrofs.zero Full(Vptr src Ptrofs.zero)with
 |Some(_,_,mm,v)=>Some(v,mm)|_=>None end=Some(Vptr src Ptrofs.zero,mf)).
 rewrite ASN;reflexivity.
Qed.

Lemma entry_guard_total Q k e m local bs :
 e!A._sp=Some(local,tptr sp_ty) ->
 Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2)) ->
 Mem.load Mint32 m bs 4=Some(Vint Int.zero) ->
 total X.ge Q(State A.f_stab_sp_to_eulers_i ltp_selected k e m) ->
 total X.ge Q(State A.f_stab_sp_to_eulers_i(fn_body A.f_stab_sp_to_eulers_i)k e m).
Proof.
 intros LOOK PTR TAG FORMAT BODY;rewrite actual_entry_body_shape.
 eapply if_pure_total with(v:=Vint Int.zero)(choice:=false).
 - reflexivity.
 - rewrite(tag_test_value e m local bs 1 LOOK PTR TAG);reflexivity.
 - reflexivity.
 - apply if_start_total.
   eapply pure_seqor_false_total.
   + reflexivity.
   + rewrite(tag_test_value e m local bs 0 LOOK PTR TAG);reflexivity.
   + reflexivity.
   + reflexivity.
   + eapply pure_paren_zero_total.
     * reflexivity.
     * rewrite(tag_test_value e m local bs 4 LOOK PTR TAG);reflexivity.
     * reflexivity.
     * eapply if_value_total with(choice:=false);[reflexivity|].
       eapply if_pure_total with(v:=Vint Int.one)(choice:=true).
       -- reflexivity.
       -- rewrite(tag_test_value e m local bs 2 LOOK PTR TAG);reflexivity.
       -- reflexivity.
       -- eapply if_pure_total with(v:=Vint Int.one)(choice:=true).
          ++ reflexivity.
          ++ apply format_test_value with(local:=local)(bs:=bs);assumption.
          ++ reflexivity.
          ++ exact BODY.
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
 intros CONTRACT READY LO LS LR LC NONE OUTPTR SPPTR DPR DPS DCR DPC DRC DCO PC PO END.
 destruct actual_rotate_symbol_exists as[bf[FS FD]].
 unfold ltp_selected;apply sequence_total;apply do_total.
 eapply pure_call_comma_total with(fd:=Internal A.f_stab_sp_rotate_i)
  (vs:=[Vptr br Ptrofs.zero;Vptr bs(Ptrofs.repr 8);Vint Int.zero])(ret:=tvoid).
 - exists rotate_rf,rotate_args,(Vptr bf Ptrofs.zero),
   (Econs(Eval(Vptr br Ptrofs.zero)(tptr eu_ty))
    (Econs(Eval(Vptr bs(Ptrofs.repr 8))(tptr vec_ty))(Econs(Eval(Vint Int.zero)tint)Enil))).
   split;[reflexivity|]. split;[reflexivity|]. split;[reflexivity|].
   split;[apply rotate_rf_value;assumption|].
   split.
   + cbn[pure_args rotate_args].
     rewrite(result_ptr_value e m br LR),(vector_ptr_value e m bpsp bs LS SPPTR),
      (heading_value e m bpsp bs LS SPPTR(WarmMemory.ready_heading _ _ _ _ _ _ _ READY));reflexivity.
   + eapply red_call with(tyargs:=[tptr eu_ty;tptr vec_ty;tint])(tyres:=tvoid)(cconv:=struct_cc);
      [exact FD| |reflexivity|reflexivity].
     repeat(econstructor;[reflexivity|]);constructor.
 - eapply CONTRACT;[exact READY|].
   intros mr RB KEEP RF;cbn[call_cont];apply return_to_caller_total.
   assert(OUTPTRR:Mem.load Mint64 mr bpout 0=Some(Vptr bo Ptrofs.zero)).
   { eapply Mem.load_unchanged_on;[exact RF| |exact OUTPTR].
     intros i HI;split;[eapply entry_loaded_valid;exact OUTPTR|exact DPR]. }
   assert(PC_R:Mem.range_perm mr bc 0 12 Cur Writable)by(eapply range_perm_access_preserved;[exact KEEP|exact PC]).
   assert(PO_R:Mem.range_perm mr bo 0 12 Cur Writable)by(eapply range_perm_access_preserved;[exact KEEP|exact PO]).
   destruct(Mem.range_perm_storebytes mr bc 0(entry_symbolic_bytes x y))as[mc SC1].
   { rewrite entry_symbolic_bytes_length;exact PC_R. }
   assert(BC:Mem.loadbytes mc bc 0 12=Some(entry_symbolic_bytes x y)).
   { exact(Mem.loadbytes_storebytes_same _ _ _ _ _ SC1). }
   assert(KEEP1:access_preserved mr mc)by(intros ch b ofs p VA;eapply Mem.storebytes_valid_access_1;eauto).
   assert(OUTPTRC:Mem.load Mint64 mc bpout 0=Some(Vptr bo Ptrofs.zero)).
   { rewrite(Mem.load_storebytes_other _ _ _ _ _ SC1 Mint64 bpout 0)by auto;exact OUTPTRR. }
   assert(PO_C:Mem.range_perm mc bo 0 12 Cur Writable)by(eapply range_perm_access_preserved;[exact KEEP1|exact PO_R]).
   destruct(Mem.range_perm_storebytes mc bo 0(entry_symbolic_bytes x y))as[mf SC2].
   { rewrite entry_symbolic_bytes_length;exact PO_C. }
   eapply comma_head_total;try reflexivity.
   eapply copy_eulers_total with(src:=br)(dst:=bc)(mf:=mc)(bytes:=entry_symbolic_bytes x y);try reflexivity.
   + apply local_euler_lvalue;exact LC.
   + apply local_euler_value;exact LR.
   + exact DRC.
   + exact RB.
   + exact SC1.
   + apply do_value_total;apply skip_sequence_total;apply sequence_total;apply do_total.
     eapply copy_eulers_total with(src:=bc)(dst:=bo)(mf:=mf)(bytes:=entry_symbolic_bytes x y);try reflexivity.
     * eapply output_lvalue;eauto.
     * apply local_euler_value;exact LC.
     * exact DCO.
     * exact BC.
     * exact SC2.
     * apply do_value_total;apply skip_sequence_total;apply END.
       -- exact(Mem.loadbytes_storebytes_same _ _ _ _ _ SC2).
       -- intros ch b ofs p VA;eapply Mem.storebytes_valid_access_1;[exact SC2|]. apply KEEP1,KEEP;exact VA.
       -- eapply Mem.unchanged_on_trans with(m2:=mr).
          ++ eapply Mem.unchanged_on_implies;[exact RF|]. intros b ofs H VB;tauto.
          ++ eapply Mem.unchanged_on_trans with(m2:=mc).
             ** eapply Mem.storebytes_unchanged_on;[exact SC1|]. intros i HI H;tauto.
             ** eapply Mem.storebytes_unchanged_on;[exact SC2|]. intros i HI H;tauto.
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
 intros Q k m bo bs sb tb x y CONTRACT READY END.
 set(decl:=fn_params A.f_stab_sp_to_eulers_i++fn_vars A.f_stab_sp_to_eulers_i).
 assert(ND:NoDup(map fst decl))by(unfold decl;repeat constructor;cbn;intuition discriminate).
 destruct(Cexec.do_alloc_variables X.ge empty_env m decl)as[e ma]eqn:ALLOC.
 assert(AV:alloc_variables X.ge empty_env m decl e ma).
 { pose proof(Cexec.do_alloc_variables_sound X.ge decl empty_env m)as H;rewrite ALLOC in H;exact H. }
 assert(ALL:forall id ty,In(id,ty)decl ->exists b,
 e!id=Some(b,ty) /\~Mem.valid_block m b /\Mem.range_perm ma b 0(sizeof X.ge ty)Cur Freeable).
 { intros id ty IN;pose proof(allocated_variable X.ge decl empty_env m id ty ND IN)as H.
   rewrite ALLOC in H;destruct H as(b&L&F&V&P);exists b;auto. }
 destruct(ALL A.__res(tptr eu_ty)ltac:(unfold decl;cbn;intuition congruence))as(bpout&LO&FPO&PPO).
 destruct(ALL A._sp(tptr sp_ty)ltac:(unfold decl;cbn;intuition congruence))as(bpsp&LS&FPS&PPS).
 destruct(ALL A.__res__2 eu_ty ltac:(unfold decl;cbn;intuition congruence))as(br&LR&FR&PR).
 destruct(ALL A._eulers__3 eu_ty ltac:(unfold decl;cbn;intuition congruence))as(bc&LC&FC&PC).
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated X.ge decl empty_env m
   ltac:(intros id b ty H;discriminate H)ltac:(intros id1 id2 b t1 t2 H;discriminate H))as H.
   rewrite ALLOC in H;exact H. }
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block m b).
 { intros id b ty LOOK;pose proof(allocated_environment_origin X.ge decl m e ma AV id b ty LOOK)as IN.
   destruct(ALL id ty IN)as(bx&LX&FX&PX);rewrite LOOK in LX;injection LX as EQ;subst bx;exact FX. }
 assert(FREEA:forall id b ty,e!id=Some(b,ty)->Mem.range_perm ma b 0(sizeof X.ge ty)Cur Freeable).
 { intros id b ty LOOK;pose proof(allocated_environment_origin X.ge decl m e ma AV id b ty LOOK)as IN.
   destruct(ALL id ty IN)as(bx&LX&FX&PX);rewrite LOOK in LX;injection LX as EQ;subst bx;exact PX. }
 assert(NONE:e!A._stab_sp_rotate_i=None).
 { pose proof(allocation_keeps_binding X.ge decl empty_env m A._stab_sp_rotate_i
    ltac:(unfold decl;cbn;intuition discriminate))as H;rewrite ALLOC in H;exact H. }
 assert(DPSPO:bpsp<>bpout)by(eapply entry_environment_distinct;[exact SEP| |exact LS|exact LO];discriminate).
 assert(DPOR:bpout<>br)by(eapply entry_environment_distinct;[exact SEP| |exact LO|exact LR];discriminate).
 assert(DPSR:bpsp<>br)by(eapply entry_environment_distinct;[exact SEP| |exact LS|exact LR];discriminate).
 assert(DCR:bc<>br)by(eapply entry_environment_distinct;[exact SEP| |exact LC|exact LR];discriminate).
 assert(DPOC:bpout<>bc)by(eapply entry_environment_distinct;[exact SEP| |exact LO|exact LC];discriminate).
 assert(DRC:br<>bc)by(congruence).
 pose proof(WarmMemory.ready_valid m bo bs sb tb x y READY)as VALID.
 inversion VALID as[|? ? VBO REST];subst.
 inversion REST as[|? ? VBS REST1];subst.
 inversion REST1 as[|? ? VSB REST2];subst.
 inversion REST2 as[|? ? VTB REST3];subst.
 assert(DCO:bc<>bo)by(congruence).
 assert(DRBS:br<>bs)by(congruence).
 assert(DRSB:br<>sb)by(congruence).
 assert(DRTB:br<>tb)by(congruence).
 assert(APO:Mem.valid_access ma Mint64 bpout 0 Writable)by(apply entry_pointer_access;exact PPO).
 assert(APS:Mem.valid_access ma Mint64 bpsp 0 Writable)by(apply entry_pointer_access;exact PPS).
 destruct(Mem.valid_access_store ma Mint64 bpout 0(Vptr bo Ptrofs.zero)APO)as[mb0 SO].
 assert(APS0:Mem.valid_access mb0 Mint64 bpsp 0 Writable)by(eapply Mem.store_valid_access_1;eauto).
 destruct(Mem.valid_access_store mb0 Mint64 bpsp 0(Vptr bs Ptrofs.zero)APS0)as[mb SP].
 assert(BIND:bind_parameters X.ge e ma(fn_params A.f_stab_sp_to_eulers_i)
   [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]mb).
 { eapply bind_parameters_cons with(v1':=Vptr bo Ptrofs.zero)(b:=bpout)(m1:=mb0).
   - exact LO.
   - apply assign_scalar with(chunk:=Mint64);try reflexivity.
     change(Mem.store Mint64 ma bpout 0(Vptr bo Ptrofs.zero)=Some mb0);exact SO.
   - eapply bind_parameters_cons with(v1':=Vptr bs Ptrofs.zero)(b:=bpsp)(m1:=mb).
     + exact LS.
     + apply assign_scalar with(chunk:=Mint64);try reflexivity.
       change(Mem.store Mint64 mb0 bpsp 0(Vptr bs Ptrofs.zero)=Some mb);exact SP.
     + constructor. }
 assert(OPTR:Mem.load Mint64 mb bpout 0=Some(Vptr bo Ptrofs.zero)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ SP Mint64 bpout 0)by auto.
   exact(Mem.load_store_same _ _ _ _ _ _ SO). }
 assert(SPTR:Mem.load Mint64 mb bpsp 0=Some(Vptr bs Ptrofs.zero))by exact(Mem.load_store_same _ _ _ _ _ _ SP).
 assert(FRAMEB:Mem.unchanged_on(entry_old m)m mb).
 { eapply Mem.unchanged_on_trans with(m2:=ma).
   - pose proof(entry_allocation_frame X.ge decl empty_env m)as H;rewrite ALLOC in H;exact H.
   - eapply Mem.unchanged_on_trans with(m2:=mb0).
     + eapply Mem.store_unchanged_on;[exact SO|intros i HI;exact FPO].
     + eapply Mem.store_unchanged_on;[exact SP|intros i HI;exact FPS]. }
 assert(PRB:Mem.range_perm mb br 0 12 Cur Writable).
 { intros ofs BO;eapply Mem.perm_store_1;[exact SP|].
   eapply Mem.perm_store_1;[exact SO|].
   eapply Mem.perm_implies;[apply PR;exact BO|constructor]. }
 assert(PCB:Mem.range_perm mb bc 0 12 Cur Writable).
 { intros ofs BO;eapply Mem.perm_store_1;[exact SP|].
   eapply Mem.perm_store_1;[exact SO|].
   eapply Mem.perm_implies;[apply PC;exact BO|constructor]. }
 assert(POB:Mem.range_perm mb bo 0 12 Cur Writable).
 { intros ofs BO;eapply Mem.perm_unchanged_on;[exact FRAMEB|exact VBO|apply(WarmMemory.ready_output_perm m bo bs sb tb x y READY);exact BO]. }
 assert(READYB:warm_ready mb br bs sb tb x y).
 { eapply warm_ready_after_frame;[exact READY|exact FRAMEB|exact PRB|exact DRBS|exact DRSB|exact DRTB]. }
 eapply internal_function_total with(e:=e)(m1:=ma)(m2:=mb).
 - cbn[fn_params fn_vars var_names];repeat constructor;cbn;intuition discriminate.
 - exact ALLOC.
 - apply Cexec.sem_bind_parameters_complete;exact BIND.
 - eapply entry_guard_total;[exact LS|exact SPTR|exact(WarmMemory.ready_tag _ _ _ _ _ _ _ READYB)|exact(WarmMemory.ready_format _ _ _ _ _ _ _ READYB)|].
   eapply ltp_selected_total_cont with(bpout:=bpout)(bpsp:=bpsp)(br:=br)(bc:=bc)(sb:=sb)(tb:=tb)(x:=x)(y:=y);
    [exact CONTRACT|exact READYB|exact LO|exact LS|exact LR|exact LC|exact NONE|exact OPTR|exact SPTR|
     exact DPOR|exact DPSR|exact DCR|exact DPOC|exact DRC|exact DCO|exact PCB|exact POB|].
   intros bodym BODYBYTES BODYKEEP BODYFRAME.
   assert(FREEBODY:forall id b ty,e!id=Some(b,ty)->Mem.range_perm bodym b 0(sizeof X.ge ty)Cur Freeable).
   { intros id b ty LOOK;eapply range_perm_access_preserved;[exact BODYKEEP|].
     intros ofs BO;eapply Mem.perm_store_1;[exact SP|].
     eapply Mem.perm_store_1;[exact SO|]. apply(FREEA id b ty LOOK);exact BO. }
   destruct(free_environment X.ge e bodym SEP FREEBODY)as[mf[FREE[LOADFREE ACCESSFREE]]].
   assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False).
   { intros b VB id ty LOOK;exact(FRESH id b ty LOOK VB). }
   eapply return_none_total;[exact FREE|]. apply END.
   + rewrite(free_environment_bytes_frame X.ge e bodym mf FREE bo 0 12)by(apply OUT;exact VBO).
     exact BODYBYTES.
   + intros ch b ofs p VA.
     assert(VB:Mem.valid_block m b)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor]).
     apply ACCESSFREE;[apply OUT;exact VB|]. apply BODYKEEP.
     eapply Mem.store_valid_access_1;[exact SP|].
     eapply Mem.store_valid_access_1;[exact SO|].
     pose proof(allocation_access X.ge decl empty_env m ch b ofs p VA)as H;rewrite ALLOC in H;exact H.
   + eapply Mem.unchanged_on_trans with(m2:=mb).
     * eapply Mem.unchanged_on_implies;[exact FRAMEB|]. intros b ofs H VB;tauto.
     * eapply Mem.unchanged_on_trans with(m2:=bodym).
       -- eapply Mem.unchanged_on_implies;[exact BODYFRAME|].
          intros b ofs[VB NE]VBM;repeat split;try assumption;intro EQ;subst b;contradiction.
       -- eapply Mem.unchanged_on_implies.
          ++ eapply entry_free_environment_frame;[exact FREE|exact FRESH].
          ++ intros b ofs H VB;tauto.
Qed.
Print Assumptions entry_total_from_rotation_cont.

From StabWarmSupport Require Import RotationTotal.
Theorem actual_entry_rotation_total_contract : entry_rotation_total_contract.
Proof.
 intros Q k m ret src sb tb x y READY END.
 eapply warm_rotation_total_cont;[exact READY|].
 intros mf BYTES KEEP FRAME;apply END;[exact BYTES|exact KEEP|exact FRAME].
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
 intros;eapply entry_total_from_rotation_cont;[exact actual_entry_rotation_total_contract|eassumption|eassumption].
Qed.

Theorem warm_entry_total : forall args m,
 warm_precondition args m ->total X.ge(fun _ _=>True)(X.entry args m).
Proof.
 intros args m(bo&bs&sb&tb&x&y&EQ&READY);subst args.
 eapply warm_entry_total_cont;[exact READY|].
 intros mf BYTES KEEP FRAME;cbn[call_cont];constructor;exact I.
Qed.
Print Assumptions actual_entry_rotation_total_contract.
Print Assumptions warm_entry_total_cont.
Print Assumptions warm_entry_total.
