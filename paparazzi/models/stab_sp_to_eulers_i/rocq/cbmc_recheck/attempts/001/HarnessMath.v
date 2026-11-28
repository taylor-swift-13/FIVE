From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy.
From PprzTrigRelationSupport Require Import PlainCore PureEval BranchPure.
From StabCbmcAttempt001 Require Import RecheckArithmetic ObserverExpressions FullMathGuards FullPurePrefixes FullObservations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.
Lemma original_product_math e m id b z:
 e!id=Some(b,tint)->Mem.load Mint32 m b 0=Some(Vint(Int.repr z))->command_bound z->
 full_math_guarded X.ge e m(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read id)tint).
Proof.
 intros E L B;eapply full_math_binop with(vl:=Vint(Int.repr 16383))(vr:=Vint(Int.repr z));try exact I;try reflexivity.
 - change(pure_rval X.ge e m(int_read id)=Some(Vint(Int.repr z)));eapply int_read_value;eauto.
 - change(signed32(Int.signed(Int.repr 16383)*Int.signed(Int.repr z))).
   rewrite(Int.signed_repr 16383)by(change(-2147483648<=16383<=2147483647);lia).
   rewrite Int.signed_repr by(apply bounded_i32;exact B);exact(proj1(product_i32 z B)).
Qed.
Lemma original_product_value e m id b z:
 e!id=Some(b,tint)->Mem.load Mint32 m b 0=Some(Vint(Int.repr z))->
 branch_rval X.ge e m(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read id)tint)=Some(Vint(Int.mul(Int.repr 16383)(Int.repr z))).
Proof.
 intros E L;change(pure_rval X.ge e m(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read id)tint)=Some(Vint(Int.mul(Int.repr 16383)(Int.repr z)))).
 eapply pure_binary_value;[reflexivity|eapply int_read_value;eauto|reflexivity].
Qed.
Theorem original_roll_formula_math e m b y:
 e!H._y=Some(b,tint)->Mem.load Mint32 m b 0=Some(Vint(Int.repr y))->command_bound y->full_math_guarded X.ge e m formula_roll.
Proof.
 intros E L B;unfold formula_roll;eapply full_math_binop.
 - eapply original_product_math;eauto.
 - exact I.
 - eapply original_product_value;eauto.
 - reflexivity.
 - change(0<=14<32);lia.
Qed.
Theorem original_pitch_formula_math e m b x:
 e!H._x=Some(b,tint)->Mem.load Mint32 m b 0=Some(Vint(Int.repr x))->command_bound x->full_math_guarded X.ge e m formula_pitch.
Proof.
 intros E L B;unfold formula_pitch;eapply full_math_binop.
 - eapply full_math_unop.
   + eapply original_product_math;eauto.
   + eapply original_product_value;eauto.
   + change(signed32(-Int.signed(Int.mul(Int.repr 16383)(Int.repr x)))).
     rewrite(mul_bits x B),Int.signed_repr by(exact(proj1(product_i32 x B)));exact(proj2(product_i32 x B)).
 - exact I.
 - assert(V:branch_rval X.ge e m(Eunop Oneg(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read H._x)tint)tint)=Some(Vint(Int.neg(Int.mul(Int.repr 16383)(Int.repr x))))).
   { change(pure_rval X.ge e m(Eunop Oneg(Ebinop Omul(Eval(Vint(Int.repr 16383))tint)(int_read H._x)tint)tint)=Some(Vint(Int.neg(Int.mul(Int.repr 16383)(Int.repr x))))).
     eapply pure_unary_value;[exact(original_product_value e m H._x b x E L)|reflexivity]. }
   exact V.
 - reflexivity.
 - change(0<=14<32);lia.
Qed.
Lemma comparison_formula_math e m op lhs rhs ty:
 (forall v w,full_binary_math_guard op v w)->full_math_guarded X.ge e m lhs->full_math_guarded X.ge e m rhs->full_math_guarded X.ge e m(Ebinop op lhs rhs ty).
Proof. intros SAFE L R;split;[exact L|];split;[exact R|];intros;apply SAFE. Qed.
Theorem original_assertion_1_math e m b y:
 e!H._y=Some(b,tint)->Mem.load Mint32 m b 0=Some(Vint(Int.repr y))->command_bound y->full_math_guarded X.ge e m(original_assertion_expr 1).
Proof.
 intros E L B;rewrite original_assertion_1_shape;apply comparison_formula_math.
 - intros v w;destruct v,w;exact I.
 - exact I.
 - eapply original_roll_formula_math;eauto.
Qed.
Theorem original_assertion_2_math e m b x:
 e!H._x=Some(b,tint)->Mem.load Mint32 m b 0=Some(Vint(Int.repr x))->command_bound x->full_math_guarded X.ge e m(original_assertion_expr 2).
Proof.
 intros E L B;rewrite original_assertion_2_shape;apply comparison_formula_math.
 - intros v w;destruct v,w;exact I.
 - exact I.
 - eapply original_pitch_formula_math;eauto.
Qed.
Theorem original_main_overflow_prefix n e m b z f k mf residual:
 (n=1%nat/\e!H._y=Some(b,tint)\/n=2%nat/\e!H._x=Some(b,tint))->
 Mem.load Mint32 m b 0=Some(Vint(Int.repr z))->command_bound z->
 expression_prefix X.ge f k e m(original_assertion_expr n)mf residual->full_math_guarded X.ge e mf residual.
Proof.
 intros [[N E]|[N E]] L B PATH;subst n.
 - exact(proj2(full_math_every_pure_prefix X.ge f k e m(original_assertion_expr 1)mf residual eq_refl(original_assertion_1_math e m b z E L B)PATH)).
 - exact(proj2(full_math_every_pure_prefix X.ge f k e m(original_assertion_expr 2)mf residual eq_refl(original_assertion_2_math e m b z E L B)PATH)).
Qed.
Print Assumptions original_main_overflow_prefix.
