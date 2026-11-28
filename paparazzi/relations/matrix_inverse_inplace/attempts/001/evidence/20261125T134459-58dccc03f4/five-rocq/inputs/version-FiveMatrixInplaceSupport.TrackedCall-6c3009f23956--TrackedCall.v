From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveGuidanceAllOrder Require Import PureDenotation CallfreeExecution PhaseComposition BlockExecution.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract Expressions Body MemoryEffects Certificates Closure.
From FiveMatrixInplaceSupport Require Import Contract Memory Expressions Body MathGuards Tracked TrackedBody.
Import ListNotations.
Local Open Scope Z_scope.
Definition declares:=fn_params Source.f_float_mat_inv_2d++fn_vars Source.f_float_mat_inv_2d.
Lemma declares_nodup:NoDup(map fst declares).
Proof. vm_compute;repeat constructor;simpl;intuition discriminate. Qed.
Theorem call_math_certificate:forall alias m bo bi po pi,Pre alias m bo bi po pi->
 exists mf P,MCP Execution.ge P(Returnstate(Vint Int.zero)Kstop mf)/\P(Execution.entry(Args bo bi po pi)m).
Proof. intros alias m bo bi po pi[LINK[W RD]].
 pose proof(writable_valid m bo po 4 ltac:(lia)W)as VO.
 pose proof(reads_valid m bi pi 4 input ltac:(lia)RD)as VI.
 destruct(Cexec.do_alloc_variables Execution.ge empty_env m declares)as[e ma]eqn:ALLOC.
 assert(AV:alloc_variables Execution.ge empty_env m declares e ma)by(pose proof(Cexec.do_alloc_variables_sound Execution.ge declares empty_env m)as H;rewrite ALLOC in H;exact H).
 assert(ALL:forall id ty,In(id,ty)declares->exists bx,e!id=Some(bx,ty)/\~Mem.valid_block m bx/\Mem.range_perm ma bx 0(sizeof Execution.ge ty)Cur Freeable).
 { intros id ty IX;pose proof(allocated_variable Execution.ge declares empty_env m id ty declares_nodup IX)as H;rewrite ALLOC in H;destruct H as(bx&L&F&V&P);exists bx;auto. }
 destruct(ALL Source._inv_out(tptr tfloat)ltac:(left;reflexivity))as[bpo[EO[FO PO]]].
 destruct(ALL Source._mat_in(tptr tfloat)ltac:(right;left;reflexivity))as[bpi[EI[FI PI]]].
 destruct(ALL Source._det tfloat ltac:(right;right;left;reflexivity))as[bd[ED[FD PD]]].
 assert(SEP:env_separated e)by(pose proof(allocation_env_separated Execution.ge declares empty_env m ltac:(intros id bx ty H;discriminate H)ltac:(intros id1 id2 bx t1 t2 H;discriminate H))as H;rewrite ALLOC in H;exact H).
 assert(OUTENV:forall q,Mem.valid_block m q->forall id ty,e!id=Some(q,ty)->False).
 { intros q V id ty LOOK;destruct(ALL id ty(allocated_environment_origin Execution.ge declares m e ma AV id q ty LOOK))as(bx&LOOK'&F&Q);rewrite LOOK in LOOK';injection LOOK' as EQ;subst bx;exact(F V). }
 assert(OP:bpo<>bpi)by(intro EQ;subst bpo;pose proof(SEP _ _ _ _ _ EO EI);discriminate).
 assert(OD:bpo<>bd)by(intro EQ;subst bpo;pose proof(SEP _ _ _ _ _ EO ED);discriminate).
 assert(ID:bpi<>bd)by(intro EQ;subst bpi;pose proof(SEP _ _ _ _ _ EI ED);discriminate).
 assert(EG:e!Source.___builtin_fabsf=None).
 { destruct(e!Source.___builtin_fabsf)as[[bx ty]|]eqn:LOOK;auto;exfalso.
 pose proof(allocated_environment_origin Execution.ge declares m e ma AV Source.___builtin_fabsf bx ty LOOK)as IN.
 cbn[declares fn_params fn_vars Source.f_float_mat_inv_2d]in IN;repeat destruct IN as[EQ|IN];try contradiction;inversion EQ. }
 assert(WO:Mem.valid_access ma Mptr bpo 0 Writable).
 { apply Mem.valid_access_freeable_any;split;[intros ofs Q;apply PO;change(0<=ofs<8);exact Q|exists 0;lia]. }
 destruct(Mem.valid_access_store ma Mptr bpo 0(Vptr bo po)WO)as[mb SO].
 assert(WI:Mem.valid_access mb Mptr bpi 0 Writable).
 { eapply Mem.store_valid_access_1;[exact SO|];apply Mem.valid_access_freeable_any;split;[intros ofs Q;apply PI;change(0<=ofs<8);exact Q|exists 0;lia]. }
 destruct(Mem.valid_access_store mb Mptr bpi 0(Vptr bi pi)WI)as[mc SI].
 assert(BIND:bind_parameters Execution.ge e ma(fn_params Source.f_float_mat_inv_2d)(Args bo bi po pi)mc).
 { eapply bind_parameters_cons;[exact EO| |].
 - eapply assign_loc_value;[reflexivity|reflexivity|];unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true by(change(8<=18446744073709551616);lia);exact SO.
 - eapply bind_parameters_cons;[exact EI| |constructor].
   eapply assign_loc_value;[reflexivity|reflexivity|];unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true by(change(8<=18446744073709551616);lia);exact SI. }
 assert(LO:Mem.load Mptr mc bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact SI||(left;exact OP));erewrite Mem.load_store_same by exact SO;reflexivity).
 assert(LI:Mem.load Mptr mc bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_same by exact SI;reflexivity).
 assert(WA:WriteRegion ma bo po 4).
 { destruct W as[AL[NW RP]];repeat split;auto;intros z B;pose proof(allocation_perm Execution.ge declares empty_env m bo z Cur Writable(RP z B))as H;rewrite ALLOC in H;exact H. }
 assert(WC:WriteRegion mc bo po 4)by(eapply writable_store_preserved;[|exact SI];eapply writable_store_preserved;[exact WA|exact SO]).
 assert(RA:Reads ma bi pi 4 input).
 { destruct RD as[AL[NW L]];repeat split;auto;intros i B;pose proof(allocation_load Execution.ge declares empty_env m Mfloat32 bi(Ptrofs.unsigned pi+4*i)(Vsingle(input i))(L i B))as H;rewrite ALLOC in H;exact H. }
 assert(RC:Reads mc bi pi 4 input).
 { eapply reads_store_preserved;[| |exact SI];[|intro EQ;subst bpi;exact(FI VI)].
 eapply reads_store_preserved;[exact RA| |exact SO];intro EQ;subst bpo;exact(FO VI). }
 assert(WD:Mem.valid_access mc Mfloat32 bd 0 Writable).
 { eapply Mem.store_valid_access_1;[exact SI|];eapply Mem.store_valid_access_1;[exact SO|];apply Mem.valid_access_freeable_any;split;[intros ofs Q;apply PD;change(0<=ofs<4);exact Q|exists 0;lia]. }
 destruct(Mem.valid_access_store mc Mfloat32 bd 0(Vsingle(d))WD)as[md SD].
 assert(WDD:WriteRegion md bo po 4)by(eapply writable_store_preserved;eauto).
 assert(EX:exists me,Writes md bo(Ptrofs.unsigned po)(outputs alias)me).
 { destruct(writes_exist(outputs alias)md bo po 4 WDD(output_bounds alias))as[me ST];exists me;exact ST. }
 destruct EX as[me BR].
 assert(FREER:forall id bx ty,e!id=Some(bx,ty)->Mem.range_perm me bx 0(sizeof Execution.ge ty)Cur Freeable).
 { intros id bx ty LOOK;destruct(ALL id ty(allocated_environment_origin Execution.ge declares m e ma AV id bx ty LOOK))as(bx'&LOOK'&F&Q);rewrite LOOK in LOOK';injection LOOK' as EQ;subst bx'.
 intros ofs RANGE;eapply writes_permissions;[exact BR|];eapply Mem.perm_store_1;[exact SD|];eapply Mem.perm_store_1;[exact SI|];eapply Mem.perm_store_1;[exact SO|];apply Q;exact RANGE. }
 destruct(free_environment Execution.ge e me SEP FREER)as[mf[FREE[KEEP ACCESS]]].
 destruct(body_math alias e mc bpo bpi bd bo bi po pi md me mf EO EI ED EG LO LI WC RC LINK ltac:(intro EQ;subst bpo;exact(FO VO))ltac:(intro EQ;subst bpi;exact(FI VO))ltac:(intro EQ;subst bd;exact(FD VO))ltac:(intro EQ;subst bd;exact(FD VI))OD ID SD BR FREE)as[P[PC PE]].
 assert(SB:Cexec.sem_bind_parameters Execution.ge quiet_world e ma(fn_params Source.f_float_mat_inv_2d)(Args bo bi po pi)=Some mc)by(apply Cexec.sem_bind_parameters_complete;exact BIND).
 assert(ND:list_norepet(var_names(fn_params Source.f_float_mat_inv_2d)++var_names(fn_vars Source.f_float_mat_inv_2d)))by(vm_compute;repeat constructor;simpl;intuition discriminate).
 pose proof(internal_unique Execution.ge Source.f_float_mat_inv_2d(Args bo bi po pi)m e ma mc ND ALLOC SB)as ENTRY.
 pose proof(mc_prepend _ _ _ _ _ ENTRY ltac:(exact I)PC PE)as CERT.
 exists mf;eexists;split;[exact CERT|left;reflexivity].
Qed.
Theorem runtime_math:forall alias m bo bi po pi,Pre alias m bo bi po pi->forall t f a k e current,
 star Csem.step Execution.ge(Execution.entry(Args bo bi po pi)m)t(ExprState f a k e current)->fp_math_guarded Execution.ge e current a.
Proof. intros alias m bo bi po pi PRE t f a k e current PATH.
 destruct(call_math_certificate alias m bo bi po pi PRE)as[mf[P[[CERT MATH]INIT]]].
 pose proof(certificate_reachable Execution.ge P(Returnstate(Vint Int.zero)Kstop mf)(Execution.entry(Args bo bi po pi)m)CERT INIT(return_stop_nostep Execution.ge(Vint Int.zero)mf)t _ PATH)as INV;exact(MATH _ INV). Qed.
Print Assumptions runtime_math.
