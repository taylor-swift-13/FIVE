From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveRmatReorthProof Require Import Memory Matrix Locals Cells State Init Expressions Calls Plans.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveRmatReorth.Source.
Module QE:=FiveRmatReorth.Execution.
Ltac solve_formula :=
 repeat first[
 solve[apply form_key with(k:=(QS.__err,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._s,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r0,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r0,1%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r0,2%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r1,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r1,1%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r1,2%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r0_t,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r0_t,1%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r0_t,2%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r1_t,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r1_t,1%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r1_t,2%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r2_t,0%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r2_t,1%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_key with(k:=(QS._r2_t,2%nat));[vm_compute;auto 30|cbn;auto 60]] |
 solve[apply form_matrix with(i:=0%nat);lia] |
 solve[apply form_matrix with(i:=1%nat);lia] |
 solve[apply form_matrix with(i:=2%nat);lia] |
 solve[apply form_matrix with(i:=3%nat);lia] |
 solve[apply form_matrix with(i:=4%nat);lia] |
 solve[apply form_matrix with(i:=5%nat);lia] |
 solve[apply form_matrix with(i:=6%nat);lia] |
 solve[apply form_matrix with(i:=7%nat);lia] |
 solve[apply form_matrix with(i:=8%nat);lia] |
 eapply form_bin;[cbn;tauto| |]].
Ltac solve_rhs:=first[apply rhs_float;solve_formula|apply rhs_negative_scale;solve_formula].
Lemma source_program:Program[](fn_body QS.f_float_rmat_reorthogonalize).
Proof.
 cbn[fn_body QS.f_float_rmat_reorthogonalize].
eapply pr_seq with(mid:=[(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r0,0%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r0,1%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r0,2%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r1,0%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r1,1%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r1,2%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS.__err,0%nat))(ty:=tdouble);[vm_compute;auto 30|solve_rhs].
}
{
eapply pr_seq with(mid:=[(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_seq with(mid:=[(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r0_t,0%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pl_seq with(mid:=[(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r0_t,1%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pl_local with(k:=(QS._r0_t,2%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
}
}
{
eapply pr_seq with(mid:=[(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_seq with(mid:=[(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r1_t,0%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pl_seq with(mid:=[(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r1_t,1%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pl_local with(k:=(QS._r1_t,2%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
}
}
{
eapply pr_seq with(mid:=[(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_seq with(mid:=[(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r2_t,0%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pl_seq with(mid:=[(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_local with(k:=(QS._r2_t,1%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
{
eapply pl_local with(k:=(QS._r2_t,2%nat))(ty:=tfloat);[vm_compute;auto 30|solve_rhs].
}
}
}
{
eapply pr_seq with(mid:=[(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
apply pl_call;solve_formula.
}
{
eapply pr_seq with(mid:=[(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_seq with(mid:=[(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_matrix with(i:=0%nat)(ty:=tfloat);[lia|solve_rhs].
}
{
eapply pl_seq with(mid:=[(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_matrix with(i:=1%nat)(ty:=tfloat);[lia|solve_rhs].
}
{
eapply pl_matrix with(i:=2%nat)(ty:=tfloat);[lia|solve_rhs].
}
}
}
{
eapply pr_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
apply pl_call;solve_formula.
}
{
eapply pr_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_matrix with(i:=3%nat)(ty:=tfloat);[lia|solve_rhs].
}
{
eapply pl_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_matrix with(i:=4%nat)(ty:=tfloat);[lia|solve_rhs].
}
{
eapply pl_matrix with(i:=5%nat)(ty:=tfloat);[lia|solve_rhs].
}
}
}
{
eapply pr_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
apply pl_call;solve_formula.
}
{
eapply pr_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_matrix with(i:=6%nat)(ty:=tfloat);[lia|solve_rhs].
}
{
eapply pl_seq with(mid:=[(QS._s,0%nat);(QS._s,0%nat);(QS._s,0%nat);(QS._r2_t,2%nat);(QS._r2_t,1%nat);(QS._r2_t,0%nat);(QS._r1_t,2%nat);(QS._r1_t,1%nat);(QS._r1_t,0%nat);(QS._r0_t,2%nat);(QS._r0_t,1%nat);(QS._r0_t,0%nat);(QS.__err,0%nat);(QS._r1,2%nat);(QS._r1,1%nat);(QS._r1,0%nat);(QS._r0,2%nat);(QS._r0,1%nat);(QS._r0,0%nat)]).
{
eapply pl_matrix with(i:=7%nat)(ty:=tfloat);[lia|solve_rhs].
}
{
eapply pl_matrix with(i:=8%nat)(ty:=tfloat);[lia|solve_rhs].
}
}
}
{
apply pr_return with(k:=(QS.__err,0%nat));[vm_compute;auto 30|cbn;auto 60].
}
}
}
}
}
}
}
}
}
}
}
}
}
}
}
}
Qed.
Theorem entry_total:forall original mb mp,
 MMemory original mb mp->
 (forall i,(i<9)->Mem.valid_access original Mfloat32 mb(offset mp i)Writable)->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr mb mp]original).
Proof.
 intros original mb mp MM WRITE.
 destruct(initialize original mb mp MM WRITE)as[e[ma[m[bp[AL[BIND L]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - eapply program_total;[exact source_program|exact L].
Qed.
Print Assumptions entry_total.
