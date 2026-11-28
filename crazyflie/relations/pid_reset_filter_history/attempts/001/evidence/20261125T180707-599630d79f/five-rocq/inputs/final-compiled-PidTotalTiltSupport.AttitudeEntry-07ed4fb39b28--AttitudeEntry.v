From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From PprzTrigRelationSupport Require Import PureEval PureProgress.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeInitialMemory.
Import ListNotations.
Open Scope Z_scope.
Local Transparent Archi.ptr64.
Module A:=PidTiltAttitude.Source.
Module X:=PidTiltAttitude.Execution.
Local Transparent A.prog.

Definition eu_ty := Tstruct A._Int32Eulers noattr.
Definition sp_ty := Tstruct A._StabilizationSetpoint noattr.
Definition sp_union_ty := Tunion A.__224 noattr.
Definition ltp_ty := Tstruct A.__225 noattr.
Definition vec_ty := Tstruct A._Int32Vect2 noattr.
Definition struct_cc := {|cc_vararg:=None;cc_unproto:=false;cc_structret:=true|}.
Definition rotate_ty := Tfunction[tptr eu_ty;tptr vec_ty;tint]tvoid struct_cc.
Definition sp_read := Evalof(Evar A._sp(tptr sp_ty))(tptr sp_ty).
Definition out_read := Evalof(Evar A.__res(tptr eu_ty))(tptr eu_ty).
Definition sp_value := Evalof(Ederef sp_read sp_ty)sp_ty.
Definition sp_tag := Evalof(Efield sp_value A._type tint)tint.
Definition sp_format := Evalof(Efield sp_value A._format tint)tint.
Definition tag_test(n:Z) := Ebinop Oeq sp_tag(Eval(Vint(Int.repr n))tint)tint.
Definition format_test := Ebinop Oeq sp_format(Eval(Vint Int.zero)tint)tint.
Definition sp_union := Evalof(Efield sp_value A._sp sp_union_ty)sp_union_ty.
Definition sp_ltp := Evalof(Efield sp_union A._ltp_i ltp_ty)ltp_ty.
Definition vector_ptr := Eaddrof(Efield sp_ltp A._vect vec_ty)(tptr vec_ty).
Definition heading_read := Evalof(Efield sp_ltp A._heading tint)tint.
Definition rotate_rf := Evalof(Evar A._stab_sp_rotate_i rotate_ty)rotate_ty.
Definition result_ptr := Eaddrof(Evar A.__res__2 eu_ty)(tptr eu_ty).
Definition rotate_args := Econs result_ptr(Econs vector_ptr(Econs heading_read Enil)).
Definition local_copy_lhs := Evar A._eulers__3 eu_ty.
Definition local_copy_rhs := Evalof(Evar A.__res__2 eu_ty)eu_ty.
Definition output_copy_lhs := Ederef out_read eu_ty.
Definition output_copy_rhs := Evalof(Evar A._eulers__3 eu_ty)eu_ty.
Definition ltp_selected :=
 Ssequence(Sdo(Ecomma(Ecall rotate_rf rotate_args tvoid)
   (Eassign local_copy_lhs local_copy_rhs eu_ty)eu_ty))
 (Ssequence(Sdo(Eassign output_copy_lhs output_copy_rhs eu_ty))(Sreturn None)).
Definition euler_branch :=
 match fn_body A.f_stab_sp_to_eulers_i with Sifthenelse _ yes _=>yes|_=>Sskip end.
Definition quat_branch :=
 match fn_body A.f_stab_sp_to_eulers_i with Sifthenelse _ _(Sifthenelse _ yes _)=>yes|_=>Sskip end.
Definition ltp_float_branch :=
 match fn_body A.f_stab_sp_to_eulers_i with
 Sifthenelse _ _(Sifthenelse _ _(Sifthenelse _(Sifthenelse _ _ no)_))=>no|_=>Sskip end.
Definition fallback_branch :=
 match fn_body A.f_stab_sp_to_eulers_i with
 Sifthenelse _ _(Sifthenelse _ _(Sifthenelse _ _ no))=>no|_=>Sskip end.
Lemma actual_entry_body_shape :
 fn_body A.f_stab_sp_to_eulers_i =
 Sifthenelse(tag_test 1)euler_branch
 (Sifthenelse(Eseqor(tag_test 0)(tag_test 4)tint)quat_branch
 (Sifthenelse(tag_test 2)(Sifthenelse format_test ltp_selected ltp_float_branch)fallback_branch)).
Proof. reflexivity. Qed.

Lemma ptr_read_value e m id ty local ptr :
 e!id=Some(local,tptr ty) -> Mem.load Mint64 m local 0=Some ptr ->
 pure_rval X.ge e m(Evalof(Evar id(tptr ty))(tptr ty))=Some ptr.
Proof.
 intros LOOK LOAD;cbn[pure_rval pure_lval];rewrite dec_eq_true,LOOK,dec_eq_true.
 cbv [Cexec.do_deref_loc tptr access_mode type_is_volatile attr_of_type attr_volatile noattr Mptr Archi.ptr64].
 unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[rewrite LOAD;reflexivity|].
 change(0+8<=18446744073709551616);lia.
Qed.
Lemma sp_read_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 pure_rval X.ge e m sp_read=Some(Vptr bs Ptrofs.zero).
Proof. intros;eapply ptr_read_value;eauto. Qed.
Lemma sp_value_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 pure_rval X.ge e m sp_value=Some(Vptr bs Ptrofs.zero).
Proof.
 intros LOOK LOAD.
 unfold sp_value;cbn[pure_rval];rewrite dec_eq_true.
 cbn[pure_lval]. fold(pure_rval X.ge e m). rewrite(sp_read_value e m local bs LOOK LOAD);reflexivity.
Qed.

Lemma entry_deref_value ge ty ch m b ofs v :
 type_is_volatile ty=false -> access_mode ty=By_value ch ->
 Ptrofs.unsigned ofs+size_chunk ch<=Ptrofs.modulus ->
 Mem.load ch m b(Ptrofs.unsigned ofs)=Some v ->
 Cexec.do_deref_loc ge PureEval.quiet_world ty m b ofs Full=Some(PureEval.quiet_world,E0,v).
Proof.
 intros VOL MODE B LOAD;cbn[Cexec.do_deref_loc];rewrite MODE,VOL.
 unfold Mem.loadv;rewrite zle_true by exact B;rewrite LOAD;reflexivity.
Qed.
Lemma sp_tag_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2)) ->
 pure_rval X.ge e m sp_tag=Some(Vint(Int.repr 2)).
Proof.
 intros LOOK PTR LOAD.
 cbn[pure_rval sp_tag]. rewrite dec_eq_true.
 cbn[pure_lval]. fold(pure_rval X.ge e m). rewrite(sp_value_value e m local bs LOOK PTR).
 change(match Cexec.do_deref_loc X.ge PureEval.quiet_world tint m bs Ptrofs.zero Full with
 |Some(_,_,v)=>Some v|None=>None end=Some(Vint(Int.repr 2))).
 erewrite entry_deref_value;[reflexivity|reflexivity|reflexivity|change(4<=18446744073709551616);lia|exact LOAD].
Qed.
Lemma sp_format_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 4=Some(Vint Int.zero) ->
 pure_rval X.ge e m sp_format=Some(Vint Int.zero).
Proof.
 intros LOOK PTR LOAD.
 cbn[pure_rval sp_format]. rewrite dec_eq_true.
 cbn[pure_lval]. fold(pure_rval X.ge e m). rewrite(sp_value_value e m local bs LOOK PTR).
 change(match Cexec.do_deref_loc X.ge PureEval.quiet_world tint m bs(Ptrofs.repr 4)Full with
 |Some(_,_,v)=>Some v|None=>None end=Some(Vint Int.zero)).
 erewrite entry_deref_value;[reflexivity|reflexivity|reflexivity|change(8<=18446744073709551616);lia|exact LOAD].
Qed.
Lemma tag_test_value e m local bs n :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2)) ->
 pure_rval X.ge e m(tag_test n)=Some(Val.of_bool(Int.eq(Int.repr 2)(Int.repr n))).
Proof.
 intros LOOK PTR LOAD.
 change(match pure_rval X.ge e m sp_tag with
 |Some v=>sem_binary_operation X.ge Oeq v tint(Vint(Int.repr n))tint m|None=>None end=Some(Val.of_bool(Int.eq(Int.repr 2)(Int.repr n)))).
 rewrite(sp_tag_value e m local bs LOOK PTR LOAD);reflexivity.
Qed.
Lemma format_test_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 4=Some(Vint Int.zero) ->
 pure_rval X.ge e m format_test=Some(Vint Int.one).
Proof.
 intros LOOK PTR LOAD.
 change(match pure_rval X.ge e m sp_format with
 |Some v=>sem_binary_operation X.ge Oeq v tint(Vint Int.zero)tint m|None=>None end=Some(Vint Int.one)).
 rewrite(sp_format_value e m local bs LOOK PTR LOAD);reflexivity.
Qed.

Definition entry_result_bytes : list memval :=
 encode_val Mint32(Vint(Int.repr 2857))++
 encode_val Mint32(Vint(Int.repr(-2858)))++
 encode_val Mint32(Vint Int.zero).
Lemma entry_result_bytes_length : length entry_result_bytes=12%nat.
Proof. reflexivity. Qed.

Definition entry_rotate_contract : Prop :=
 forall m br bs sb tb,
 attitude_ready m br bs sb tb ->
 exists mf,
 Cstrategy.eval_funcall X.ge m(Internal A.f_stab_sp_rotate_i)
  [Vptr br Ptrofs.zero;Vptr bs(Ptrofs.repr 8);Vint Int.zero]E0 mf Vundef /\
 Mem.loadbytes mf br 0 12=Some entry_result_bytes /\
 access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>br)m mf.

Lemma sp_union_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 pure_rval X.ge e m sp_union=Some(Vptr bs(Ptrofs.repr 8)).
Proof.
 intros LOOK PTR;cbn[pure_rval sp_union];rewrite dec_eq_true.
 cbn[pure_lval];fold(pure_rval X.ge e m).
 rewrite(sp_value_value e m local bs LOOK PTR);reflexivity.
Qed.
Lemma sp_ltp_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 pure_rval X.ge e m sp_ltp=Some(Vptr bs(Ptrofs.repr 8)).
Proof.
 intros LOOK PTR;cbn[pure_rval sp_ltp];rewrite dec_eq_true.
 cbn[pure_lval];fold(pure_rval X.ge e m).
 rewrite(sp_union_value e m local bs LOOK PTR);reflexivity.
Qed.
Lemma vector_ptr_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 pure_rval X.ge e m vector_ptr=Some(Vptr bs(Ptrofs.repr 8)).
Proof.
 intros LOOK PTR;cbn[pure_rval vector_ptr pure_lval];fold(pure_rval X.ge e m).
 rewrite(sp_ltp_value e m local bs LOOK PTR);reflexivity.
Qed.
Lemma heading_value e m local bs :
 e!A._sp=Some(local,tptr sp_ty) -> Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 16=Some(Vint Int.zero) ->
 pure_rval X.ge e m heading_read=Some(Vint Int.zero).
Proof.
 intros LOOK PTR LOAD;cbn[pure_rval heading_read];rewrite dec_eq_true.
 cbn[pure_lval];fold(pure_rval X.ge e m).
 rewrite(sp_ltp_value e m local bs LOOK PTR).
 change(match Cexec.do_deref_loc X.ge PureEval.quiet_world tint m bs(Ptrofs.repr 16)Full with
 |Some(_,_,v)=>Some v|None=>None end=Some(Vint Int.zero)).
 erewrite entry_deref_value;[reflexivity|reflexivity|reflexivity|change(20<=18446744073709551616);lia|exact LOAD].
Qed.
Lemma local_euler_value e m id b :
 e!id=Some(b,eu_ty) ->
 pure_rval X.ge e m(Evalof(Evar id eu_ty)eu_ty)=Some(Vptr b Ptrofs.zero).
Proof.
 intros LOOK;cbn[pure_rval pure_lval];rewrite dec_eq_true,LOOK,dec_eq_true;reflexivity.
Qed.
Lemma local_euler_lvalue e m id b :
 e!id=Some(b,eu_ty) ->
 pure_lval X.ge e m(Evar id eu_ty)=Some(b,Ptrofs.zero,Full).
Proof. intros LOOK;cbn[pure_lval];rewrite LOOK,dec_eq_true;reflexivity. Qed.
Lemma output_lvalue e m local bo :
 e!A.__res=Some(local,tptr eu_ty) ->
 Mem.load Mint64 m local 0=Some(Vptr bo Ptrofs.zero) ->
 pure_lval X.ge e m output_copy_lhs=Some(bo,Ptrofs.zero,Full).
Proof.
 intros LOOK PTR;cbn[pure_lval output_copy_lhs];fold(pure_rval X.ge e m).
 unfold out_read;rewrite(ptr_read_value e m A.__res eu_ty local(Vptr bo Ptrofs.zero)LOOK PTR);reflexivity.
Qed.
Lemma result_ptr_value e m b :
 e!A.__res__2=Some(b,eu_ty) ->
 pure_rval X.ge e m result_ptr=Some(Vptr b Ptrofs.zero).
Proof. intros LOOK;cbn[pure_rval result_ptr pure_lval];rewrite LOOK,dec_eq_true;reflexivity. Qed.
Lemma rotate_rf_value e m bf :
 e!A._stab_sp_rotate_i=None ->Genv.find_symbol X.ge A._stab_sp_rotate_i=Some bf ->
 pure_rval X.ge e m rotate_rf=Some(Vptr bf Ptrofs.zero).
Proof.
 intros LOOK SYMBOL;cbn[pure_rval rotate_rf pure_lval];rewrite dec_eq_true,LOOK,SYMBOL;reflexivity.
Qed.
Lemma actual_rotate_symbol_exists : exists bf,
 Genv.find_symbol X.ge A._stab_sp_rotate_i=Some bf /\
 Genv.find_funct X.ge(Vptr bf Ptrofs.zero)=Some(Internal A.f_stab_sp_rotate_i).
Proof.
 assert(D:(AST.prog_defmap A.prog)!A._stab_sp_rotate_i=Some(Gfun(Internal A.f_stab_sp_rotate_i)))
  by(vm_compute;reflexivity).
 apply Genv.find_def_symbol in D. destruct D as[bf[SYMBOL DEF]].
 exists bf;split;[exact SYMBOL|].
 rewrite Genv.find_funct_find_funct_ptr;apply Genv.find_funct_ptr_iff;exact DEF.
Qed.

Lemma entry_pure_expression e m a v :
 simple a=true ->source_simple a=true ->pure_rval X.ge e m a=Some v ->
 Cstrategy.eval_expression X.ge e m a E0 m v.
Proof.
 intros SA SS EV;apply simple_expression;[|exact SS].
 apply(proj1(pure_eval_big a X.ge e m SA));exact EV.
Qed.
Lemma entry_guard_select e m local bs mf out :
 e!A._sp=Some(local,tptr sp_ty) ->
 Mem.load Mint64 m local 0=Some(Vptr bs Ptrofs.zero) ->
 Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2)) ->
 Mem.load Mint32 m bs 4=Some(Vint Int.zero) ->
 Cstrategy.exec_stmt X.ge e m ltp_selected E0 mf out ->
 Cstrategy.exec_stmt X.ge e m(fn_body A.f_stab_sp_to_eulers_i)E0 mf out.
Proof.
 intros LOOK PTR TAG FORMAT BODY;rewrite actual_entry_body_shape.
 replace E0 with(E0**E0)by reflexivity.
 eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.zero)(b:=false).
 - apply entry_pure_expression;try reflexivity.
   rewrite(tag_test_value e m local bs 1 LOOK PTR TAG);reflexivity.
 - reflexivity.
 - replace E0 with(E0**E0)by reflexivity.
   eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.zero)(b:=false).
   + assert(V0:Cstrategy.eval_simple_rvalue X.ge e m(tag_test 0)(Vint Int.zero)).
     { apply(proj1(pure_eval_big(tag_test 0)X.ge e m ltac:(reflexivity))).
       rewrite(tag_test_value e m local bs 0 LOOK PTR TAG);reflexivity. }
     assert(V4:Cstrategy.eval_simple_rvalue X.ge e m(tag_test 4)(Vint Int.zero)).
     { apply(proj1(pure_eval_big(tag_test 4)X.ge e m ltac:(reflexivity))).
       rewrite(tag_test_value e m local bs 4 LOOK PTR TAG);reflexivity. }
     eapply Cstrategy.eval_expression_intro with(a':=Eval(Vint Int.zero)tint);[|constructor].
     replace E0 with(E0**E0)by reflexivity.
     eapply Cstrategy.eval_seqor_false with(a1':=tag_test 0)(a2':=tag_test 4)
       (v1:=Vint Int.zero)(v2:=Vint Int.zero).
     * eapply(proj1(simple_eval_expr_refl X.ge e m));[exact V0|reflexivity].
     * exact V0.
     * reflexivity.
     * eapply(proj1(simple_eval_expr_refl X.ge e m));[exact V4|reflexivity].
     * exact V4.
     * reflexivity.
   + reflexivity.
   + replace E0 with(E0**E0)by reflexivity.
     eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.one)(b:=true).
     * apply entry_pure_expression;try reflexivity.
       rewrite(tag_test_value e m local bs 2 LOOK PTR TAG);reflexivity.
     * reflexivity.
     * replace E0 with(E0**E0)by reflexivity.
       eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.one)(b:=true).
       -- apply entry_pure_expression;try reflexivity.
          apply format_test_value with(local:=local)(bs:=bs);assumption.
       -- reflexivity.
       -- exact BODY.
Qed.

Lemma copy_eulers_exec e m lhs rhs src dst :
 typeof lhs=eu_ty ->typeof rhs=eu_ty ->
 source_simple lhs=true ->source_simple rhs=true ->
 Cstrategy.eval_simple_lvalue X.ge e m lhs dst Ptrofs.zero Full ->
 Cstrategy.eval_simple_rvalue X.ge e m rhs(Vptr src Ptrofs.zero) ->
 src<>dst ->Mem.loadbytes m src 0 12=Some entry_result_bytes ->
 Mem.range_perm m dst 0 12 Cur Writable ->
 exists mf,
 Cstrategy.exec_stmt X.ge e m(Sdo(Eassign lhs rhs eu_ty))E0 mf Out_normal /\
 Mem.storebytes m dst 0 entry_result_bytes=Some mf /\
 Mem.loadbytes mf dst 0 12=Some entry_result_bytes /\
 access_preserved m mf.
Proof.
 intros TL TR SL SR LL RR NE BYTES PERM.
 destruct(Mem.range_perm_storebytes m dst 0 entry_result_bytes PERM)as[mf STORE].
 exists mf;split.
 - eapply atomic_assign with(b:=dst)(ofs:=Ptrofs.zero)(bf:=Full)
   (v:=Vptr src Ptrofs.zero)(vc:=Vptr src Ptrofs.zero)(v':=Vptr src Ptrofs.zero).
   + exact LL.
   + exact SL.
   + exact RR.
   + exact SR.
   + rewrite TL,TR;reflexivity.
   + rewrite TL. eapply assign_loc_copy with(bytes:=entry_result_bytes);try reflexivity.
     * change(4|0);exists 0;lia.
     * change(4|0);exists 0;lia.
     * left;exact NE.
     * exact BYTES.
     * exact STORE.
   + symmetry;exact TL.
 - split;[exact STORE|]. split.
   + exact(Mem.loadbytes_storebytes_same _ _ _ _ _ STORE).
   + intros ch b ofs p VA;eapply Mem.storebytes_valid_access_1;eauto.
Qed.

Lemma copy_eulers_expr e m lhs rhs src dst mf :
 typeof lhs=eu_ty ->typeof rhs=eu_ty ->
 source_simple lhs=true ->source_simple rhs=true ->
 Cstrategy.eval_simple_lvalue X.ge e m lhs dst Ptrofs.zero Full ->
 Cstrategy.eval_simple_rvalue X.ge e m rhs(Vptr src Ptrofs.zero) ->
 src<>dst ->Mem.loadbytes m src 0 12=Some entry_result_bytes ->
 Mem.storebytes m dst 0 entry_result_bytes=Some mf ->
 Cstrategy.eval_expr X.ge e m RV(Eassign lhs rhs eu_ty)E0 mf(Eval(Vptr src Ptrofs.zero)eu_ty).
Proof.
 intros TL TR SL SR LL RR NE BYTES STORE.
 replace E0 with(E0**E0**E0)by reflexivity.
 eapply Cstrategy.eval_assign with(l':=lhs)(r':=rhs)(v:=Vptr src Ptrofs.zero)(v1:=Vptr src Ptrofs.zero)
   (b:=dst)(ofs:=Ptrofs.zero)(bf:=Full).
 - eapply(proj2(simple_eval_expr_refl X.ge e m));eauto.
 - eapply(proj1(simple_eval_expr_refl X.ge e m));eauto.
 - exact LL.
 - exact RR.
 - rewrite TL,TR;reflexivity.
 - rewrite TL. eapply assign_loc_copy with(bytes:=entry_result_bytes);try reflexivity.
   + change(4|0);exists 0;lia.
   + change(4|0);exists 0;lia.
   + left;exact NE.
   + exact BYTES.
   + exact STORE.
 - symmetry;exact TL.
Qed.
Lemma entry_loaded_valid m ch b ofs v :
 Mem.load ch m b ofs=Some v ->Mem.valid_block m b.
Proof.
 intros H;eapply Mem.valid_access_valid_block.
 eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact H|constructor].
Qed.

Lemma ltp_selected_exec e m bo bs sb tb bpout bpsp br bc :
 entry_rotate_contract ->attitude_ready m br bs sb tb ->
 e!A.__res=Some(bpout,tptr eu_ty) ->e!A._sp=Some(bpsp,tptr sp_ty) ->
 e!A.__res__2=Some(br,eu_ty) ->e!A._eulers__3=Some(bc,eu_ty) ->
 e!A._stab_sp_rotate_i=None ->
 Mem.load Mint64 m bpout 0=Some(Vptr bo Ptrofs.zero) ->
 Mem.load Mint64 m bpsp 0=Some(Vptr bs Ptrofs.zero) ->
 bpout<>br ->bpsp<>br ->bc<>br ->bpout<>bc ->br<>bc ->bc<>bo ->
 Mem.range_perm m bc 0 12 Cur Writable ->Mem.range_perm m bo 0 12 Cur Writable ->
 exists mf,Cstrategy.exec_stmt X.ge e m ltp_selected E0 mf(Out_return None) /\
 Mem.loadbytes mf bo 0 12=Some entry_result_bytes /\
 access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>br /\ b<>bc /\ b<>bo)m mf.
Proof.
 intros CONTRACT READY LO LS LR LC NONE OUTPTR SPPTR DPR DPS DCR DPC DRC DCO PC PO.
 destruct(actual_rotate_symbol_exists)as[bf[FS FD]].
 destruct(CONTRACT m br bs sb tb READY)as[mr[ROT[RB[KEEP RF]]]].
 assert(OUTPTRR:Mem.load Mint64 mr bpout 0=Some(Vptr bo Ptrofs.zero)).
 { eapply Mem.load_unchanged_on;[exact RF| |exact OUTPTR].
   intros i HI;split;[eapply entry_loaded_valid;exact OUTPTR|exact DPR]. }
 assert(PC_R:Mem.range_perm mr bc 0 12 Cur Writable).
 { eapply range_perm_access_preserved;[exact KEEP|exact PC]. }
 assert(PO_R:Mem.range_perm mr bo 0 12 Cur Writable).
 { eapply range_perm_access_preserved;[exact KEEP|exact PO]. }
 assert(LLC:Cstrategy.eval_simple_lvalue X.ge e mr local_copy_lhs bc Ptrofs.zero Full).
 { apply(proj2(pure_eval_big local_copy_lhs X.ge e mr ltac:(reflexivity))).
   apply local_euler_lvalue;exact LC. }
 assert(RRC:Cstrategy.eval_simple_rvalue X.ge e mr local_copy_rhs(Vptr br Ptrofs.zero)).
 { apply(proj1(pure_eval_big local_copy_rhs X.ge e mr ltac:(reflexivity))).
   apply local_euler_value;exact LR. }
 destruct(copy_eulers_exec e mr local_copy_lhs local_copy_rhs br bc
   eq_refl eq_refl eq_refl eq_refl LLC RRC DRC RB PC_R)as[mc[COPY1[SC1[BC KEEP1]]]].
 assert(OUTPTRC:Mem.load Mint64 mc bpout 0=Some(Vptr bo Ptrofs.zero)).
 { rewrite(Mem.load_storebytes_other _ _ _ _ _ SC1 Mint64 bpout 0)by auto.
   exact OUTPTRR. }
 assert(PO_C:Mem.range_perm mc bo 0 12 Cur Writable).
 { eapply range_perm_access_preserved;[exact KEEP1|exact PO_R]. }
 assert(LLO:Cstrategy.eval_simple_lvalue X.ge e mc output_copy_lhs bo Ptrofs.zero Full).
 { apply(proj2(pure_eval_big output_copy_lhs X.ge e mc ltac:(reflexivity))).
   eapply output_lvalue;eauto. }
 assert(RRO:Cstrategy.eval_simple_rvalue X.ge e mc output_copy_rhs(Vptr bc Ptrofs.zero)).
 { apply(proj1(pure_eval_big output_copy_rhs X.ge e mc ltac:(reflexivity))).
   apply local_euler_value;exact LC. }
 destruct(copy_eulers_exec e mc output_copy_lhs output_copy_rhs bc bo
   eq_refl eq_refl eq_refl eq_refl LLO RRO DCO BC PO_C)as[mf[COPY2[SC2[BOUT KEEP2]]]].
 exists mf;split.
 - unfold ltp_selected. apply sequence_normal with(ma:=mc).
   + eapply Cstrategy.exec_Sdo.
     eapply Cstrategy.eval_expression_intro with(a':=Eval(Vptr br Ptrofs.zero)eu_ty);[|constructor].
     replace E0 with(E0**E0)by reflexivity.
     eapply Cstrategy.eval_comma with(r1':=Eval Vundef tvoid)(v1:=Vundef).
     * eapply simple_call_expr with(vf:=Vptr bf Ptrofs.zero)
         (vargs:=[Vptr br Ptrofs.zero;Vptr bs(Ptrofs.repr 8);Vint Int.zero])
         (targs:=[tptr eu_ty;tptr vec_ty;tint])(tres:=tvoid)(cc:=struct_cc)
         (fd:=Internal A.f_stab_sp_rotate_i).
       -- apply(proj1(pure_eval_big rotate_rf X.ge e m ltac:(reflexivity))).
          apply rotate_rf_value;assumption.
       -- reflexivity.
       -- eapply Cstrategy.esrl_cons with(v':=Vptr br Ptrofs.zero);[|reflexivity|].
          ++ apply(proj1(pure_eval_big result_ptr X.ge e m ltac:(reflexivity))).
             apply result_ptr_value;exact LR.
          ++ eapply Cstrategy.esrl_cons with(v':=Vptr bs(Ptrofs.repr 8));[|reflexivity|].
             ** apply(proj1(pure_eval_big vector_ptr X.ge e m ltac:(reflexivity))).
                eapply vector_ptr_value;eauto.
             ** eapply Cstrategy.esrl_cons with(v':=Vint Int.zero);[|reflexivity|constructor].
                apply(proj1(pure_eval_big heading_read X.ge e m ltac:(reflexivity))).
                eapply heading_value;eauto using ready_heading.
       -- reflexivity.
       -- reflexivity.
       -- exact FD.
       -- reflexivity.
       -- exact ROT.
     * constructor.
     * eapply copy_eulers_expr;try reflexivity;eauto.
     * reflexivity.
   + apply sequence_normal with(ma:=mf);[exact COPY2|constructor].
 - split;[exact BOUT|]. split.
   + intros ch b ofs p VA;apply KEEP2;apply KEEP1;apply KEEP;exact VA.
   + eapply Mem.unchanged_on_trans with(m2:=mr).
     * eapply Mem.unchanged_on_implies;[exact RF|]. intros b ofs H VB;tauto.
     * eapply Mem.unchanged_on_trans with(m2:=mc).
       -- eapply Mem.storebytes_unchanged_on;[exact SC1|]. intros i HI H;tauto.
       -- eapply Mem.storebytes_unchanged_on;[exact SC2|]. intros i HI H;tauto.
Qed.

Definition entry_old (m:mem)(b:block)(_ofs:Z) := Mem.valid_block m b.
Lemma entry_frame_valid P m mf b :
 Mem.unchanged_on P m mf ->Mem.valid_block m b ->Mem.valid_block mf b.
Proof.
 intros H VB;unfold Mem.valid_block in *.
 eapply Pos.lt_le_trans;[exact VB|exact(Mem.unchanged_on_nextblock _ _ _ H)].
Qed.
Lemma entry_allocation_frame ge vars e m :
 Mem.unchanged_on(entry_old m)m(snd(Cexec.do_alloc_variables ge e m vars)).
Proof.
 revert e m;induction vars as[|[id ty]vars IH];intros e m;cbn[Cexec.do_alloc_variables].
 - apply Mem.unchanged_on_refl.
 - destruct(Mem.alloc m 0(sizeof ge ty))as[ma b]eqn:A.
   eapply Mem.unchanged_on_trans with(m2:=ma).
   + eapply Mem.alloc_unchanged_on;exact A.
   + eapply Mem.unchanged_on_implies;[apply IH|].
     intros bx ofs OLD VALID;exact VALID.
Qed.
Lemma ready_after_frame m mf bo br bs sb tb :
 attitude_ready m bo bs sb tb ->Mem.unchanged_on(entry_old m)m mf ->
 Mem.range_perm mf br 0 12 Cur Writable ->
 br<>bs ->br<>sb ->br<>tb ->attitude_ready mf br bs sb tb.
Proof.
 intros READY FRAME PERM NBS NS NT.
 destruct READY as[SS TS TABLE T0 TE STATUS YAW TAG FORMAT XX YY HEAD OP SP ND VALID].
 inversion VALID as[|? ? VBO VR];subst.
 inversion VR as[|? ? VBS VR1];subst.
 inversion VR1 as[|? ? VSB VR2];subst.
 inversion VR2 as[|? ? VTB VR3];subst.
 constructor.
 - exact SS.
 - exact TS.
 - intros n BN;eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VTB|apply TABLE;exact BN].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VTB|exact T0].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VTB|exact TE].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VSB|exact STATUS].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VSB|exact YAW].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact TAG].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact FORMAT].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact XX].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact YY].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact HEAD].
 - exact PERM.
 - intros i BI;eapply Mem.perm_unchanged_on;[exact FRAME|exact VBS|apply SP;exact BI].
 - inversion ND as[|? ? _ REST];subst.
   constructor;[cbn;intuition congruence|exact REST].
 - constructor.
   + eapply Mem.perm_valid_block;apply(PERM 0);lia.
   + constructor;[eapply entry_frame_valid;eauto|].
     constructor;[eapply entry_frame_valid;eauto|].
     constructor;[eapply entry_frame_valid;eauto|constructor].
Qed.
Lemma entry_free_regions_frame P regions m mf :
 Mem.free_list m regions=Some mf ->
 (forall b lo hi,In(b,lo,hi)regions ->forall ofs,lo<=ofs<hi ->~P b ofs) ->
 Mem.unchanged_on P m mf.
Proof.
 revert m;induction regions as[|[[b lo]hi]regions IH];intros m H DIS.
 - cbn[Mem.free_list]in H;inversion H;subst;apply Mem.unchanged_on_refl.
 - cbn[Mem.free_list]in H;destruct(Mem.free m b lo hi)as[ma|]eqn:FREE;try discriminate.
   eapply Mem.unchanged_on_trans with(m2:=ma).
   + eapply Mem.free_unchanged_on;[exact FREE|].
     intros ofs B;exact(DIS b lo hi(or_introl eq_refl)ofs B).
   + eapply IH;[exact H|].
     intros bx lox hix IN ofs B;exact(DIS bx lox hix(or_intror IN)ofs B).
Qed.
Lemma entry_free_environment_frame m0 ge e m mf :
 Mem.free_list m(blocks_of_env ge e)=Some mf ->
 (forall id b ty,e!id=Some(b,ty)->~Mem.valid_block m0 b) ->
 Mem.unchanged_on(entry_old m0)m mf.
Proof.
 intros FREE FRESH;eapply entry_free_regions_frame;[exact FREE|].
 intros b lo hi IN ofs RANGE;unfold blocks_of_env in IN.
 apply in_map_iff in IN as[[id[bx ty]][EQ IN]].
 cbn in EQ;injection EQ as EB EL EH;subst bx lo hi.
 unfold entry_old;apply(FRESH id b ty);apply PTree.elements_complete;exact IN.
Qed.
Lemma entry_environment_distinct e id1 id2 b1 b2 t1 t2 :
 env_separated e ->id1<>id2 ->e!id1=Some(b1,t1) ->e!id2=Some(b2,t2) ->b1<>b2.
Proof. intros SEP NE L1 L2 EQ;subst b2;apply NE;eapply SEP;eauto. Qed.
Lemma entry_pointer_access m b :
 Mem.range_perm m b 0 8 Cur Freeable ->Mem.valid_access m Mint64 b 0 Writable.
Proof.
 intros H;apply Mem.valid_access_freeable_any;split;[exact H|change(8|0);exists 0;lia].
Qed.

Theorem actual_entry_from_rotate : forall m bo bs sb tb,
 entry_rotate_contract ->attitude_ready m bo bs sb tb ->
 exists mf,Cstrategy.eval_funcall X.ge m(Internal A.f_stab_sp_to_eulers_i)
  [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]E0 mf Vundef /\
 Mem.loadbytes mf bo 0 12=Some entry_result_bytes /\
 access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>bo)m mf.
Proof.
 intros m bo bs sb tb CONTRACT READY.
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
 pose proof(ready_valid m bo bs sb tb READY)as VALID.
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
 { intros ofs BO;eapply Mem.perm_unchanged_on;[exact FRAMEB|exact VBO|apply(ready_output_perm m bo bs sb tb READY);exact BO]. }
 assert(READYB:attitude_ready mb br bs sb tb).
 { eapply ready_after_frame;[exact READY|exact FRAMEB|exact PRB|exact DRBS|exact DRSB|exact DRTB]. }
 destruct(ltp_selected_exec e mb bo bs sb tb bpout bpsp br bc CONTRACT READYB LO LS LR LC NONE
   OPTR SPTR DPOR DPSR DCR DPOC DRC DCO PCB POB)as[bodym[SELECTED[BODYBYTES[BODYKEEP BODYFRAME]]]].
 assert(BODY:Cstrategy.exec_stmt X.ge e mb(fn_body A.f_stab_sp_to_eulers_i)E0 bodym(Out_return None)).
 { eapply entry_guard_select;[exact LS|exact SPTR|exact(ready_tag _ _ _ _ _ READYB)|exact(ready_format _ _ _ _ _ READYB)|exact SELECTED]. }
 assert(FREEBODY:forall id b ty,e!id=Some(b,ty)->Mem.range_perm bodym b 0(sizeof X.ge ty)Cur Freeable).
 { intros id b ty LOOK;eapply range_perm_access_preserved;[exact BODYKEEP|].
   intros ofs BO;eapply Mem.perm_store_1;[exact SP|].
   eapply Mem.perm_store_1;[exact SO|]. apply(FREEA id b ty LOOK);exact BO. }
 destruct(free_environment X.ge e bodym SEP FREEBODY)as[mf[FREE[LOADFREE ACCESSFREE]]].
 assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False).
 { intros b VB id ty LOOK;exact(FRESH id b ty LOOK VB). }
 exists mf;split.
 - eapply Cstrategy.eval_funcall_internal with(e:=e)(m1:=ma)(m2:=mb)(m3:=bodym)(out:=Out_return None).
   + cbn[fn_params fn_vars var_names];repeat constructor;cbn;intuition discriminate.
   + exact AV.
   + exact BIND.
   + exact BODY.
   + reflexivity.
   + exact FREE.
 - split.
   + rewrite(free_environment_bytes_frame X.ge e bodym mf FREE bo 0 12)by(apply OUT;exact VBO).
     exact BODYBYTES.
   + split.
     * intros ch b ofs p VA.
       assert(VB:Mem.valid_block m b)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor]).
       apply ACCESSFREE;[apply OUT;exact VB|]. apply BODYKEEP.
       eapply Mem.store_valid_access_1;[exact SP|].
       eapply Mem.store_valid_access_1;[exact SO|].
       pose proof(allocation_access X.ge decl empty_env m ch b ofs p VA)as H;rewrite ALLOC in H;exact H.
     * eapply Mem.unchanged_on_trans with(m2:=mb).
       -- eapply Mem.unchanged_on_implies;[exact FRAMEB|]. intros b ofs H VB;tauto.
       -- eapply Mem.unchanged_on_trans with(m2:=bodym).
          ++ eapply Mem.unchanged_on_implies;[exact BODYFRAME|].
             intros b ofs[VB NE]VBM;repeat split;try assumption;intro EQ;subst b;contradiction.
          ++ eapply Mem.unchanged_on_implies.
             ** eapply entry_free_environment_frame;[exact FREE|exact FRESH].
             ** intros b ofs H VB;tauto.
Qed.

Lemma entry_append_parts {T:Type}(xs ys xs' ys':list T) :
 xs++ys=xs'++ys' ->length xs=length xs' ->xs=xs' /\ ys=ys'.
Proof.
 revert xs';induction xs as[|x xs IH];intros xs' EQ LEN;destruct xs' as[|x' xs'];cbn in *;try discriminate.
 - auto.
 - injection EQ as HX HE;subst x'. injection LEN as HL.
   destruct(IH xs' HE HL)as[H1 H2];subst;auto.
Qed.
Lemma entry_decode_int i : decode_val Mint32(encode_val Mint32(Vint i))=Vint i.
Proof. exact(decode_encode_val_general(Vint i)Mint32 Mint32). Qed.
Lemma entry_output_fields m b :
 Mem.loadbytes m b 0 12=Some entry_result_bytes ->
 Mem.load Mint32 m b 0=Some(Vint(Int.repr 2857)) /\
 Mem.load Mint32 m b 4=Some(Vint(Int.repr(-2858))) /\
 Mem.load Mint32 m b 8=Some(Vint Int.zero).
Proof.
 intros B.
 destruct(Mem.loadbytes_split m b 0 4 8 entry_result_bytes B ltac:(lia)ltac:(lia))
 as[p[t[LP[LT EQ]]]].
 assert(PL:length p=4%nat)by(exact(Mem.loadbytes_length _ _ _ _ _ LP)).
 unfold entry_result_bytes in EQ.
 destruct(entry_append_parts _ _ _ _ EQ ltac:(rewrite PL;reflexivity))as[EP ET].
 subst p t.
 destruct(Mem.loadbytes_split m b 4 4 4
  (encode_val Mint32(Vint(Int.repr(-2858)))++encode_val Mint32(Vint Int.zero))LT ltac:(lia)ltac:(lia))
 as[q[r[LQ[LR EQ2]]]].
 assert(QL:length q=4%nat)by(exact(Mem.loadbytes_length _ _ _ _ _ LQ)).
 destruct(entry_append_parts _ _ _ _ EQ2 ltac:(rewrite QL;reflexivity))as[EQP EQ3].
 subst q r.
 repeat split.
 - rewrite <- (entry_decode_int(Int.repr 2857)).
   eapply Mem.loadbytes_load;[exact LP|change(4|0);exists 0;lia].
 - rewrite <- (entry_decode_int(Int.repr(-2858))).
   eapply Mem.loadbytes_load;[exact LQ|change(4|4);exists 1;lia].
 - rewrite <- (entry_decode_int Int.zero).
   eapply Mem.loadbytes_load;[exact LR|change(4|8);exists 2;lia].
Qed.

Theorem actual_entry_csem_from_rotate : forall m bo bs sb tb,
 entry_rotate_contract ->attitude_ready m bo bs sb tb ->
 exists mf,
 star Csem.step X.ge
  (X.entry[Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]m)E0(Returnstate Vundef Kstop mf) /\
 Mem.loadbytes mf bo 0 12=Some entry_result_bytes /\
 Mem.load Mint32 mf bo 0=Some(Vint(Int.repr 2857)) /\
 Mem.load Mint32 mf bo 4=Some(Vint(Int.repr(-2858))) /\
 Mem.load Mint32 mf bo 8=Some(Vint Int.zero) /\
 access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>bo)m mf.
Proof.
 intros m bo bs sb tb CONTRACT READY.
 destruct(actual_entry_from_rotate m bo bs sb tb CONTRACT READY)as[mf[CALL[BYTES[KEEP FRAME]]]].
 destruct(entry_output_fields mf bo BYTES)as[LP[LT LY]].
 exists mf;split.
 - apply funcall_original_normal;exact CALL.
 - exact(conj BYTES(conj LP(conj LT(conj LY(conj KEEP FRAME))))).
Qed.

From PidTotalTiltSupport Require AttitudeRotate.

Theorem actual_entry_rotate_contract : entry_rotate_contract.
Proof.
 intros m br bs sb tb READY.
 destruct(AttitudeRotate.actual_rotation_exec m br bs sb tb READY)as[mf[CALL[BYTES[KEEP FRAME]]]].
 exists mf;change(Mem.loadbytes mf br 0 12=Some entry_result_bytes)in BYTES.
 exact(conj CALL(conj BYTES(conj KEEP FRAME))).
Qed.

Theorem actual_entry_csem : forall m bo bs sb tb,
 attitude_ready m bo bs sb tb ->
 exists mf,
 star Csem.step X.ge
  (X.entry[Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]m)E0(Returnstate Vundef Kstop mf) /\
 Mem.loadbytes mf bo 0 12=Some entry_result_bytes /\
 Mem.load Mint32 mf bo 0=Some(Vint(Int.repr 2857)) /\
 Mem.load Mint32 mf bo 4=Some(Vint(Int.repr(-2858))) /\
 Mem.load Mint32 mf bo 8=Some(Vint Int.zero) /\
 access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>bo)m mf.
Proof.
 intros m bo bs sb tb READY.
 apply actual_entry_csem_from_rotate with(sb:=sb)(tb:=tb).
 - exact actual_entry_rotate_contract.
 - exact READY.
Qed.

Theorem actual_entry_funcall : forall m bo bs sb tb,
 attitude_ready m bo bs sb tb ->
 exists mf,Cstrategy.eval_funcall X.ge m(Internal A.f_stab_sp_to_eulers_i)
  [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero]E0 mf Vundef /\
 Mem.loadbytes mf bo 0 12=Some entry_result_bytes /\
 access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\ b<>bo)m mf.
Proof.
 intros m bo bs sb tb READY.
 apply actual_entry_from_rotate with(sb:=sb)(tb:=tb).
 - exact actual_entry_rotate_contract.
 - exact READY.
Qed.
Print Assumptions actual_entry_rotate_contract.
Print Assumptions actual_entry_csem.
Print Assumptions actual_entry_funcall.
