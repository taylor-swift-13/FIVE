From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps AST Integers Floats Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeEntry.
Require StabHarness.Source.
From StabCbmcAttempt001 Require Import RecheckArithmetic ByteCopy.
Import ListNotations.
Open Scope Z_scope.
Module H:=StabHarness.Source.
Module P:=PidTiltAttitude.Source.
Module X:=PidTiltAttitude.Execution.
Lemma observer_ge_ce:genv_cenv X.ge=AttitudeRotate.ce.
Proof. unfold X.ge,Csem.globalenv,AttitudeRotate.ce. cbv beta iota zeta delta[genv_cenv]. reflexivity. Qed.
Local Opaque X.ge P.prog.

Fixpoint original_assertions(s:statement):list expr:=
 match s with
 |Ssequence a b=>original_assertions a++original_assertions b
 |Sdo(Ecall(Evalof(Evar id _)_) (Econs a _)_)=>if Pos.eqb id H.___CPROVER_assert then[a]else[]
 |_=>[]end.
Definition original_assertion_expr(n:nat):expr:=nth(Nat.pred n)(original_assertions(fn_body H.f_main))(Eval Vundef tint).
Lemma original_assertion_count:length(original_assertions(fn_body H.f_main))=9%nat.
Proof. reflexivity. Qed.
Definition euler_read(id field:ident):expr:=
 Evalof(Efield(Evalof(Evar id eu_ty)eu_ty)field tint)tint.
Definition int_read(id:ident):expr:=Evalof(Evar id tint)tint.
Definition formula_roll:expr:=Ebinop Oshr(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read H._y)tint)(Eval(Vint(Int.repr 14))tint)tint.
Definition formula_pitch:expr:=Ebinop Oshr(Eunop Oneg(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read H._x)tint)tint)(Eval(Vint(Int.repr 14))tint)tint.
Lemma original_assertion_1_shape:original_assertion_expr 1=Ebinop Oeq(euler_read H._output H._phi)formula_roll tint.
Proof. reflexivity. Qed.
Lemma original_assertion_2_shape:original_assertion_expr 2=Ebinop Oeq(euler_read H._output H._theta)formula_pitch tint.
Proof. reflexivity. Qed.
Lemma original_assertion_3_shape:original_assertion_expr 3=Ebinop Oeq(euler_read H._output H._psi)(Eval(Vint Int.zero)tint)tint.
Proof. reflexivity. Qed.

Lemma scalar_deref ge m b o v :
 Ptrofs.unsigned o+4<=Ptrofs.modulus ->Mem.load Mint32 m b(Ptrofs.unsigned o)=Some v ->
 Cexec.do_deref_loc ge PureEval.quiet_world tint m b o Full=Some(PureEval.quiet_world,E0,v).
Proof.
 intros B L;cbv beta iota zeta delta[Cexec.do_deref_loc access_mode tint type_is_volatile attr_of_type attr_volatile noattr].
 unfold Mem.loadv;rewrite zle_true by exact B;rewrite L;reflexivity.
Qed.
Lemma euler_read_value e m id b field ofs v :
 e!id=Some(b,eu_ty) ->
 field_offset X.ge field(co_members(AttitudeRotate.co_for P._Int32Eulers))=OK(ofs,Full) ->
 Ptrofs.unsigned(Ptrofs.repr ofs)+4<=Ptrofs.modulus ->
 Mem.load Mint32 m b(Ptrofs.unsigned(Ptrofs.repr ofs))=Some v ->
 pure_rval X.ge e m(euler_read id field)=Some v.
Proof.
 intros LOOK OFF B LOAD;cbn[pure_rval pure_lval euler_read].
 rewrite dec_eq_true,LOOK,dec_eq_true.
 change(match match (genv_cenv X.ge)!P._Int32Eulers with
 |Some co=>match field_offset X.ge field(co_members co)with OK(delta,bf)=>Some(b,Ptrofs.add Ptrofs.zero(Ptrofs.repr delta),bf)|_=>None end
 |None=>None end with
 |Some(bb,oo,bf)=>match Cexec.do_deref_loc X.ge PureEval.quiet_world tint m bb oo bf with Some(_,_,v)=>Some v|None=>None end|None=>None end=Some v).
 rewrite observer_ge_ce in OFF|-*.
 rewrite(AttitudeRotate.co_for_lookup P._Int32Eulers ltac:(vm_compute;reflexivity)).
 cbv beta iota zeta.
 rewrite OFF,Ptrofs.add_zero_l.
 rewrite(scalar_deref X.ge m b(Ptrofs.repr ofs)v B LOAD);reflexivity.
Qed.
Lemma euler_phi_value e m id b v :e!id=Some(b,eu_ty) ->Mem.load Mint32 m b 0=Some v ->pure_rval X.ge e m(euler_read id H._phi)=Some v.
Proof.
 intros LOOK LOAD;eapply euler_read_value with(ofs:=0);try exact LOOK;try exact LOAD;try reflexivity.
 change(4<=18446744073709551616);lia.
Qed.
Lemma euler_theta_value e m id b v :e!id=Some(b,eu_ty) ->Mem.load Mint32 m b 4=Some v ->pure_rval X.ge e m(euler_read id H._theta)=Some v.
Proof.
 intros LOOK LOAD;eapply euler_read_value with(ofs:=4);try exact LOOK;try exact LOAD;try reflexivity.
 change(8<=18446744073709551616);lia.
Qed.
Lemma euler_psi_value e m id b v :e!id=Some(b,eu_ty) ->Mem.load Mint32 m b 8=Some v ->pure_rval X.ge e m(euler_read id H._psi)=Some v.
Proof.
 intros LOOK LOAD;eapply euler_read_value with(ofs:=8);try exact LOOK;try exact LOAD;try reflexivity.
 change(12<=18446744073709551616);lia.
Qed.
Lemma int_read_value e m id b v :e!id=Some(b,tint)->Mem.load Mint32 m b 0=Some v->pure_rval X.ge e m(int_read id)=Some v.
Proof.
 intros LOOK LOAD;cbn[pure_rval pure_lval int_read];rewrite dec_eq_true,LOOK,dec_eq_true.
 rewrite(scalar_deref X.ge m b Ptrofs.zero v ltac:(change(4<=18446744073709551616);lia)LOAD);reflexivity.
Qed.
Lemma pure_binary_value ge e m op a b ty va vb v :
 pure_rval ge e m a=Some va->pure_rval ge e m b=Some vb->
 sem_binary_operation ge op va(typeof a)vb(typeof b)m=Some v->
 pure_rval ge e m(Ebinop op a b ty)=Some v.
Proof. intros A B OP;cbn[pure_rval];rewrite A,B;exact OP. Qed.
Lemma pure_unary_value ge e m op a ty va v :
 pure_rval ge e m a=Some va->sem_unary_operation op va(typeof a)m=Some v->
 pure_rval ge e m(Eunop op a ty)=Some v.
Proof. intros A OP;cbn[pure_rval];rewrite A;exact OP. Qed.
Lemma formula_roll_value e m b_y y :e!H._y=Some(b_y,tint)->Mem.load Mint32 m b_y 0=Some(Vint(Int.repr y))->
 pure_rval X.ge e m formula_roll=Some(Vint(roll_bits y)).
Proof.
 intros LOOK LOAD;unfold formula_roll.
 eapply pure_binary_value with(va:=Vint(Int.mul(Int.repr 16383)(Int.repr y)))(vb:=Vint(Int.repr 14)).
 - eapply pure_binary_value with(va:=Vint(Int.repr 16383))(vb:=Vint(Int.repr y));[reflexivity|eapply int_read_value;eauto|reflexivity].
 - reflexivity.
 - reflexivity.
Qed.
Lemma formula_pitch_value e m bx x :e!H._x=Some(bx,tint)->Mem.load Mint32 m bx 0=Some(Vint(Int.repr x))->
 pure_rval X.ge e m formula_pitch=Some(Vint(pitch_bits x)).
Proof.
 intros LOOK LOAD;unfold formula_pitch.
 eapply pure_binary_value with(va:=Vint(Int.neg(Int.mul(Int.repr 16383)(Int.repr x))))(vb:=Vint(Int.repr 14)).
 - eapply pure_unary_value with(va:=Vint(Int.mul(Int.repr 16383)(Int.repr x))).
   + eapply pure_binary_value with(va:=Vint(Int.repr 16383))(vb:=Vint(Int.repr x));[reflexivity|eapply int_read_value;eauto|reflexivity].
   + reflexivity.
 - reflexivity.
 - reflexivity.
Qed.
Theorem assertion_1_value e m bo b_y y :
 e!H._output=Some(bo,eu_ty)->e!H._y=Some(b_y,tint)->
 Mem.load Mint32 m bo 0=Some(Vint(roll_bits y))->Mem.load Mint32 m b_y 0=Some(Vint(Int.repr y))->
 pure_rval X.ge e m(original_assertion_expr 1)=Some(Vint Int.one).
Proof.
 intros EO EY O Y;rewrite original_assertion_1_shape.
 change(match pure_rval X.ge e m(euler_read H._output H._phi),pure_rval X.ge e m formula_roll with Some v,Some w=>sem_binary_operation X.ge Oeq v tint w tint m|_,_=>None end=Some(Vint Int.one)).
 rewrite(euler_phi_value e m H._output bo _ EO O),(formula_roll_value e m b_y y EY Y).
 change(Some(Val.of_bool(Int.eq(roll_bits y)(roll_bits y)))=Some(Vint Int.one));rewrite Int.eq_true;reflexivity.
Qed.
Theorem assertion_2_value e m bo bx x :
 e!H._output=Some(bo,eu_ty)->e!H._x=Some(bx,tint)->
 Mem.load Mint32 m bo 4=Some(Vint(pitch_bits x))->Mem.load Mint32 m bx 0=Some(Vint(Int.repr x))->
 pure_rval X.ge e m(original_assertion_expr 2)=Some(Vint Int.one).
Proof.
 intros EO EX O XX;rewrite original_assertion_2_shape.
 change(match pure_rval X.ge e m(euler_read H._output H._theta),pure_rval X.ge e m formula_pitch with Some v,Some w=>sem_binary_operation X.ge Oeq v tint w tint m|_,_=>None end=Some(Vint Int.one)).
 rewrite(euler_theta_value e m H._output bo _ EO O),(formula_pitch_value e m bx x EX XX).
 change(Some(Val.of_bool(Int.eq(pitch_bits x)(pitch_bits x)))=Some(Vint Int.one));rewrite Int.eq_true;reflexivity.
Qed.
Theorem assertion_3_value e m bo :e!H._output=Some(bo,eu_ty)->Mem.load Mint32 m bo 8=Some(Vint Int.zero)->
 pure_rval X.ge e m(original_assertion_expr 3)=Some(Vint Int.one).
Proof.
 intros EO O;rewrite original_assertion_3_shape.
 change(match pure_rval X.ge e m(euler_read H._output H._psi)with Some v=>sem_binary_operation X.ge Oeq v tint(Vint Int.zero)tint m|None=>None end=Some(Vint Int.one)).
 rewrite(euler_psi_value e m H._output bo _ EO O);reflexivity.
Qed.
Print Assumptions assertion_1_value.
Print Assumptions assertion_2_value.
Print Assumptions assertion_3_value.
