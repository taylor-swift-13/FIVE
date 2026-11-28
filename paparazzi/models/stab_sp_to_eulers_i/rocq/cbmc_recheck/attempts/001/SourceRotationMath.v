From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Floats Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Determinism.
From PprzTrigRelationSupport Require Import PlainCore PureEval BranchPure PlainBody.
From PidTotalTiltSupport Require Import AttitudeRotate AttitudeTrig.
From StabCbmcAttempt001 Require Import RecheckArithmetic FullMathGuards FullSineMath.
Import ListNotations.
Open Scope Z_scope.
Local Opaque ge E.ge S.prog.
Lemma big_branch :forall ge e m,
 (forall a v,eval_simple_rvalue ge e m a v->branch_rval ge e m a=Some v)/\
 (forall a b ofs bf,eval_simple_lvalue ge e m a b ofs bf->branch_lval ge e m a=Some(b,ofs,bf)).
Proof.
 intros ge e m;apply eval_simple_rvalue_lvalue_ind;intros;cbn[branch_rval branch_lval].
 all:fold(branch_rval ge e m);fold(branch_lval ge e m).
 all:repeat match goal with H:branch_rval _ _ _ _=Some _|-_=>rewrite H end.
 all:repeat match goal with H:branch_lval _ _ _ _=Some _|-_=>rewrite H end.
 all:try solve[rewrite ?dec_eq_true;reflexivity].
 all:try solve[rewrite ?H,?H0,?H1,?H2,?H3,?dec_eq_true;reflexivity].
 - rewrite <-H1,dec_eq_true.
   rewrite(do_deref_loc_complete ge branch_world _ _ _ _ _ branch_world E0 _ H3(possible_trace_nil _));reflexivity.
 - rewrite H1,H3,H2;reflexivity.
Qed.
Lemma zero_mul_left i:Int.mul Int.zero i=Int.zero.
Proof. rewrite Int.mul_commut;apply Int.mul_zero. Qed.
Ltac rotation_guard :=
 cbn[full_binary_math_guard full_unary_math_guard cast_int_int];
 rewrite ?Int.neg_zero,?zero_mul_left,?Int.mul_zero,?Int.add_zero,?Int.add_zero_l;
 repeat match goal with H:(Int.mul ?i ?j = ?kk) |- context[Int.mul ?i ?j]=>rewrite H end;
 rewrite ?Int.neg_repr;
 unfold signed32;rewrite ?Int.signed_zero;
 repeat rewrite Int.signed_repr by(lazymatch goal with |- ((Int.min_signed <= ?zz)%Z /\ (?zz <= Int.max_signed)%Z) => change ((-2147483648 <= zz)%Z /\ (zz <= 2147483647)%Z);lia end);
 lia.
Ltac rotation_math :=
 lazymatch goal with
 | |-full_math_guarded ?gg ?ee ?mm(Ebinop _ _ _ _)=>
   eapply full_math_binop;
   [rotation_math|rotation_math|eapply(proj1(big_branch gg ee mm));simple_rv|eapply(proj1(big_branch gg ee mm));simple_rv|rotation_guard]
 | |-full_math_guarded ?gg ?ee ?mm(Eunop _ _ _)=>
   eapply full_math_unop;
   [rotation_math|eapply(proj1(big_branch gg ee mm));simple_rv|rotation_guard]
 | |-full_math_guarded _ _ _ _=>cbn[full_math_guarded];exact I end.
Theorem original_rotation_rhs_math e m bv bs bc src x y:
 e!S._vect=Some(bv,tptr vty)->e!S._s_psi=Some(bs,tint)->e!S._c_psi=Some(bc,tint)->
 Mem.load Mint64 m bv 0=Some(Vptr src(Ptrofs.repr 8))->
 Mem.load Mint32 m bs 0=Some(Vint Int.zero)->Mem.load Mint32 m bc 0=Some(Vint(Int.repr 16383))->
 Mem.load Mint32 m src 8=Some(Vint(Int.repr x))->Mem.load Mint32 m src 12=Some(Vint(Int.repr y))->
 command_bound x->command_bound y->
 full_math_guarded ge e m(rot_rhs 3)/\full_math_guarded ge e m(rot_rhs 4).
Proof.
 intros EV ES EC PV LS LC LX LY BX BY.
 pose proof(mul_bits x BX)as MX;pose proof(mul_bits y BY)as MY.
 pose proof(product_bound x BX)as PX;pose proof(product_bound y BY)as PY.
 pose proof(bounded_i32 x BX)as IX;pose proof(bounded_i32 y BY)as IY.
 unfold in_i32 in IX,IY;unfold command_bound in BX,BY.
 split;cbn[rot_rhs rot_stmt stmt_nth rotfun S.f_stab_sp_rotate_i fn_body];rotation_math.


Qed.
Theorem full_cos_preparation_math ge local m:
 Mem.load Mint32 m local 0=Some(Vint Int.zero)->
 full_math_guarded ge(angle_env local)m(Ecall cos_rf(Econs cos_arg Enil)tint).
Proof.
 intros LOAD;cbn[full_math_guarded full_math_guarded_list]. split;[exact I|]. split;[|exact I].
 change(full_math_guarded ge(angle_env local)m(Ebinop Oadd read_angle halfpi_expr tint)).
 eapply full_math_binop;[exact I|apply full_halfpi_math|exact(angle_read ge local m Int.zero LOAD)|exact(halfpi_expr_value ge(angle_env local)m)|].
 change(signed32(0+6433));unfold signed32;lia.
Qed.
Print Assumptions original_rotation_rhs_math.
Print Assumptions full_cos_preparation_math.
