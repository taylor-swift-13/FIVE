From Stdlib Require Import List ZArith.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Smallstep.
From StabWarmSupport Require Import WarmMemory.
From StabCbmcAttempt001 Require Import ObserverExpressions AssertionTruth PacketAssertions ByteCopy OriginalSites ScalarGuardBindings AggregateGuardBindings FullMathGuards FullObservations SourceGuardCoverage RawHarnessPrefix.
Import ListNotations.
Open Scope Z_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

(** The original source-level component scope: allocated and initialized actual
    harness objects, arbitrary original-Csem call outcomes, actual hidden-result
    aggregate assignments, exact global-only lookup expression, two reset
    stores, and the actual 12-byte memcpy. No output postcondition is assumed. *)
Record OriginalScope:Type:={
 scope_e:env;
 scope_m0:mem;scope_m1:mem;scope_m7:mem;scope_mr:mem;scope_m2:mem;scope_mc:mem;
 scope_bo:block;scope_bs:block;scope_ba:block;scope_bw:block;
 scope_br:block;scope_br1:block;scope_bx:block;scope_by:block;scope_sb:block;scope_tb:block;
 scope_x:Z;scope_y:Z;
 scope_raw:RawHarnessPrefix scope_e scope_m0 scope_m1 scope_m7 scope_mr scope_m2 scope_mc
 scope_bo scope_bs scope_ba scope_bw scope_br scope_br1 scope_bx scope_by scope_sb scope_tb scope_x scope_y
}.
Inductive Origin:=FirstEntry|SecondEntry|LookupArgument.
Definition source_base(h:OriginalScope)(origin:Origin):mem:=match origin with FirstEntry=>scope_m0 h|SecondEntry=>scope_mr h|LookupArgument=>scope_m1 h end.
Definition source_initial(h:OriginalScope)(origin:Origin):Csem.state:=match origin with
 |FirstEntry=>E.entry[Vptr(scope_br h)Ptrofs.zero;Vptr(scope_bs h)Ptrofs.zero](scope_m0 h)
 |SecondEntry=>E.entry[Vptr(scope_br1 h)Ptrofs.zero;Vptr(scope_bs h)Ptrofs.zero](scope_mr h)
 |LookupArgument=>ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env(scope_m1 h)end.
Definition observation_memory(h:OriginalScope)(n:nat):mem:=assertion_memory n(scope_m1 h)(scope_m2 h)(scope_mc h).
Definition ObservedAssertion(h:OriginalScope)(n:nat):Prop:=
 (exists mf t,star Csem.step E.ge(AssertionObserver n(scope_e h)(observation_memory h n))t(Returnstate(Vint Int.one)Kstop mf))/\
 (forall t v mf,star Csem.step E.ge(AssertionObserver n(scope_e h)(observation_memory h n))t(Returnstate v Kstop mf)->v=Vint Int.one).
Definition AssertionGoal(n:nat):Prop:=forall h:OriginalScope,ObservedAssertion h n.
Definition MainOverflowGoal(assertion_number:nat)(unary:bool):Prop:=forall h:OriginalScope,
 forall k mf residual,expression_prefix E.ge H.f_main k(scope_e h)(scope_m1 h)(original_assertion_expr assertion_number)mf residual->
 if unary then forall v,full_UnaryOperationOccurrence residual Oneg v->full_unary_math_guard Oneg v
 else forall v w,full_BinaryOperationOccurrence residual Omul v w->full_binary_math_guard Omul v w.
Definition MemcpyComponent(slot:nat)(m:mem)(src dst:block):Prop:=match slot with
 |1%nat=>Mem.weak_valid_pointer m dst 12=true
 |2%nat=>src<>dst
 |3%nat=>Mem.valid_pointer m src 0=true
 |4%nat=>Mem.weak_valid_pointer m src 12=true
 |5%nat=>dst<>src
 |6%nat=>Mem.valid_pointer m dst 0=true
 |7%nat=>src<>dst\/0+12<=0\/0+12<=0
 |8%nat=>Mem.range_perm m src 0 12 Cur Readable
 |9%nat=>Mem.range_perm m dst 0 12 Cur Writable
 |_=>False end.
Definition MemcpyGoal(slot:nat):Prop:=forall h:OriginalScope,MemcpyComponent slot(scope_m2 h)(scope_ba h)(scope_bw h).
Definition ColdFunctionGoal(f:function):Prop:=forall args base,warm_precondition args base->forall prefix a k e m,
 star Csem.step E.ge(E.entry args base)prefix(ExprState f a k e m)->False.
Definition ColdBranchGoal(st:statement):Prop:=forall args base,warm_precondition args base->forall current,
 SourceStatementPC args base S.f_stab_sp_to_eulers_i st current->False.
Definition SourceBinaryGoal(f:function)(op:binary_operation):Prop:=forall h:OriginalScope,forall origin prefix a k e m v w,
 star Csem.step E.ge(source_initial h origin)prefix(ExprState f a k e m)->
 full_BinaryOperationOccurrence a op v w->full_binary_math_guard op v w.
Definition SourceUnaryGoal(f:function)(op:unary_operation):Prop:=forall h:OriginalScope,forall origin prefix a k e m v,
 star Csem.step E.ge(source_initial h origin)prefix(ExprState f a k e m)->
 full_UnaryOperationOccurrence a op v->full_unary_math_guard op v.
Definition ArrayGoal(lower:bool):Prop:=forall h:OriginalScope,forall origin prefix index k e m C,
 star Csem.step E.ge(source_initial h origin)prefix
 (ExprState S.f_pprz_itrig_sin(C(Evalof(Eloc(scope_tb h)(Ptrofs.repr(2*Int.signed index))Full tshort)tshort))k e m)->
 Csem.context RV RV C->if lower then 0<=2*Int.signed index else Int.signed index<6434.

(** Each selector below ranges over actual nodes of the unchanged Source.v
    function body. Eassignop sites retain their original source operator; the
    runtime guard is checked at its resulting Csem binary arithmetic redex. *)
Definition operation_is(kind:nat)(a:expr):bool:=match kind,a with
 |0%nat,Ebinop Oadd _ _ _|1%nat,Ebinop Osub _ _ _|2%nat,Ebinop Omul _ _ _|3%nat,Eunop Oneg _ _
 |4%nat,Eassignop Osub _ _ _ _|5%nat,Eassignop Oadd _ _ _ _=>true
 |6%nat,Eunop Oneg(Evalof(Evar id _)_)_=>Pos.eqb id S._angle
 |7%nat,Eunop Oneg(Evalof(Ederef _ _)_)_=>true
 |8%nat,Evalof(Ederef(Ebinop Oadd(Evalof(Evar id _)_)_ _)_)_=>Pos.eqb id S._pprz_trig_int
 |_ ,_=>false end.
Definition OperationSite(f:function)(kind n:nat):Prop:=exists a,nth_error(filter(operation_is kind)(Sites.statement_expressions(fn_body f)))n=Some a.

Definition AssertionSite(n:nat):Prop:=nth_error(original_assertions(fn_body H.f_main))(Nat.pred n)=Some(original_assertion_expr n).

(** main.overflow.1; original main:14. *)
Definition property_main_overflow_1:Prop:=OperationSite H.f_main 2 0 /\ MainOverflowGoal 1 false.

(** main.assertion.1; original main:14. *)
Definition property_main_assertion_1:Prop:=AssertionSite 1 /\ AssertionGoal 1.

(** main.overflow.2; original main:15. *)
Definition property_main_overflow_2:Prop:=OperationSite H.f_main 2 1 /\ MainOverflowGoal 2 false.

(** main.overflow.3; original main:15. *)
Definition property_main_overflow_3:Prop:=OperationSite H.f_main 3 0 /\ MainOverflowGoal 2 true.

(** main.assertion.2; original main:15. *)
Definition property_main_assertion_2:Prop:=AssertionSite 2 /\ AssertionGoal 2.

(** main.assertion.3; original main:16. *)
Definition property_main_assertion_3:Prop:=AssertionSite 3 /\ AssertionGoal 3.

(** main.assertion.4; original main:17. *)
Definition property_main_assertion_4:Prop:=AssertionSite 4 /\ AssertionGoal 4.

(** main.assertion.5; original main:18. *)
Definition property_main_assertion_5:Prop:=AssertionSite 5 /\ AssertionGoal 5.

(** main.assertion.6; original main:19. *)
Definition property_main_assertion_6:Prop:=AssertionSite 6 /\ AssertionGoal 6.

(** main.assertion.7; original main:20. *)
Definition property_main_assertion_7:Prop:=AssertionSite 7 /\ AssertionGoal 7.

(** main.assertion.8; original main:23. *)
Definition property_main_assertion_8:Prop:=AssertionSite 8 /\ AssertionGoal 8.

(** memcpy.pointer_arithmetic.1; original memcpy:33. *)
Definition property_memcpy_pointer_arithmetic_1:Prop:=MemcpyGoal 1.

(** memcpy.pointer.1; original memcpy:33. *)
Definition property_memcpy_pointer_1:Prop:=MemcpyGoal 2.

(** memcpy.pointer_arithmetic.2; original memcpy:33. *)
Definition property_memcpy_pointer_arithmetic_2:Prop:=MemcpyGoal 3.

(** memcpy.pointer_arithmetic.3; original memcpy:34. *)
Definition property_memcpy_pointer_arithmetic_3:Prop:=MemcpyGoal 4.

(** memcpy.pointer.2; original memcpy:34. *)
Definition property_memcpy_pointer_2:Prop:=MemcpyGoal 5.

(** memcpy.pointer_arithmetic.4; original memcpy:34. *)
Definition property_memcpy_pointer_arithmetic_4:Prop:=MemcpyGoal 6.

(** main.precondition_instance.1; original main:25. *)
Definition property_main_precondition_instance_1:Prop:=MemcpyGoal 7.

(** main.precondition_instance.2; original main:25. *)
Definition property_main_precondition_instance_2:Prop:=MemcpyGoal 8.

(** main.precondition_instance.3; original main:25. *)
Definition property_main_precondition_instance_3:Prop:=MemcpyGoal 9.

(** main.assertion.9; original main:26. *)
Definition property_main_assertion_9:Prop:=AssertionSite 9 /\ AssertionGoal 9.

(** orientationGetEulers_f.pointer_dereference.1; original orientationGetEulers_f:16. *)
Definition property_orientationGetEulers_f_pointer_dereference_1:Prop:=Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\ ColdFunctionGoal S.f_orientationGetEulers_f.

(** orientationGetEulers_f.pointer_dereference.2; original orientationGetEulers_f:16. *)
Definition property_orientationGetEulers_f_pointer_dereference_2:Prop:=Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\ ColdFunctionGoal S.f_orientationGetEulers_f.

(** orientationGetEulers_f.pointer_dereference.3; original orientationGetEulers_f:16. *)
Definition property_orientationGetEulers_f_pointer_dereference_3:Prop:=Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\ ColdFunctionGoal S.f_orientationGetEulers_f.

(** orientationGetEulers_f.pointer_dereference.4; original orientationGetEulers_f:16. *)
Definition property_orientationGetEulers_f_pointer_dereference_4:Prop:=Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\ ColdFunctionGoal S.f_orientationGetEulers_f.

(** orientationGetEulers_f.pointer_dereference.5; original orientationGetEulers_f:16. *)
Definition property_orientationGetEulers_f_pointer_dereference_5:Prop:=Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\ ColdFunctionGoal S.f_orientationGetEulers_f.

(** orientationGetEulers_f.pointer_dereference.6; original orientationGetEulers_f:16. *)
Definition property_orientationGetEulers_f_pointer_dereference_6:Prop:=Sites.FieldSiteExists(fn_body S.f_orientationGetEulers_f)S._status 0 /\ ColdFunctionGoal S.f_orientationGetEulers_f.

(** orientationGetEulers_i.pointer_dereference.1; original orientationGetEulers_i:8. *)
Definition property_orientationGetEulers_i_pointer_dereference_1:Prop:=Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0 /\ ScalarCallGoal S.f_orientationGetEulers_i Mint8unsigned 1.

(** orientationGetEulers_i.pointer_dereference.2; original orientationGetEulers_i:8. *)
Definition property_orientationGetEulers_i_pointer_dereference_2:Prop:=Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0 /\ ScalarCallGoal S.f_orientationGetEulers_i Mint8unsigned 2.

(** orientationGetEulers_i.pointer_dereference.3; original orientationGetEulers_i:8. *)
Definition property_orientationGetEulers_i_pointer_dereference_3:Prop:=Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0 /\ ScalarCallGoal S.f_orientationGetEulers_i Mint8unsigned 3.

(** orientationGetEulers_i.pointer_dereference.4; original orientationGetEulers_i:8. *)
Definition property_orientationGetEulers_i_pointer_dereference_4:Prop:=Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0 /\ ScalarCallGoal S.f_orientationGetEulers_i Mint8unsigned 4.

(** orientationGetEulers_i.pointer_dereference.5; original orientationGetEulers_i:8. *)
Definition property_orientationGetEulers_i_pointer_dereference_5:Prop:=Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0 /\ ScalarCallGoal S.f_orientationGetEulers_i Mint8unsigned 5.

(** orientationGetEulers_i.pointer_dereference.6; original orientationGetEulers_i:8. *)
Definition property_orientationGetEulers_i_pointer_dereference_6:Prop:=Sites.FieldSiteExists (fn_body S.f_orientationGetEulers_i) S._status 0 /\ ScalarCallGoal S.f_orientationGetEulers_i Mint8unsigned 6.

(** pprz_itrig_cos.overflow.1; original pprz_itrig_cos:34. *)
Definition property_pprz_itrig_cos_overflow_1:Prop:=OperationSite S.f_pprz_itrig_cos 0 0 /\ SourceBinaryGoal S.f_pprz_itrig_cos Oadd.

(** pprz_itrig_sin.overflow.1; original pprz_itrig_sin:436. *)
Definition property_pprz_itrig_sin_overflow_1:Prop:=OperationSite S.f_pprz_itrig_sin 4 0 /\ SourceBinaryGoal S.f_pprz_itrig_sin Osub.

(** pprz_itrig_sin.overflow.2; original pprz_itrig_sin:436. *)
Definition property_pprz_itrig_sin_overflow_2:Prop:=OperationSite S.f_pprz_itrig_sin 5 0 /\ SourceBinaryGoal S.f_pprz_itrig_sin Oadd.

(** pprz_itrig_sin.overflow.3; original pprz_itrig_sin:438. *)
Definition property_pprz_itrig_sin_overflow_3:Prop:=OperationSite S.f_pprz_itrig_sin 1 0 /\ SourceBinaryGoal S.f_pprz_itrig_sin Osub.

(** pprz_itrig_sin.overflow.4; original pprz_itrig_sin:440. *)
Definition property_pprz_itrig_sin_overflow_4:Prop:=OperationSite S.f_pprz_itrig_sin 1 1 /\ SourceBinaryGoal S.f_pprz_itrig_sin Osub.

(** pprz_itrig_sin.array_bounds.1; original pprz_itrig_sin:448. *)
Definition property_pprz_itrig_sin_array_bounds_1:Prop:=OperationSite S.f_pprz_itrig_sin 8 0 /\ ArrayGoal true.

(** pprz_itrig_sin.array_bounds.2; original pprz_itrig_sin:448. *)
Definition property_pprz_itrig_sin_array_bounds_2:Prop:=OperationSite S.f_pprz_itrig_sin 8 0 /\ ArrayGoal false.

(** pprz_itrig_sin.overflow.5; original pprz_itrig_sin:450. *)
Definition property_pprz_itrig_sin_overflow_5:Prop:=OperationSite S.f_pprz_itrig_sin 6 0 /\ SourceUnaryGoal S.f_pprz_itrig_sin Oneg.

(** pprz_itrig_sin.array_bounds.3; original pprz_itrig_sin:450. *)
Definition property_pprz_itrig_sin_array_bounds_3:Prop:=OperationSite S.f_pprz_itrig_sin 8 1 /\ ArrayGoal true.

(** pprz_itrig_sin.array_bounds.4; original pprz_itrig_sin:450. *)
Definition property_pprz_itrig_sin_array_bounds_4:Prop:=OperationSite S.f_pprz_itrig_sin 8 1 /\ ArrayGoal false.

(** pprz_itrig_sin.overflow.6; original pprz_itrig_sin:450. *)
Definition property_pprz_itrig_sin_overflow_6:Prop:=OperationSite S.f_pprz_itrig_sin 7 0 /\ SourceUnaryGoal S.f_pprz_itrig_sin Oneg.

(** stab_sp_rotate_f.pointer_dereference.1; original stab_sp_rotate_f:53. *)
Definition property_stab_sp_rotate_f_pointer_dereference_1:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.2; original stab_sp_rotate_f:53. *)
Definition property_stab_sp_rotate_f_pointer_dereference_2:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.3; original stab_sp_rotate_f:53. *)
Definition property_stab_sp_rotate_f_pointer_dereference_3:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.4; original stab_sp_rotate_f:53. *)
Definition property_stab_sp_rotate_f_pointer_dereference_4:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.5; original stab_sp_rotate_f:53. *)
Definition property_stab_sp_rotate_f_pointer_dereference_5:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.6; original stab_sp_rotate_f:53. *)
Definition property_stab_sp_rotate_f_pointer_dereference_6:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._psi 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.7; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_7:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.8; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_8:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.9; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_9:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.10; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_10:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.11; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_11:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.12; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_12:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._x 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.13; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_13:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.14; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_14:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.15; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_15:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.16; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_16:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.17; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_17:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_f.pointer_dereference.18; original stab_sp_rotate_f:56. *)
Definition property_stab_sp_rotate_f_pointer_dereference_18:Prop:=Sites.FieldSiteExists(fn_body S.f_stab_sp_rotate_f)S._y 0 /\ ColdFunctionGoal S.f_stab_sp_rotate_f.

(** stab_sp_rotate_i.pointer_dereference.1; original stab_sp_rotate_i:40. *)
Definition property_stab_sp_rotate_i_pointer_dereference_1:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 1.

(** stab_sp_rotate_i.pointer_dereference.2; original stab_sp_rotate_i:40. *)
Definition property_stab_sp_rotate_i_pointer_dereference_2:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 2.

(** stab_sp_rotate_i.pointer_dereference.3; original stab_sp_rotate_i:40. *)
Definition property_stab_sp_rotate_i_pointer_dereference_3:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 3.

(** stab_sp_rotate_i.pointer_dereference.4; original stab_sp_rotate_i:40. *)
Definition property_stab_sp_rotate_i_pointer_dereference_4:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 4.

(** stab_sp_rotate_i.pointer_dereference.5; original stab_sp_rotate_i:40. *)
Definition property_stab_sp_rotate_i_pointer_dereference_5:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 5.

(** stab_sp_rotate_i.pointer_dereference.6; original stab_sp_rotate_i:40. *)
Definition property_stab_sp_rotate_i_pointer_dereference_6:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._psi 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 6.

(** stab_sp_rotate_i.overflow.1; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_overflow_1:Prop:=OperationSite S.f_stab_sp_rotate_i 3 0 /\ SourceUnaryGoal S.f_stab_sp_rotate_i Oneg.

(** stab_sp_rotate_i.pointer_dereference.7; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_7:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 1.

(** stab_sp_rotate_i.pointer_dereference.8; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_8:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 2.

(** stab_sp_rotate_i.pointer_dereference.9; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_9:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 3.

(** stab_sp_rotate_i.pointer_dereference.10; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_10:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 4.

(** stab_sp_rotate_i.pointer_dereference.11; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_11:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 5.

(** stab_sp_rotate_i.pointer_dereference.12; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_12:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._x 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 6.

(** stab_sp_rotate_i.overflow.2; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_overflow_2:Prop:=OperationSite S.f_stab_sp_rotate_i 2 0 /\ SourceBinaryGoal S.f_stab_sp_rotate_i Omul.

(** stab_sp_rotate_i.pointer_dereference.13; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_13:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 1.

(** stab_sp_rotate_i.pointer_dereference.14; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_14:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 2.

(** stab_sp_rotate_i.pointer_dereference.15; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_15:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 3.

(** stab_sp_rotate_i.pointer_dereference.16; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_16:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 4.

(** stab_sp_rotate_i.pointer_dereference.17; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_17:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 5.

(** stab_sp_rotate_i.pointer_dereference.18; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_pointer_dereference_18:Prop:=Sites.FieldSiteExists (fn_body S.f_stab_sp_rotate_i) S._y 0 /\ ScalarCallGoal S.f_stab_sp_rotate_i Mint32 6.

(** stab_sp_rotate_i.overflow.3; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_overflow_3:Prop:=OperationSite S.f_stab_sp_rotate_i 2 1 /\ SourceBinaryGoal S.f_stab_sp_rotate_i Omul.

(** stab_sp_rotate_i.overflow.4; original stab_sp_rotate_i:44. *)
Definition property_stab_sp_rotate_i_overflow_4:Prop:=OperationSite S.f_stab_sp_rotate_i 0 0 /\ SourceBinaryGoal S.f_stab_sp_rotate_i Oadd.

(** stab_sp_rotate_i.overflow.5; original stab_sp_rotate_i:45. *)
Definition property_stab_sp_rotate_i_overflow_5:Prop:=OperationSite S.f_stab_sp_rotate_i 2 2 /\ SourceBinaryGoal S.f_stab_sp_rotate_i Omul.

(** stab_sp_rotate_i.overflow.6; original stab_sp_rotate_i:45. *)
Definition property_stab_sp_rotate_i_overflow_6:Prop:=OperationSite S.f_stab_sp_rotate_i 2 3 /\ SourceBinaryGoal S.f_stab_sp_rotate_i Omul.

(** stab_sp_rotate_i.overflow.7; original stab_sp_rotate_i:45. *)
Definition property_stab_sp_rotate_i_overflow_7:Prop:=OperationSite S.f_stab_sp_rotate_i 0 1 /\ SourceBinaryGoal S.f_stab_sp_rotate_i Oadd.

(** stab_sp_rotate_i.overflow.8; original stab_sp_rotate_i:45. *)
Definition property_stab_sp_rotate_i_overflow_8:Prop:=OperationSite S.f_stab_sp_rotate_i 3 1 /\ SourceUnaryGoal S.f_stab_sp_rotate_i Oneg.

(** stab_sp_to_eulers_i.pointer_dereference.1; original stab_sp_to_eulers_i:64. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_1:Prop:=Sites.FieldSiteExists Sites.entry_body S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 1.

(** stab_sp_to_eulers_i.pointer_dereference.2; original stab_sp_to_eulers_i:64. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_2:Prop:=Sites.FieldSiteExists Sites.entry_body S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 2.

(** stab_sp_to_eulers_i.pointer_dereference.3; original stab_sp_to_eulers_i:64. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_3:Prop:=Sites.FieldSiteExists Sites.entry_body S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 3.

(** stab_sp_to_eulers_i.pointer_dereference.4; original stab_sp_to_eulers_i:64. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_4:Prop:=Sites.FieldSiteExists Sites.entry_body S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 4.

(** stab_sp_to_eulers_i.pointer_dereference.5; original stab_sp_to_eulers_i:64. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_5:Prop:=Sites.FieldSiteExists Sites.entry_body S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 5.

(** stab_sp_to_eulers_i.pointer_dereference.6; original stab_sp_to_eulers_i:64. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_6:Prop:=Sites.FieldSiteExists Sites.entry_body S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 6.

(** stab_sp_to_eulers_i.pointer_dereference.7; original stab_sp_to_eulers_i:65. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_7:Prop:=Sites.FieldSiteExists Sites.euler_branch S._format 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.8; original stab_sp_to_eulers_i:65. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_8:Prop:=Sites.FieldSiteExists Sites.euler_branch S._format 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.9; original stab_sp_to_eulers_i:65. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_9:Prop:=Sites.FieldSiteExists Sites.euler_branch S._format 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.10; original stab_sp_to_eulers_i:65. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_10:Prop:=Sites.FieldSiteExists Sites.euler_branch S._format 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.11; original stab_sp_to_eulers_i:65. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_11:Prop:=Sites.FieldSiteExists Sites.euler_branch S._format 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.12; original stab_sp_to_eulers_i:65. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_12:Prop:=Sites.FieldSiteExists Sites.euler_branch S._format 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.13; original stab_sp_to_eulers_i:66. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_13:Prop:=Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.14; original stab_sp_to_eulers_i:66. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_14:Prop:=Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.15; original stab_sp_to_eulers_i:66. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_15:Prop:=Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.16; original stab_sp_to_eulers_i:66. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_16:Prop:=Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.17; original stab_sp_to_eulers_i:66. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_17:Prop:=Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.18; original stab_sp_to_eulers_i:66. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_18:Prop:=Sites.FieldSiteExists Sites.euler_integer_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.19; original stab_sp_to_eulers_i:69. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_19:Prop:=Sites.FieldSiteExists Sites.euler_float_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.20; original stab_sp_to_eulers_i:69. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_20:Prop:=Sites.FieldSiteExists Sites.euler_float_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.21; original stab_sp_to_eulers_i:69. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_21:Prop:=Sites.FieldSiteExists Sites.euler_float_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.22; original stab_sp_to_eulers_i:69. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_22:Prop:=Sites.FieldSiteExists Sites.euler_float_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.23; original stab_sp_to_eulers_i:69. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_23:Prop:=Sites.FieldSiteExists Sites.euler_float_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.24; original stab_sp_to_eulers_i:69. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_24:Prop:=Sites.FieldSiteExists Sites.euler_float_branch S._sp 0 /\ ColdBranchGoal Sites.euler_branch.

(** stab_sp_to_eulers_i.pointer_dereference.25; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_25:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 1.

(** stab_sp_to_eulers_i.pointer_dereference.26; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_26:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 2.

(** stab_sp_to_eulers_i.pointer_dereference.27; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_27:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 3.

(** stab_sp_to_eulers_i.pointer_dereference.28; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_28:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 4.

(** stab_sp_to_eulers_i.pointer_dereference.29; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_29:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 5.

(** stab_sp_to_eulers_i.pointer_dereference.30; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_30:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 6.

(** stab_sp_to_eulers_i.pointer_dereference.31; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_31:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 1 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 1.

(** stab_sp_to_eulers_i.pointer_dereference.32; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_32:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 1 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 2.

(** stab_sp_to_eulers_i.pointer_dereference.33; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_33:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 1 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 3.

(** stab_sp_to_eulers_i.pointer_dereference.34; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_34:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 1 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 4.

(** stab_sp_to_eulers_i.pointer_dereference.35; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_35:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 1 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 5.

(** stab_sp_to_eulers_i.pointer_dereference.36; original stab_sp_to_eulers_i:72. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_36:Prop:=Sites.FieldSiteExists Sites.entry_else1 S._type 1 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 6.

(** stab_sp_to_eulers_i.pointer_dereference.37; original stab_sp_to_eulers_i:73. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_37:Prop:=Sites.FieldSiteExists Sites.quat_branch S._format 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.38; original stab_sp_to_eulers_i:73. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_38:Prop:=Sites.FieldSiteExists Sites.quat_branch S._format 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.39; original stab_sp_to_eulers_i:73. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_39:Prop:=Sites.FieldSiteExists Sites.quat_branch S._format 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.40; original stab_sp_to_eulers_i:73. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_40:Prop:=Sites.FieldSiteExists Sites.quat_branch S._format 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.41; original stab_sp_to_eulers_i:73. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_41:Prop:=Sites.FieldSiteExists Sites.quat_branch S._format 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.42; original stab_sp_to_eulers_i:73. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_42:Prop:=Sites.FieldSiteExists Sites.quat_branch S._format 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.43; original stab_sp_to_eulers_i:80. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_43:Prop:=Sites.FieldSiteExists Sites.quat_float_branch S._sp 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.44; original stab_sp_to_eulers_i:80. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_44:Prop:=Sites.FieldSiteExists Sites.quat_float_branch S._sp 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.45; original stab_sp_to_eulers_i:80. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_45:Prop:=Sites.FieldSiteExists Sites.quat_float_branch S._sp 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.46; original stab_sp_to_eulers_i:80. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_46:Prop:=Sites.FieldSiteExists Sites.quat_float_branch S._sp 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.47; original stab_sp_to_eulers_i:80. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_47:Prop:=Sites.FieldSiteExists Sites.quat_float_branch S._sp 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.48; original stab_sp_to_eulers_i:80. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_48:Prop:=Sites.FieldSiteExists Sites.quat_float_branch S._sp 0 /\ ColdBranchGoal Sites.quat_branch.

(** stab_sp_to_eulers_i.pointer_dereference.49; original stab_sp_to_eulers_i:84. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_49:Prop:=Sites.FieldSiteExists Sites.entry_else2 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 1.

(** stab_sp_to_eulers_i.pointer_dereference.50; original stab_sp_to_eulers_i:84. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_50:Prop:=Sites.FieldSiteExists Sites.entry_else2 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 2.

(** stab_sp_to_eulers_i.pointer_dereference.51; original stab_sp_to_eulers_i:84. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_51:Prop:=Sites.FieldSiteExists Sites.entry_else2 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 3.

(** stab_sp_to_eulers_i.pointer_dereference.52; original stab_sp_to_eulers_i:84. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_52:Prop:=Sites.FieldSiteExists Sites.entry_else2 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 4.

(** stab_sp_to_eulers_i.pointer_dereference.53; original stab_sp_to_eulers_i:84. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_53:Prop:=Sites.FieldSiteExists Sites.entry_else2 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 5.

(** stab_sp_to_eulers_i.pointer_dereference.54; original stab_sp_to_eulers_i:84. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_54:Prop:=Sites.FieldSiteExists Sites.entry_else2 S._type 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 6.

(** stab_sp_to_eulers_i.pointer_dereference.55; original stab_sp_to_eulers_i:85. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_55:Prop:=Sites.FieldSiteExists Sites.ltp_format S._format 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 1.

(** stab_sp_to_eulers_i.pointer_dereference.56; original stab_sp_to_eulers_i:85. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_56:Prop:=Sites.FieldSiteExists Sites.ltp_format S._format 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 2.

(** stab_sp_to_eulers_i.pointer_dereference.57; original stab_sp_to_eulers_i:85. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_57:Prop:=Sites.FieldSiteExists Sites.ltp_format S._format 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 3.

(** stab_sp_to_eulers_i.pointer_dereference.58; original stab_sp_to_eulers_i:85. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_58:Prop:=Sites.FieldSiteExists Sites.ltp_format S._format 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 4.

(** stab_sp_to_eulers_i.pointer_dereference.59; original stab_sp_to_eulers_i:85. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_59:Prop:=Sites.FieldSiteExists Sites.ltp_format S._format 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 5.

(** stab_sp_to_eulers_i.pointer_dereference.60; original stab_sp_to_eulers_i:85. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_60:Prop:=Sites.FieldSiteExists Sites.ltp_format S._format 0 /\ ScalarCallGoal S.f_stab_sp_to_eulers_i Mint32 6.

(** stab_sp_to_eulers_i.pointer_dereference.61; original stab_sp_to_eulers_i:86. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_61:Prop:=Sites.AggregateSite /\ AggregateCallGoal 1.

(** stab_sp_to_eulers_i.pointer_dereference.62; original stab_sp_to_eulers_i:86. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_62:Prop:=Sites.AggregateSite /\ AggregateCallGoal 2.

(** stab_sp_to_eulers_i.pointer_dereference.63; original stab_sp_to_eulers_i:86. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_63:Prop:=Sites.AggregateSite /\ AggregateCallGoal 3.

(** stab_sp_to_eulers_i.pointer_dereference.64; original stab_sp_to_eulers_i:86. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_64:Prop:=Sites.AggregateSite /\ AggregateCallGoal 4.

(** stab_sp_to_eulers_i.pointer_dereference.65; original stab_sp_to_eulers_i:86. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_65:Prop:=Sites.AggregateSite /\ AggregateCallGoal 5.

(** stab_sp_to_eulers_i.pointer_dereference.66; original stab_sp_to_eulers_i:86. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_66:Prop:=Sites.AggregateSite /\ AggregateCallGoal 6.

(** stab_sp_to_eulers_i.pointer_dereference.67; original stab_sp_to_eulers_i:89. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_67:Prop:=Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0 /\ ColdBranchGoal Sites.ltp_float_branch.

(** stab_sp_to_eulers_i.pointer_dereference.68; original stab_sp_to_eulers_i:89. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_68:Prop:=Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0 /\ ColdBranchGoal Sites.ltp_float_branch.

(** stab_sp_to_eulers_i.pointer_dereference.69; original stab_sp_to_eulers_i:89. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_69:Prop:=Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0 /\ ColdBranchGoal Sites.ltp_float_branch.

(** stab_sp_to_eulers_i.pointer_dereference.70; original stab_sp_to_eulers_i:89. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_70:Prop:=Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0 /\ ColdBranchGoal Sites.ltp_float_branch.

(** stab_sp_to_eulers_i.pointer_dereference.71; original stab_sp_to_eulers_i:89. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_71:Prop:=Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0 /\ ColdBranchGoal Sites.ltp_float_branch.

(** stab_sp_to_eulers_i.pointer_dereference.72; original stab_sp_to_eulers_i:89. *)
Definition property_stab_sp_to_eulers_i_pointer_dereference_72:Prop:=Sites.FieldSiteExists Sites.ltp_float_branch S._sp 0 /\ ColdBranchGoal Sites.ltp_float_branch.

Definition Goal:Prop:=
 property_main_overflow_1 /\
 property_main_assertion_1 /\
 property_main_overflow_2 /\
 property_main_overflow_3 /\
 property_main_assertion_2 /\
 property_main_assertion_3 /\
 property_main_assertion_4 /\
 property_main_assertion_5 /\
 property_main_assertion_6 /\
 property_main_assertion_7 /\
 property_main_assertion_8 /\
 property_memcpy_pointer_arithmetic_1 /\
 property_memcpy_pointer_1 /\
 property_memcpy_pointer_arithmetic_2 /\
 property_memcpy_pointer_arithmetic_3 /\
 property_memcpy_pointer_2 /\
 property_memcpy_pointer_arithmetic_4 /\
 property_main_precondition_instance_1 /\
 property_main_precondition_instance_2 /\
 property_main_precondition_instance_3 /\
 property_main_assertion_9 /\
 property_orientationGetEulers_f_pointer_dereference_1 /\
 property_orientationGetEulers_f_pointer_dereference_2 /\
 property_orientationGetEulers_f_pointer_dereference_3 /\
 property_orientationGetEulers_f_pointer_dereference_4 /\
 property_orientationGetEulers_f_pointer_dereference_5 /\
 property_orientationGetEulers_f_pointer_dereference_6 /\
 property_orientationGetEulers_i_pointer_dereference_1 /\
 property_orientationGetEulers_i_pointer_dereference_2 /\
 property_orientationGetEulers_i_pointer_dereference_3 /\
 property_orientationGetEulers_i_pointer_dereference_4 /\
 property_orientationGetEulers_i_pointer_dereference_5 /\
 property_orientationGetEulers_i_pointer_dereference_6 /\
 property_pprz_itrig_cos_overflow_1 /\
 property_pprz_itrig_sin_overflow_1 /\
 property_pprz_itrig_sin_overflow_2 /\
 property_pprz_itrig_sin_overflow_3 /\
 property_pprz_itrig_sin_overflow_4 /\
 property_pprz_itrig_sin_array_bounds_1 /\
 property_pprz_itrig_sin_array_bounds_2 /\
 property_pprz_itrig_sin_overflow_5 /\
 property_pprz_itrig_sin_array_bounds_3 /\
 property_pprz_itrig_sin_array_bounds_4 /\
 property_pprz_itrig_sin_overflow_6 /\
 property_stab_sp_rotate_f_pointer_dereference_1 /\
 property_stab_sp_rotate_f_pointer_dereference_2 /\
 property_stab_sp_rotate_f_pointer_dereference_3 /\
 property_stab_sp_rotate_f_pointer_dereference_4 /\
 property_stab_sp_rotate_f_pointer_dereference_5 /\
 property_stab_sp_rotate_f_pointer_dereference_6 /\
 property_stab_sp_rotate_f_pointer_dereference_7 /\
 property_stab_sp_rotate_f_pointer_dereference_8 /\
 property_stab_sp_rotate_f_pointer_dereference_9 /\
 property_stab_sp_rotate_f_pointer_dereference_10 /\
 property_stab_sp_rotate_f_pointer_dereference_11 /\
 property_stab_sp_rotate_f_pointer_dereference_12 /\
 property_stab_sp_rotate_f_pointer_dereference_13 /\
 property_stab_sp_rotate_f_pointer_dereference_14 /\
 property_stab_sp_rotate_f_pointer_dereference_15 /\
 property_stab_sp_rotate_f_pointer_dereference_16 /\
 property_stab_sp_rotate_f_pointer_dereference_17 /\
 property_stab_sp_rotate_f_pointer_dereference_18 /\
 property_stab_sp_rotate_i_pointer_dereference_1 /\
 property_stab_sp_rotate_i_pointer_dereference_2 /\
 property_stab_sp_rotate_i_pointer_dereference_3 /\
 property_stab_sp_rotate_i_pointer_dereference_4 /\
 property_stab_sp_rotate_i_pointer_dereference_5 /\
 property_stab_sp_rotate_i_pointer_dereference_6 /\
 property_stab_sp_rotate_i_overflow_1 /\
 property_stab_sp_rotate_i_pointer_dereference_7 /\
 property_stab_sp_rotate_i_pointer_dereference_8 /\
 property_stab_sp_rotate_i_pointer_dereference_9 /\
 property_stab_sp_rotate_i_pointer_dereference_10 /\
 property_stab_sp_rotate_i_pointer_dereference_11 /\
 property_stab_sp_rotate_i_pointer_dereference_12 /\
 property_stab_sp_rotate_i_overflow_2 /\
 property_stab_sp_rotate_i_pointer_dereference_13 /\
 property_stab_sp_rotate_i_pointer_dereference_14 /\
 property_stab_sp_rotate_i_pointer_dereference_15 /\
 property_stab_sp_rotate_i_pointer_dereference_16 /\
 property_stab_sp_rotate_i_pointer_dereference_17 /\
 property_stab_sp_rotate_i_pointer_dereference_18 /\
 property_stab_sp_rotate_i_overflow_3 /\
 property_stab_sp_rotate_i_overflow_4 /\
 property_stab_sp_rotate_i_overflow_5 /\
 property_stab_sp_rotate_i_overflow_6 /\
 property_stab_sp_rotate_i_overflow_7 /\
 property_stab_sp_rotate_i_overflow_8 /\
 property_stab_sp_to_eulers_i_pointer_dereference_1 /\
 property_stab_sp_to_eulers_i_pointer_dereference_2 /\
 property_stab_sp_to_eulers_i_pointer_dereference_3 /\
 property_stab_sp_to_eulers_i_pointer_dereference_4 /\
 property_stab_sp_to_eulers_i_pointer_dereference_5 /\
 property_stab_sp_to_eulers_i_pointer_dereference_6 /\
 property_stab_sp_to_eulers_i_pointer_dereference_7 /\
 property_stab_sp_to_eulers_i_pointer_dereference_8 /\
 property_stab_sp_to_eulers_i_pointer_dereference_9 /\
 property_stab_sp_to_eulers_i_pointer_dereference_10 /\
 property_stab_sp_to_eulers_i_pointer_dereference_11 /\
 property_stab_sp_to_eulers_i_pointer_dereference_12 /\
 property_stab_sp_to_eulers_i_pointer_dereference_13 /\
 property_stab_sp_to_eulers_i_pointer_dereference_14 /\
 property_stab_sp_to_eulers_i_pointer_dereference_15 /\
 property_stab_sp_to_eulers_i_pointer_dereference_16 /\
 property_stab_sp_to_eulers_i_pointer_dereference_17 /\
 property_stab_sp_to_eulers_i_pointer_dereference_18 /\
 property_stab_sp_to_eulers_i_pointer_dereference_19 /\
 property_stab_sp_to_eulers_i_pointer_dereference_20 /\
 property_stab_sp_to_eulers_i_pointer_dereference_21 /\
 property_stab_sp_to_eulers_i_pointer_dereference_22 /\
 property_stab_sp_to_eulers_i_pointer_dereference_23 /\
 property_stab_sp_to_eulers_i_pointer_dereference_24 /\
 property_stab_sp_to_eulers_i_pointer_dereference_25 /\
 property_stab_sp_to_eulers_i_pointer_dereference_26 /\
 property_stab_sp_to_eulers_i_pointer_dereference_27 /\
 property_stab_sp_to_eulers_i_pointer_dereference_28 /\
 property_stab_sp_to_eulers_i_pointer_dereference_29 /\
 property_stab_sp_to_eulers_i_pointer_dereference_30 /\
 property_stab_sp_to_eulers_i_pointer_dereference_31 /\
 property_stab_sp_to_eulers_i_pointer_dereference_32 /\
 property_stab_sp_to_eulers_i_pointer_dereference_33 /\
 property_stab_sp_to_eulers_i_pointer_dereference_34 /\
 property_stab_sp_to_eulers_i_pointer_dereference_35 /\
 property_stab_sp_to_eulers_i_pointer_dereference_36 /\
 property_stab_sp_to_eulers_i_pointer_dereference_37 /\
 property_stab_sp_to_eulers_i_pointer_dereference_38 /\
 property_stab_sp_to_eulers_i_pointer_dereference_39 /\
 property_stab_sp_to_eulers_i_pointer_dereference_40 /\
 property_stab_sp_to_eulers_i_pointer_dereference_41 /\
 property_stab_sp_to_eulers_i_pointer_dereference_42 /\
 property_stab_sp_to_eulers_i_pointer_dereference_43 /\
 property_stab_sp_to_eulers_i_pointer_dereference_44 /\
 property_stab_sp_to_eulers_i_pointer_dereference_45 /\
 property_stab_sp_to_eulers_i_pointer_dereference_46 /\
 property_stab_sp_to_eulers_i_pointer_dereference_47 /\
 property_stab_sp_to_eulers_i_pointer_dereference_48 /\
 property_stab_sp_to_eulers_i_pointer_dereference_49 /\
 property_stab_sp_to_eulers_i_pointer_dereference_50 /\
 property_stab_sp_to_eulers_i_pointer_dereference_51 /\
 property_stab_sp_to_eulers_i_pointer_dereference_52 /\
 property_stab_sp_to_eulers_i_pointer_dereference_53 /\
 property_stab_sp_to_eulers_i_pointer_dereference_54 /\
 property_stab_sp_to_eulers_i_pointer_dereference_55 /\
 property_stab_sp_to_eulers_i_pointer_dereference_56 /\
 property_stab_sp_to_eulers_i_pointer_dereference_57 /\
 property_stab_sp_to_eulers_i_pointer_dereference_58 /\
 property_stab_sp_to_eulers_i_pointer_dereference_59 /\
 property_stab_sp_to_eulers_i_pointer_dereference_60 /\
 property_stab_sp_to_eulers_i_pointer_dereference_61 /\
 property_stab_sp_to_eulers_i_pointer_dereference_62 /\
 property_stab_sp_to_eulers_i_pointer_dereference_63 /\
 property_stab_sp_to_eulers_i_pointer_dereference_64 /\
 property_stab_sp_to_eulers_i_pointer_dereference_65 /\
 property_stab_sp_to_eulers_i_pointer_dereference_66 /\
 property_stab_sp_to_eulers_i_pointer_dereference_67 /\
 property_stab_sp_to_eulers_i_pointer_dereference_68 /\
 property_stab_sp_to_eulers_i_pointer_dereference_69 /\
 property_stab_sp_to_eulers_i_pointer_dereference_70 /\
 property_stab_sp_to_eulers_i_pointer_dereference_71 /\
 property_stab_sp_to_eulers_i_pointer_dereference_72.
