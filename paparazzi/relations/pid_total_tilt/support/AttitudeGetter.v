From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport.
From PprzTrigRelationSupport Require Import PureEval PureProgress PlainCore.
From PidTiltAttitude Require Import Source Execution.
Import ListNotations.
Open Scope Z_scope.
Local Transparent Archi.ptr64.
Module S := PidTiltAttitude.Source.
Module E := PidTiltAttitude.Execution.
Definition ori_type := Tstruct S._OrientationReps noattr.
Definition euler_type := Tstruct S._Int32Eulers noattr.
Definition ori_env(b:block):env := PTree.set S._orientation(b,tptr ori_type)empty_env.
Definition ori_guard := match fn_body S.f_orientationGetEulers_i with Ssequence(Sifthenelse g _ _) _=>g|_=>Eval Vundef tint end.
Definition ori_return := match fn_body S.f_orientationGetEulers_i with Ssequence _(Sreturn(Some a))=>a|_=>Eval Vundef tint end.

Lemma deref_value ge ty ch m b ofs v :
 type_is_volatile ty=false -> access_mode ty=By_value ch ->
 Ptrofs.unsigned ofs+size_chunk ch<=Ptrofs.modulus ->
 Mem.load ch m b(Ptrofs.unsigned ofs)=Some v ->
 Cexec.do_deref_loc ge PureEval.quiet_world ty m b ofs Full=Some(PureEval.quiet_world,E0,v).
Proof.
 intros VOL MODE B LOAD;cbn [Cexec.do_deref_loc];rewrite VOL,MODE.
 unfold Mem.loadv;rewrite zle_true by exact B;rewrite LOAD;reflexivity.
Qed.

Definition read_ori := Evalof(Evar S._orientation(tptr ori_type))(tptr ori_type).
Lemma ori_param_value ge m local ptr :
 Mem.load Mint64 m local 0=Some ptr ->
 PureEval.pure_rval ge(ori_env local)m read_ori=Some ptr.
Proof.
 intro LOAD;cbn[PureEval.pure_rval PureEval.pure_lval read_ori].
 rewrite dec_eq_true. unfold ori_env;rewrite PTree.gss,dec_eq_true.
 cbn [Cexec.do_deref_loc tptr type_is_volatile noattr access_mode Mem.loadv size_chunk].
 rewrite Ptrofs.unsigned_zero,zle_true;[|change(8<=18446744073709551616);lia].
 cbv [attr_of_type attr_volatile tptr noattr Mptr Archi.ptr64].
 rewrite LOAD;reflexivity.
Qed.




















(* Original orientation-cache field observations. *)
Definition ori_struct:=Evalof(Ederef read_ori ori_type)ori_type.
Definition ori_status:=Evalof(Efield ori_struct S._status tuchar)tuchar.
Definition ori_guard_expr:=Eunop Onotbool(Ebinop Oand(Ebinop Oshr ori_status(Eval(Vint(Int.repr 1))tint)tint)(Eval(Vint(Int.repr 1))tint)tint)tint.
Lemma ori_guard_shape:ori_guard=ori_guard_expr.
Proof. reflexivity. Qed.

Lemma getter_prog_types:prog_types S.prog=S.composites.
Proof.
 unfold S.prog,Csyntaxdefs.mkprogram.
 destruct(Csyntaxdefs.build_composite_env' S.composites Logic.I);reflexivity.
Qed.
Lemma getter_prog_defs:AST.prog_defs S.prog=S.global_definitions.
Proof.
 unfold S.prog,Csyntaxdefs.mkprogram.
 destruct(Csyntaxdefs.build_composite_env' S.composites Logic.I);reflexivity.
Qed.
Lemma getter_build_env:build_composite_env S.composites=OK(genv_cenv E.ge).
Proof.
 pose proof(prog_comp_env_eq S.prog)as BUILD;rewrite getter_prog_types in BUILD.
 exact BUILD.
Qed.
Local Opaque E.ge S.prog.
Definition orientation_members:members:=[Member_plain S._status tuchar;
 Member_plain S._quat_i(Tstruct S._Int32Quat noattr);
 Member_plain S._eulers_i euler_type;
 Member_plain S._rmat_i(Tstruct S._Int32RMat noattr);
 Member_plain S._quat_f(Tstruct S._FloatQuat noattr);
 Member_plain S._eulers_f(Tstruct S._FloatEulers noattr);
 Member_plain S._eulers_zxy_f(Tstruct S._FloatEulers noattr);
 Member_plain S._rmat_f(Tstruct S._FloatRMat noattr)].
Definition quat_members:members:=[Member_plain S._qi tint;Member_plain S._qx tint;Member_plain S._qy tint;Member_plain S._qz tint].
Definition euler_members:members:=[Member_plain S._phi tint;Member_plain S._theta tint;Member_plain S._psi tint].

Lemma orientation_composite_fields:
 exists co,PTree.get S._OrientationReps(genv_cenv E.ge)=Some co /\
 field_offset E.ge S._status(co_members co)=OK(0,Full) /\
 field_offset E.ge S._eulers_i(co_members co)=OK(20,Full).
Proof.
 assert(OI:In(Composite S._OrientationReps Struct orientation_members noattr)S.composites).
 { unfold S.composites,orientation_members,euler_type;repeat(first[left;reflexivity|right]). }
 assert(QI:In(Composite S._Int32Quat Struct quat_members noattr)S.composites).
 { unfold S.composites,quat_members;repeat(first[left;reflexivity|right]). }
 assert(EI:In(Composite S._Int32Eulers Struct euler_members noattr)S.composites).
 { unfold S.composites,euler_members;repeat(first[left;reflexivity|right]). }
 destruct(build_composite_env_charact _ _ _ _ _ _ getter_build_env OI)as(co&CO&OM&OA&OS).
 destruct(build_composite_env_charact _ _ _ _ _ _ getter_build_env QI)as(qco&QC&QM&QA&QS).
 destruct(build_composite_env_charact _ _ _ _ _ _ getter_build_env EI)as(eco&EC&EM&EA&ES).
 pose proof(build_composite_env_consistent _ _ getter_build_env S._Int32Quat qco QC)as QCONS.
 pose proof(build_composite_env_consistent _ _ getter_build_env S._Int32Eulers eco EC)as ECONS.
 pose proof(co_consistent_alignof _ _ QCONS)as QALIGN;rewrite QM,QA in QALIGN.
 change(co_alignof qco=4)in QALIGN.
 pose proof(co_consistent_sizeof _ _ QCONS)as QSIZE;rewrite QM,QS,QALIGN in QSIZE.
 change(co_sizeof qco=16)in QSIZE.
 pose proof(co_consistent_alignof _ _ ECONS)as EALIGN;rewrite EM,EA in EALIGN.
 change(co_alignof eco=4)in EALIGN.
 exists co;split;[exact CO|];rewrite OM;split.
 - reflexivity.
 - unfold orientation_members,euler_type,field_offset.
   cbn[field_offset_rec name_member next_field layout_field bitalignof bitsizeof alignof sizeof].
   rewrite dec_eq_false by(vm_compute;discriminate).
   rewrite dec_eq_false by(vm_compute;discriminate).
   rewrite dec_eq_true.
   unfold bitalignof,bitsizeof;cbn[alignof sizeof].
   rewrite QC,EC,QALIGN,QSIZE,EALIGN;reflexivity.
Qed.

Lemma ori_struct_value m local sb:
 Mem.load Mint64 m local 0=Some(Vptr sb(Ptrofs.repr 436)) ->
 PureEval.pure_rval E.ge(ori_env local)m ori_struct=Some(Vptr sb(Ptrofs.repr 436)).
Proof.
 intro LOAD.
 change((if type_eq ori_type ori_type then
 match(match PureEval.pure_rval E.ge(ori_env local)m read_ori with
 |Some(Vptr b ofs)=>Some(b,ofs,Full)|_=>None end)with
 |Some(b,ofs,bf)=>match Cexec.do_deref_loc E.ge PureEval.quiet_world ori_type m b ofs bf with
 |Some(_,_,v)=>Some v|None=>None end|None=>None end else None)=Some(Vptr sb(Ptrofs.repr 436))).
 rewrite dec_eq_true,(ori_param_value E.ge m local _ LOAD);reflexivity.
Qed.

Lemma ori_field_lvalue m local sb field ty co delta:
 Mem.load Mint64 m local 0=Some(Vptr sb(Ptrofs.repr 436)) ->
 PTree.get S._OrientationReps(genv_cenv E.ge)=Some co ->
 field_offset E.ge field(co_members co)=OK(delta,Full) ->
 PureEval.pure_lval E.ge(ori_env local)m(Efield ori_struct field ty)=
 Some(sb,Ptrofs.add(Ptrofs.repr 436)(Ptrofs.repr delta),Full).
Proof.
 intros LOAD CO OFF.
 change(match PureEval.pure_rval E.ge(ori_env local)m ori_struct with
 |Some(Vptr b ofs)=>match PTree.get S._OrientationReps(genv_cenv E.ge)with
 |Some c=>match field_offset E.ge field(co_members c)with
 |OK(d,bf)=>Some(b,Ptrofs.add ofs(Ptrofs.repr d),bf)|_=>None end|_=>None end|_=>None end=
 Some(sb,Ptrofs.add(Ptrofs.repr 436)(Ptrofs.repr delta),Full)).
 rewrite(ori_struct_value _ _ _ LOAD).
 rewrite CO,OFF;reflexivity.
Qed.

Lemma ori_status_value m local sb:
 Mem.load Mint64 m local 0=Some(Vptr sb(Ptrofs.repr 436)) ->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 PureEval.pure_rval E.ge(ori_env local)m ori_status=Some(Vint(Int.repr 2)).
Proof.
 intros LOAD STATUS;destruct orientation_composite_fields as(co&CO&OFF&EOFF).
 change((if type_eq tuchar tuchar then
 match PureEval.pure_lval E.ge(ori_env local)m(Efield ori_struct S._status tuchar)with
 |Some(b,ofs,bf)=>match Cexec.do_deref_loc E.ge PureEval.quiet_world tuchar m b ofs bf with
 |Some(_,_,v)=>Some v|None=>None end|None=>None end else None)=Some(Vint(Int.repr 2))).
 rewrite dec_eq_true,(ori_field_lvalue _ _ _ _ _ _ _ LOAD CO OFF).
 change(match Cexec.do_deref_loc E.ge PureEval.quiet_world tuchar m sb(Ptrofs.repr 436)Full with
 |Some(_,_,v)=>Some v|None=>None end=Some(Vint(Int.repr 2))).
 rewrite(deref_value E.ge tuchar Mint8unsigned m sb(Ptrofs.repr 436)(Vint(Int.repr 2))
 eq_refl eq_refl ltac:(change(436+1<=18446744073709551616);lia)STATUS);reflexivity.
Qed.

Lemma ori_guard_warm m local sb:
 Mem.load Mint64 m local 0=Some(Vptr sb(Ptrofs.repr 436)) ->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 PureEval.pure_rval E.ge(ori_env local)m ori_guard=Some(Vint Int.zero).
Proof.
 intros LOAD STATUS;rewrite ori_guard_shape.
 change(match(match(match PureEval.pure_rval E.ge(ori_env local)m ori_status with
 |Some v=>sem_binary_operation E.ge Oshr v tuchar(Vint(Int.repr 1))tint m|_=>None end)with
 |Some v=>sem_binary_operation E.ge Oand v tint(Vint(Int.repr 1))tint m|_=>None end)with
 |Some v=>sem_unary_operation Onotbool v tint m|_=>None end=Some(Vint Int.zero)).
 rewrite(ori_status_value _ _ _ LOAD STATUS);reflexivity.
Qed.

Lemma ori_return_value m local sb:
 Mem.load Mint64 m local 0=Some(Vptr sb(Ptrofs.repr 436)) ->
 PureEval.pure_rval E.ge(ori_env local)m ori_return=Some(Vptr sb(Ptrofs.repr 456)).
Proof.
 intro LOAD;destruct orientation_composite_fields as(co&CO&OFF&EOFF).
 change(match PureEval.pure_lval E.ge(ori_env local)m(Efield ori_struct S._eulers_i euler_type)with
 |Some(b,ofs,Full)=>Some(Vptr b ofs)|_=>None end=Some(Vptr sb(Ptrofs.repr 456))).
 rewrite(ori_field_lvalue _ _ _ _ _ _ _ LOAD CO EOFF);reflexivity.
Qed.


Definition ori_cold_stmt:=match fn_body S.f_orientationGetEulers_i with
 Ssequence(Sifthenelse _ c _) _=>c|_=>Sskip end.
Lemma orientation_body_shape:fn_body S.f_orientationGetEulers_i=
 Ssequence(Sifthenelse ori_guard ori_cold_stmt Sskip)(Sreturn(Some ori_return)).
Proof. reflexivity. Qed.
Definition getter_old_blocks(m:mem)(b:block)(_ofs:Z):Prop:=Mem.valid_block m b.

Theorem orientation_getter_warm:forall m sb,
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 exists mf,Cstrategy.eval_funcall E.ge m(Internal S.f_orientationGetEulers_i)
 [Vptr sb(Ptrofs.repr 436)]E0 mf(Vptr sb(Ptrofs.repr 456)) /\
 Mem.unchanged_on(getter_old_blocks m)m mf.
Proof.
 intros m sb STATUS.
 assert(SVALID:Mem.valid_block m sb)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact STATUS|constructor]).
 destruct(Mem.alloc m 0 8)as[m1 local]eqn:ALLOC.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;exact ALLOC).
 assert(NE:sb<>local)by(congruence).
 assert(VAF:Mem.valid_access m1 Mint64 local 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn;lia|exists 0;reflexivity]. }
 assert(VAW:Mem.valid_access m1 Mint64 local 0 Writable)by(eapply Mem.valid_access_freeable_any;exact VAF).
 destruct(Mem.valid_access_store _ _ _ _(Vptr sb(Ptrofs.repr 436))VAW)as[m2 STORE].
 assert(LOAD:Mem.load Mint64 m2 local 0=Some(Vptr sb(Ptrofs.repr 436)))by exact(Mem.load_store_same _ _ _ _ _ _ STORE).
 assert(STATUS2:Mem.load Mint8unsigned m2 sb 436=Some(Vint(Int.repr 2))).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint8unsigned sb 436)by auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint8unsigned sb 436)by exact SVALID;exact STATUS. }
 assert(PERM:Mem.range_perm m2 local 0 8 Cur Freeable).
 { intros ofs RANGE;eapply Mem.perm_store_1;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. }
 destruct(Mem.range_perm_free _ _ _ _ PERM)as[mf FREE].
 exists mf;split.
 - eapply Cstrategy.eval_funcall_internal with(e:=ori_env local)(m1:=m1)(m2:=m2)(m3:=m2)
    (out:=Out_return(Some(Vptr sb(Ptrofs.repr 456),tptr euler_type))).
   + cbn[fn_params fn_vars var_names];repeat constructor;cbn;auto.
   + change(Csem.alloc_variables E.ge empty_env m[(S._orientation,tptr ori_type)](ori_env local)m1).
     eapply alloc_variables_cons;[exact ALLOC|constructor].
   + eapply bind_parameters_cons with(v1':=Vptr sb(Ptrofs.repr 436))(b:=local)(m1:=m2).
     * unfold ori_env;apply PTree.gss.
     * apply assign_scalar with(chunk:=Mint64);try reflexivity;exact STORE.
     * constructor.
   + rewrite orientation_body_shape;apply sequence_normal with(ma:=m2).
     * replace E0 with(E0**E0)by reflexivity.
       eapply Cstrategy.exec_Sifthenelse with(v1:=Vint Int.zero)(b:=false).
       -- apply simple_expression;[|reflexivity].
          apply(proj1(pure_eval_big ori_guard E.ge(ori_env local)m2 ltac:(reflexivity))).
          exact(ori_guard_warm _ _ _ LOAD STATUS2).
       -- reflexivity.
       -- constructor.
     * apply Cstrategy.exec_Sreturn_some.
       apply simple_expression;[|reflexivity].
       apply(proj1(pure_eval_big ori_return E.ge(ori_env local)m2 ltac:(reflexivity))).
       exact(ori_return_value _ _ _ LOAD).
   + split;[discriminate|reflexivity].
   + change(Mem.free_list m2[(local,0,8)]=Some mf);cbn[Mem.free_list];rewrite FREE;reflexivity.
 - eapply Mem.unchanged_on_trans with(m2:=m1);[eapply Mem.alloc_unchanged_on;exact ALLOC|].
   eapply Mem.unchanged_on_trans with(m2:=m2).
   + eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
   + eapply Mem.free_unchanged_on;[exact FREE|intros;exact FRESH].
Qed.
Print Assumptions orientation_getter_warm.

Local Transparent E.ge S.prog.
Lemma state_orientation_layout:
 (match PTree.get S._State(genv_cenv E.ge)with
 |Some co=>field_offset E.ge S._ned_to_body_orientation(co_members co)
 |None=>Error nil end)=OK(436,Full).
Proof.
 unfold E.ge,Csem.globalenv;cbv beta iota zeta delta[genv_cenv];reflexivity.
Qed.
Local Opaque E.ge S.prog.


Definition state_base:=Evalof(Evar S._state(Tstruct S._State noattr))(Tstruct S._State noattr).
Definition state_arg:=Eaddrof(Efield state_base S._ned_to_body_orientation ori_type)(tptr ori_type).
Definition state_rf:=Evalof(Evar S._orientationGetEulers_i(Tfunction[tptr ori_type](tptr euler_type)cc_default))
 (Tfunction[tptr ori_type](tptr euler_type)cc_default).
Lemma state_getter_shape:fn_body S.f_stateGetNedToBodyEulers_i=
 Sreturn(Some(Ecall state_rf(Econs state_arg Enil)(tptr euler_type))).
Proof. reflexivity. Qed.
Lemma state_base_value m sb:
 Genv.find_symbol E.ge S._state=Some sb ->
 PureEval.pure_rval E.ge empty_env m state_base=Some(Vptr sb Ptrofs.zero).
Proof.
 intro SYMBOL;cbn[PureEval.pure_rval PureEval.pure_lval state_base].
 rewrite dec_eq_true,PTree.gempty,SYMBOL;reflexivity.
Qed.
Lemma state_arg_value m sb:
 Genv.find_symbol E.ge S._state=Some sb ->
 PureEval.pure_rval E.ge empty_env m state_arg=Some(Vptr sb(Ptrofs.repr 436)).
Proof.
 intro SYMBOL.
 change(match(match PureEval.pure_rval E.ge empty_env m state_base with
 |Some(Vptr b ofs)=>match PTree.get S._State(genv_cenv E.ge)with
 |Some co=>match field_offset E.ge S._ned_to_body_orientation(co_members co)with
 |OK(d,bf)=>Some(b,Ptrofs.add ofs(Ptrofs.repr d),bf)|_=>None end|_=>None end|_=>None end)with
 |Some(b,ofs,Full)=>Some(Vptr b ofs)|_=>None end=Some(Vptr sb(Ptrofs.repr 436))).
 rewrite(state_base_value _ _ SYMBOL).
 generalize state_orientation_layout.
 generalize(PTree.get S._State(genv_cenv E.ge)).
 intros opt LAYOUT;destruct opt as[co|].
 - rewrite LAYOUT;reflexivity.
 - discriminate LAYOUT.
Qed.
Lemma state_rf_value m bori:
 Genv.find_symbol E.ge S._orientationGetEulers_i=Some bori ->
 PureEval.pure_rval E.ge empty_env m state_rf=Some(Vptr bori Ptrofs.zero).
Proof.
 intro SYMBOL;cbn[PureEval.pure_rval PureEval.pure_lval state_rf].
 rewrite dec_eq_true,PTree.gempty,SYMBOL;reflexivity.
Qed.

Local Transparent E.ge S.prog.
Lemma getter_genv:genv_genv E.ge=Genv.globalenv S.prog.
Proof. reflexivity. Qed.
Local Opaque E.ge S.prog.
Lemma actual_orientation_target:
 exists b,Genv.find_symbol E.ge S._orientationGetEulers_i=Some b /\
 Genv.find_funct E.ge(Vptr b Ptrofs.zero)=Some(Internal S.f_orientationGetEulers_i).
Proof.
 rewrite getter_genv.
 assert(D:(AST.prog_defmap S.prog)!S._orientationGetEulers_i=Some(Gfun(Internal S.f_orientationGetEulers_i))).
 { unfold AST.prog_defmap;rewrite getter_prog_defs;vm_compute;reflexivity. }
 apply Genv.find_def_symbol in D;destruct D as[b[SYMBOL DEF]].
 exists b;split;[exact SYMBOL|].
 unfold Genv.find_funct.
 apply Genv.find_funct_ptr_iff;exact DEF.
Qed.
Local Opaque E.ge S.prog.

Theorem state_getter_warm:forall m sb,
 Genv.find_symbol E.ge S._state=Some sb ->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 exists mf,Cstrategy.eval_funcall E.ge m(Internal S.f_stateGetNedToBodyEulers_i)[]E0 mf(Vptr sb(Ptrofs.repr 456)) /\
 Mem.unchanged_on(getter_old_blocks m)m mf.
Proof.
 intros m sb SYMBOL STATUS.
 destruct actual_orientation_target as(bori&ORISYM&ORIDEF).
 destruct(orientation_getter_warm m sb STATUS)as(mf&CALL&FRAME).
 exists mf;split;[|exact FRAME].
 eapply Cstrategy.eval_funcall_internal with(e:=empty_env)(m1:=m)(m2:=m)(m3:=mf)
 (out:=Out_return(Some(Vptr sb(Ptrofs.repr 456),tptr euler_type))).
 - constructor.
 - constructor.
 - constructor.
 - rewrite state_getter_shape;apply Cstrategy.exec_Sreturn_some.
   eapply Cstrategy.eval_expression_intro with(a':=Eval(Vptr sb(Ptrofs.repr 456))(tptr euler_type));[|constructor].
   eapply simple_call_expr with(vf:=Vptr bori Ptrofs.zero)(vargs:=[Vptr sb(Ptrofs.repr 436)])
    (targs:=[tptr ori_type])(tres:=tptr euler_type)(cc:=cc_default)(fd:=Internal S.f_orientationGetEulers_i).
   + apply(proj1(pure_eval_big state_rf E.ge empty_env m ltac:(reflexivity)));apply state_rf_value;exact ORISYM.
   + reflexivity.
   + eapply Cstrategy.esrl_cons with(v':=Vptr sb(Ptrofs.repr 436));[|reflexivity|constructor].
     apply(proj1(pure_eval_big state_arg E.ge empty_env m ltac:(reflexivity)));apply state_arg_value;exact SYMBOL.
   + reflexivity.
   + reflexivity.
   + exact ORIDEF.
   + reflexivity.
   + exact CALL.
 - split;[discriminate|reflexivity].
 - reflexivity.
Qed.
Print Assumptions state_getter_warm.
