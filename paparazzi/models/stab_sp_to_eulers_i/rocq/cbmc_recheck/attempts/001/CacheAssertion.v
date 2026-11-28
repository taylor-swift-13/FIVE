From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PidTotalTiltSupport Require Import AttitudeEntry AttitudeGetter AttitudeRotate.
From StabCbmcAttempt001 Require Import ObserverExpressions AssertionTrees BoolTree.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.
Definition cache_state:=Evalof(Evar H._state(Tstruct H._State noattr))(Tstruct H._State noattr).
Definition cache_orientation:=Evalof(Efield cache_state H._ned_to_body_orientation ori_type)ori_type.
Definition cache_eulers:=Evalof(Efield cache_orientation H._eulers_i eu_ty)eu_ty.
Definition cache_status:=Evalof(Efield cache_orientation H._status tuchar)tuchar.
Definition cache_yaw:=Evalof(Efield cache_eulers H._psi tint)tint.
Definition cache_status_test:=Ebinop Oeq cache_status(Ebinop Oshl(Eval(Vint(Int.repr 1))tuint)(Eval(Vint(Int.repr 1))tint)tuint)tint.
Definition cache_yaw_test:=Ebinop Oeq cache_yaw(Eval(Vint Int.zero)tint)tint.
Lemma original_assertion_6_shape:original_assertion_expr 6=Eseqand cache_status_test cache_yaw_test tint.
Proof. reflexivity. Qed.
Lemma cache_state_value e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->pure_rval X.ge e m cache_state=Some(Vptr sb Ptrofs.zero).
Proof.
 intros ENV SYM;cbn[pure_rval pure_lval cache_state];rewrite dec_eq_true,ENV,SYM;reflexivity.
Qed.
Lemma field_lvalue ge e m base sid fld fieldty b ofs delta :
 typeof base=Tstruct sid noattr->pure_rval ge e m base=Some(Vptr b ofs)->
 (match(genv_cenv ge)!sid with Some co=>field_offset ge fld(co_members co)|None=>Error nil end)=OK(delta,Full)->
 pure_lval ge e m(Efield base fld fieldty)=Some(b,Ptrofs.add ofs(Ptrofs.repr delta),Full).
Proof.
 intros TY BASE LAYOUT;cbn[pure_lval];fold(pure_rval ge e m);rewrite BASE,TY.
 generalize LAYOUT;generalize((genv_cenv ge)!sid);intros opt L;destruct opt as[co|];[rewrite L;reflexivity|discriminate].
Qed.
Lemma copy_value ge e m l ty b ofs :typeof l=ty->access_mode ty=By_copy->pure_lval ge e m l=Some(b,ofs,Full)->
 pure_rval ge e m(Evalof l ty)=Some(Vptr b ofs).
Proof.
 intros TY MODE LOC;cbn[pure_rval];fold(pure_lval ge e m);rewrite TY,dec_eq_true,LOC.
 unfold Cexec.do_deref_loc;rewrite MODE;reflexivity.
Qed.
Lemma cache_orientation_value e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->
 pure_rval X.ge e m cache_orientation=Some(Vptr sb(Ptrofs.repr 436)).
Proof.
 intros ENV SYM;unfold cache_orientation.
 replace(Ptrofs.repr 436)with(Ptrofs.add Ptrofs.zero(Ptrofs.repr 436))by(apply Ptrofs.add_zero_l).
 eapply copy_value;try reflexivity.
 apply field_lvalue with(sid:=H._State);[reflexivity|apply cache_state_value;assumption|].
 exact state_orientation_layout.
Qed.
Lemma cache_eulers_value e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->
 pure_rval X.ge e m cache_eulers=Some(Vptr sb(Ptrofs.repr 456)).
Proof.
 intros ENV SYM;unfold cache_eulers.
 replace(Ptrofs.repr 456)with(Ptrofs.add(Ptrofs.repr 436)(Ptrofs.repr 20))by reflexivity.
 eapply copy_value;try reflexivity.
 apply field_lvalue with(sid:=H._OrientationReps);[reflexivity|apply cache_orientation_value;assumption|].
 destruct orientation_composite_fields as[co[CO[ST EU]]];change((genv_cenv X.ge)!H._OrientationReps=Some co)in CO;rewrite CO;exact EU.
Qed.
Lemma read_field_value ge e m base sid fld ty ch b ofs delta v :
 typeof base=Tstruct sid noattr->pure_rval ge e m base=Some(Vptr b ofs)->
 (match(genv_cenv ge)!sid with Some co=>field_offset ge fld(co_members co)|None=>Error nil end)=OK(delta,Full)->
 type_is_volatile ty=false->access_mode ty=By_value ch->
 Ptrofs.unsigned(Ptrofs.add ofs(Ptrofs.repr delta))+size_chunk ch<=Ptrofs.modulus->
 Mem.load ch m b(Ptrofs.unsigned(Ptrofs.add ofs(Ptrofs.repr delta)))=Some v->
 pure_rval ge e m(Evalof(Efield base fld ty)ty)=Some v.
Proof.
 intros TY BASE LAYOUT VOL MODE RANGE LOAD.
 change((if type_eq ty ty then match pure_lval ge e m(Efield base fld ty)with
 |Some(bb,oo,bf)=>match Cexec.do_deref_loc ge PureEval.quiet_world ty m bb oo bf with Some(_,_,v)=>Some v|None=>None end|None=>None end else None)=Some v).
 rewrite dec_eq_true.
 rewrite(field_lvalue ge e m base sid fld ty b ofs delta TY BASE LAYOUT).
 unfold Cexec.do_deref_loc;rewrite MODE,VOL;unfold Mem.loadv;rewrite zle_true by exact RANGE;rewrite LOAD;reflexivity.
Qed.
Lemma cache_status_value e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2))->
 pure_rval X.ge e m cache_status=Some(Vint(Int.repr 2)).
Proof.
 intros ENV SYM LOAD;unfold cache_status.
 eapply read_field_value with(sid:=H._OrientationReps)(b:=sb)(ofs:=Ptrofs.repr 436)(delta:=0)(ch:=Mint8unsigned);try reflexivity.
 - apply cache_orientation_value;assumption.
 - change(437<=18446744073709551616);lia.
 - exact LOAD.
Qed.
Lemma cache_yaw_value e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->Mem.load Mint32 m sb 464=Some(Vint Int.zero)->
 pure_rval X.ge e m cache_yaw=Some(Vint Int.zero).
Proof.
 intros ENV SYM LOAD;unfold cache_yaw.
 eapply read_field_value with(sid:=H._Int32Eulers)(b:=sb)(ofs:=Ptrofs.repr 456)(delta:=8)(ch:=Mint32);try reflexivity.
 - apply cache_eulers_value;assumption.
 - change(468<=18446744073709551616);lia.
 - exact LOAD.
Qed.
Theorem assertion_6_tree e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2))->Mem.load Mint32 m sb 464=Some(Vint Int.zero)->
 TrueTree X.ge e m(original_assertion_expr 6).
Proof.
 intros ENV SYM STATUS YAW;rewrite original_assertion_6_shape;apply tree_and;apply tree_pure;try reflexivity.
 - unfold cache_status_test;eapply pure_binary_value with(va:=Vint(Int.repr 2))(vb:=Vint(Int.repr 2));[exact(cache_status_value e m sb ENV SYM STATUS)|reflexivity|reflexivity].
 - unfold cache_yaw_test;eapply pure_binary_value with(va:=Vint Int.zero)(vb:=Vint Int.zero);[exact(cache_yaw_value e m sb ENV SYM YAW)|reflexivity|reflexivity].
Qed.
Print Assumptions assertion_6_tree.
