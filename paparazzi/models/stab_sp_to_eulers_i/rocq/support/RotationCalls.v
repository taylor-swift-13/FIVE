From Stdlib Require Import Bool List String ZArith.
From compcert Require Import Coqlib Errors Maps Integers AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval Total.
From PprzTrigInitSupport Require Import Control SideEffects.
Import ListNotations.
Local Open Scope string_scope.

Definition int_funty:=Tfunction[tint]tint cc_default.
Definition int_call(fnid argid:ident):expr:=
 Ecall(Evalof(Evar fnid int_funty)int_funty)
 (Econs(Evalof(Evar argid tint)tint)Enil)tint.

Theorem int_call_assignment_prefix_total : forall (ge:Csem.genv)Q f e m k lid lb fnid fb argid ab fd a,
 e!lid=Some(lb,tint) ->e!fnid=None ->e!argid=Some(ab,tint) ->
 Genv.find_symbol ge fnid=Some fb ->Genv.find_funct ge(Vptr fb Ptrofs.zero)=Some(Internal fd) ->
 type_of_fundef(Internal fd)=int_funty ->
 Cexec.do_deref_loc ge Control.quiet tint m ab Ptrofs.zero Full=Some(Control.quiet,E0,Vint a) ->
 (forall l,l=Evar lid tint \/ l=Eloc lb Ptrofs.zero Full tint ->
  total ge Q(Callstate(Internal fd)[Vint a](Kcall f e(fun x=>Eassign l x tint)tint k)m)) ->
 total ge Q(ExprState f(Eassign(Evar lid tint)(int_call fnid argid)tint)k e m).
Proof.
 intros ge Q f e m k lid lb fnid fb argid ab fd a EL EF EA SYM FUN TY ARG END.
 assert(CAST:sem_cast(Vint a)tint tint m=Some(Vint a))by reflexivity.
 assert(FADDR:Cexec.do_deref_loc ge Control.quiet int_funty m fb Ptrofs.zero Full=
 Some(Control.quiet,E0,Vptr fb Ptrofs.zero))by reflexivity.
 let rec dag := cbv beta iota zeta delta[fst snd];
 first[solve[apply END;left;reflexivity]|solve[apply END;right;reflexivity]|
 eapply quiet_successors_total;
 [reflexivity|
 repeat(progress(cbn[int_call int_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof];rewrite ?EL,?EF,?EA,?SYM,?FUN,?TY,?ARG,?FADDR,?CAST,?dec_eq_true));
 repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 intros rule trace next IN;
 repeat(progress(cbn[int_call int_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof]in IN;rewrite ?EL,?EF,?EA,?SYM,?FUN,?TY,?ARG,?FADDR,?CAST,?dec_eq_true in IN));
 cbn in IN;repeat match goal with H:_ \/ _|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.

Definition getter_funty(euty:type):=Tfunction[](tptr euty)cc_default.
Definition getter_wrap(euty:type)(psi:ident)(a:expr):expr:=
 Evalof(Efield(Evalof(Ederef a euty)euty)psi tint)tint.
Definition getter_call(euty:type)(fnid psi:ident):expr:=
 getter_wrap euty psi(Ecall(Evalof(Evar fnid(getter_funty euty))(getter_funty euty))Enil(tptr euty)).

Theorem getter_assignment_prefix_total : forall (ge:Csem.genv)Q f e m k lid lb fnid fb fd euty psi,
 nv euty=true ->e!lid=Some(lb,tint) ->e!fnid=None ->
 Genv.find_symbol ge fnid=Some fb ->Genv.find_funct ge(Vptr fb Ptrofs.zero)=Some(Internal fd) ->
 type_of_fundef(Internal fd)=getter_funty euty ->
 (forall l,l=Evar lid tint \/ l=Eloc lb Ptrofs.zero Full tint ->
 total ge Q(Callstate(Internal fd)[](Kcall f e(fun x=>Eassign l(getter_wrap euty psi x)tint)(tptr euty)k)m)) ->
 total ge Q(ExprState f(Eassign(Evar lid tint)(getter_call euty fnid psi)tint)k e m).
Proof.
 intros ge Q f e m k lid lb fnid fb fd euty psi NV EL EF SYM FUN TY END.
 assert(NVT:type_is_volatile euty=false)by(apply negb_true_iff;exact NV).
 assert(FADDR:Cexec.do_deref_loc ge Control.quiet(getter_funty euty)m fb Ptrofs.zero Full=
 Some(Control.quiet,E0,Vptr fb Ptrofs.zero))by reflexivity.
 let rec dag := cbv beta iota zeta delta[fst snd];
 first[solve[apply END;left;reflexivity]|solve[apply END;right;reflexivity]|
 eapply quiet_successors_total;
 [cbn[getter_call getter_wrap getter_funty quiet_expr quiet_exprlist];unfold PlainCore.nv;cbn[tptr tint type_is_volatile noattr];
  rewrite ?NVT;reflexivity|
 repeat(progress(cbn[getter_call getter_wrap getter_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof];rewrite ?EL,?EF,?SYM,?FUN,?TY,?FADDR,?dec_eq_true));
 repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 intros rule trace next IN;
 repeat(progress(cbn[getter_call getter_wrap getter_funty Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
 Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 Cexec.sem_cast_arguments classify_fun typeof]in IN;rewrite ?EL,?EF,?SYM,?FUN,?TY,?FADDR,?dec_eq_true in IN));
 cbn in IN;repeat match goal with H:_ \/ _|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag]] in dag.
Qed.
Print Assumptions int_call_assignment_prefix_total.
Print Assumptions getter_assignment_prefix_total.
