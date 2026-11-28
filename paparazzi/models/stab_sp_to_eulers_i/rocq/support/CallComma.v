From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Axioms Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From StabWarmSupport Require Import CallPrefix.
Import ListNotations.
Local Open Scope nat_scope.

Lemma comma_context_split : forall from C sub a b ty,
 context from RV C -> C sub=Ecomma a b ty ->
 (from=RV /\ sub=Ecomma a b ty /\ (forall x,C x=x)) \/
 exists D,context from RV D /\ a=D sub /\ (forall x,C x=Ecomma(D x)b ty).
Proof.
 intros from C sub a b ty CT EQ.
 inversion CT;subst;cbn in EQ;try discriminate EQ.
 - left;auto.
 - inversion EQ;subst. right;exists C0;auto.
Qed.

Lemma comma_call_not_stuck : forall ge e m a b ty fd vs ret,
 pure_call ge e m a fd vs ret -> Csem.not_stuck ge e(Ecomma a b ty)m.
Proof.
 intros ge e m a b ty fd vs ret PC from C sub CT EQ.
 destruct(comma_context_split from C sub a b ty CT(eq_sym EQ))as[[K[SAME ID]]|[D[DC[SUB COMP]]]].
 - subst from sub.
   pose proof(call_immediate _ _ _ _ _ _ _ PC)as IM.
   eapply lift_immediate with(from:=RV)(C:=fun x=>Ecomma x b ty);[constructor;constructor| |exact IM].
   destruct PC as[rf[args[vf[vals[SH _]]]]];subst a;reflexivity.
 - eapply pure_call_not_stuck;[exact PC|exact DC|exact SUB].
Qed.

Theorem pure_call_comma_total : forall ge Q f e m k a b ty fd vs ret,
 pure_call ge e m a fd vs ret ->
 total ge Q(Callstate fd vs(Kcall f e(fun x=>Ecomma x b ty)ret k)m) ->
 total ge Q(ExprState f(Ecomma a b ty)k e m).
Proof.
 intros ge Q f e m k.
 apply(well_founded_induction(well_founded_ltof _ call_rank)
  (fun a=>forall b ty fd vs ret,pure_call ge e m a fd vs ret ->
   total ge Q(Callstate fd vs(Kcall f e(fun x=>Ecomma x b ty)ret k)m) ->
   total ge Q(ExprState f(Ecomma a b ty)k e m))).
 intros a IH b ty fd vs ret PC END.
 apply total_next.
 - assert(OUT:imm_safe ge e RV(Ecomma a b ty)m).
   { eapply lift_immediate with(from:=RV)(C:=fun x=>Ecomma x b ty);[constructor;constructor| |apply(call_immediate _ _ _ _ _ _ _ PC)].
     destruct PC as[rf[args[vf[vals[SH _]]]]];subst a;reflexivity. }
   inversion OUT;subst.
   + eexists;eexists;left;eapply step_lred;eauto.
   + eexists;eexists;left;eapply step_rred;eauto.
   + inversion H;subst;exists E0,(Callstate fd0 args(Kcall f e C ty0 k)m);left;eapply Csem.step_call with(C:=C);eauto.
 - intros t next[ES|SS];[|inversion SS].
   inversion ES;subst.
   + destruct(comma_context_split LV C a0 a b ty H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
     rewrite SUB in PC.
     destruct(call_lred ge e m LV D a0 a' m' fd vs ret DC eq_refl H6 PC)as[MM[PC' RK]].
     subst m';rewrite(COMP a');eapply IH;[unfold ltof;rewrite SUB;exact RK|exact PC'|exact END].
   + destruct(comma_context_split RV C a0 a b ty H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6;subst;destruct PC as[rf[args[vf[vals[SH _]]]]];discriminate.
     * rewrite SUB in PC.
       destruct(call_rred ge e m D a0 a' m' t fd vs ret DC H6 PC)as[MM[PC' RK]].
       subst m';rewrite(COMP a');eapply IH;[unfold ltof;rewrite SUB;exact RK|exact PC'|exact END].
   + destruct(comma_context_split RV C a0 a b ty H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6.
     * rewrite SUB in PC.
       destruct(call_callred ge e m D a0 _ _ _ fd vs ret DC H6 PC)as[FD[VS[TY ID]]];subst.
       assert(C=(fun x=>Ecomma x b ty)).
       { apply functional_extensionality;intro x;rewrite(COMP x),(ID x);reflexivity. }
       subst C;exact END.
   + exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N;eapply comma_call_not_stuck;eauto end.
Qed.
Print Assumptions pure_call_comma_total.
