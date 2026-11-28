From Stdlib Require Import List ZArith Reals Lia Lra.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FiveLowpassSupport Require Import Expressions.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract Expressions.
From FiveMatrixInplaceSupport Require Import Contract Memory MathGuards Expressions.
Import ListNotations.
Local Open Scope Z_scope.
Lemma guard_binop:forall ge e m op a b ty x y,fp_math_guarded ge e m a->fp_math_guarded ge e m b->pure_rval ge e m a=Some x->pure_rval ge e m b=Some y->fp_binary_math_guard op x y->fp_math_guarded ge e m(Ebinop op a b ty).
Proof. intros ge e m op a b ty x y GA GB A B G;split;[exact GA|];split;[exact GB|];intros v w V W;rewrite A in V;rewrite B in W;inversion V;inversion W;subst;exact G. Qed.
Lemma guard_unop:forall ge e m op a ty x,fp_math_guarded ge e m a->pure_rval ge e m a=Some x->fp_unary_math_guard op x->fp_math_guarded ge e m(Eunop op a ty).
Proof. intros ge e m op a ty x GA A G;split;[exact GA|];intros v V;rewrite A in V;inversion V;subst;exact G. Qed.
Lemma location_guard:forall e m id bp b p i,e!id=Some(bp,tptr tfloat)->Mem.load Mptr m bp 0=Some(Vptr b p)->fp_math_guarded Execution.ge e m(Loc id i).
Proof. intros e m id bp b p i E L;unfold Loc;cbn[fp_math_guarded];split;[exact I|];split;[exact I|].
 intros v w V W;assert(P:pure_rval Execution.ge e m(Ptr id)=Some(Vptr b p))by(unfold Ptr;eapply pointer_variable;eauto);rewrite P in V;inversion V;subst;exact I. Qed.
Lemma matrix_guard:forall e m bp b p i,e!Source._mat_in=Some(bp,tptr tfloat)->Mem.load Mptr m bp 0=Some(Vptr b p)->fp_math_guarded Execution.ge e m(Mat i).
Proof. intros;unfold Mat;eapply location_guard;eauto. Qed.
Lemma output_finite:forall alias i,0<=i<4->finite32(output alias i).
Proof. intros alias i I;assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];destruct alias;vm_compute;reflexivity. Qed.
Lemma neg_snapshot_finite:forall alias k i,(k<4)%nat->0<=i<4->finite32(Float32.neg(snapshot alias k i)).
Proof. intros alias k i K I;assert(k=0%nat\/k=1%nat\/k=2%nat\/k=3%nat)by lia;assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];destruct H0 as[-> | [-> | [-> | ->]]];destruct alias;vm_compute;reflexivity. Qed.
Lemma d_nonzero:(real32 d<>0)%R.
Proof. unfold real32,d,F;vm_compute;lra. Qed.
Lemma determinant_guard:forall e m bp b p,e!Source._mat_in=Some(bp,tptr tfloat)->Mem.load Mptr m bp 0=Some(Vptr b p)->Reads m b p 4 input->fp_math_guarded Execution.ge e m DetExpr.
Proof. intros e m bp b p E L RD.
 assert(GM:forall i,fp_math_guarded Execution.ge e m(Mat i))by(intros;eapply matrix_guard;eauto).
 assert(MV:forall i,0<=i<4->pure_rval Execution.ge e m(Mat i)=Some(Vsingle(input i)))by(intros;eapply matrix_value;eauto).
 unfold DetExpr;eapply guard_binop with(x:=Vsingle(Float32.mul(input 0)(input 3)))(y:=Vsingle(Float32.mul(input 1)(input 2))).
 - eapply guard_binop;[apply GM|apply GM|apply MV;lia|apply MV;lia|vm_compute;reflexivity].
 - eapply guard_binop;[apply GM|apply GM|apply MV;lia|apply MV;lia|vm_compute;reflexivity].
 - eapply rval_mul;[reflexivity|reflexivity|apply MV;lia|apply MV;lia].
 - eapply rval_mul;[reflexivity|reflexivity|apply MV;lia|apply MV;lia].
 - vm_compute;reflexivity. Qed.
Lemma determinant_assign_guard:forall e m bp bd b p,e!Source._mat_in=Some(bp,tptr tfloat)->Mem.load Mptr m bp 0=Some(Vptr b p)->Reads m b p 4 input->atomic_math_guarded Execution.ge e m DetAssign.
Proof. intros;split;[|exact I];unfold DetAssign;split;[exact I|eapply determinant_guard;eauto]. Qed.
Lemma output_expr_guard:forall alias k e m bp bd b p,e!Source._mat_in=Some(bp,tptr tfloat)->e!Source._det=Some(bd,tfloat)->Mem.load Mptr m bp 0=Some(Vptr b p)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->Reads m b p 4(snapshot alias k)->(k<4)%nat->fp_math_guarded Execution.ge e m(OutExpr(Z.of_nat k)).
Proof. intros alias k e m bp bd b p EI ED LI LD RD K.
 assert(GM:forall i,fp_math_guarded Execution.ge e m(Mat i))by(intros;eapply matrix_guard;eauto).
 assert(MV:forall i,0<=i<4->pure_rval Execution.ge e m(Mat i)=Some(Vsingle(snapshot alias k i)))by(intros;eapply matrix_value;eauto).
 assert(NG:forall i,0<=i<4->fp_math_guarded Execution.ge e m(Eunop Oneg(Mat i)tfloat)).
 { intros i I;eapply guard_unop;[apply GM|apply MV;exact I|eapply neg_snapshot_finite;eauto]. }
 assert(NV:forall i,0<=i<4->pure_rval Execution.ge e m(Eunop Oneg(Mat i)tfloat)=Some(Vsingle(Float32.neg(snapshot alias k i)))).
 { intros i I;eapply rval_neg;[reflexivity|apply MV;exact I]. }
 assert(DV:pure_rval Execution.ge e m Dvar=Some(Vsingle d))by(unfold Dvar;eapply float_variable;eauto).
 assert(DG:fp_math_guarded Execution.ge e m Dvar)by exact I.
 assert(C:k=0%nat\/k=1%nat\/k=2%nat\/k=3%nat)by lia;destruct C as[-> | [-> | [-> | ->]]];cbn[OutExpr].
 all:eapply guard_binop;[first[apply GM|apply NG;lia]|exact DG|first[apply MV;lia|apply NV;lia]|exact DV|].
 all:split;[destruct alias;vm_compute;reflexivity|exact d_nonzero]. Qed.
Lemma output_assign_guard:forall alias k e m bpo bpi bd bo bi po pi,e!Source._inv_out=Some(bpo,tptr tfloat)->e!Source._mat_in=Some(bpi,tptr tfloat)->e!Source._det=Some(bd,tfloat)->Mem.load Mptr m bpo 0=Some(Vptr bo po)->Mem.load Mptr m bpi 0=Some(Vptr bi pi)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->Reads m bi pi 4(snapshot alias k)->(k<4)%nat->atomic_math_guarded Execution.ge e m(OutAssign(Z.of_nat k)).
Proof. intros alias k e m bpo bpi bd bo bi po pi EO EI ED LO LI LD RD K;split;[|exact I];unfold OutAssign;split;[eapply location_guard;eauto|eapply output_expr_guard;eauto]. Qed.
