From Stdlib Require Import List ZArith String.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Contract Bits FloatClass.
From FivePIDSupport Require Import Bits BitsCalls.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
From FivePIDFilteredSupport Require Import LPFinite.
From FivePIDRecheckSupport Require Import MathGuards.
From FivePIDFilteredSupport Require Import Tracked LPControl Calls.
#[local] Hint Extern 1(GuardedExpression _ _ _) => constructor;cbv delta[finite_test bit_call];LPControl.trivial_math :typeclass_instances.
Lemma finite_test_total:forall e m k id b x Q,
 finite32 x->
 e!id=Some(b,tfloat)->e!FiveCrazyfliePID.Source.___FLOAT_BITS=None->
 Mem.load Mfloat32 m b 0=Some(Vsingle x)->
 (forall mf,OldFrame m mf->Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(Eval(finite_value x)tint)k e mf))->
 Tracked.total FiveCrazyfliePID.Execution.ge Q(ExprState FiveCrazyfliePID.Source.f_lpf2pApply(finite_test id)k e m).
Proof.
 intros e m k id b x Q FIN LOOK GLOBAL LD END.
 assert(ROOT:GuardedExpression e m(finite_test id))by typeclasses eauto.
 pose proof(finite_cmp_true x FIN)as CMP.
 pose proof(old_frame_refl m)as FRAME.
 pose proof(float_deref m b x LD)as ARG.
 let rec reduce := repeat(progress(
 cbn[finite_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_unary_operation sem_notbool bool_val classify_bool sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?ARG,?CMP,?dec_eq_true)) in
 let rec reduce_in IN := repeat(progress(
 cbn[finite_test bit_call bit_type Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred
 Cexec.ret Cexec.expr_final_state List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint tuint noattr
 sem_unary_operation sem_notbool bool_val classify_bool sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int]in IN;
 rewrite ?LOOK,?GLOBAL,?bit_symbol,?bit_function,?bit_signature,?bit_address,?ARG,?CMP,?dec_eq_true in IN)) in
 let rec dag frame := lazymatch goal with|-Tracked.total _ _ ?st=>idtac "NODE" st end;first[
match goal with|-Tracked.total _ _ (ExprState _ (Eunop Onotbool(Ebinop Olt(Ebinop Oand(Eval _ _) _ _) _ _) _) _ _ _)=>
 eapply LPControl.pure_prefix_total with(v:=Vint Int.zero);[reflexivity|
 change(sem_notbool(Val.of_bool(Int.cmpu Clt(Int.and(Float32.to_bits x)(Int.repr 2147483647))(Int.repr 2139095040)))tint Mem.empty=Some(Vint Int.zero));rewrite CMP;reflexivity|LPControl.trivial_math|apply END;exact frame]end|
 solve[apply END;exact frame]|
 solve[eapply LPControl.pure_prefix_total with(v:=finite_value x);[reflexivity|cbn[PureEval.pure_rval finite_value typeof tfloat tint tuint noattr sem_unary_operation sem_notbool bool_val classify_bool sem_binary_operation sem_and sem_binarith classify_binarith sem_cmp classify_cmp sem_cast classify_cast cast_int_int];rewrite ?CMP;reflexivity|LPControl.trivial_math|apply END;exact frame]]|
 match goal with|-Tracked.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>
 apply LPControl.return_to_caller_total;dag frame end|
 match goal with|-Tracked.total _ _ (Callstate(Internal FiveCrazyfliePID.Source.f___FLOAT_BITS)[Vsingle ?z]?base ?cur)=>
 eapply Calls.bits_tracked;[exact I|];
 let freshmem:=fresh "mf"in let NEW:=fresh "BITFRAME"in intros freshmem NEW;
 let LOAD:=fresh "LOAD"in assert(LOAD:Mem.load Mfloat32 freshmem b 0=Some(Vsingle x))by
 (rewrite(old_load _ _ NEW Mfloat32 b 0(loaded_valid _ _ _ _ _ LD));exact LD);
 clear LD ARG;rename LOAD into LD;
 pose proof(float_deref freshmem b x LD)as ARG;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame NEW)as F;dag F end|
 lazymatch goal with|-Tracked.total _ _ (ExprState _ ?aa _ ?ee ?mm)=>
 let GG:=fresh "MATH"in assert(GG:GuardedExpression ee mm aa)by typeclasses eauto;
 eapply LPControl.quiet_successors_total with(MATH:=GG)end;[
 reflexivity|
 reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]]
 in eapply LPControl.quiet_successors_total with(MATH:=ROOT);[
 reflexivity|
 reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag FRAME].
Qed.
Print Assumptions finite_test_total.
