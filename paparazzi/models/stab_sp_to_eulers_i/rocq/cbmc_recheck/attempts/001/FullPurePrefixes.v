From Stdlib Require Import List ZArith.
From compcert Require Import Values Memory Events Ctypes Csyntax Csem Cstrategy.
From PprzTrigRelationSupport Require Import PlainCore PureEval.
From StabCbmcAttempt001 Require Import FullObservations FullMathGuards FullPureContext.

Lemma full_math_simple_estep ge f a k e m t next:
 simple a=true->full_math_guarded ge e m a->Csem.estep ge(ExprState f a k e m)t next->
 next=Stuckstate \/exists a',next=ExprState f a' k e m /\simple a'=true /\full_math_guarded ge e m a'.
Proof.
 intros SIMPLE MATH STEP.
 destruct(simple_estep ge f a k e m t next SIMPLE STEP)as[BAD|[a'[EQ[TY[SA PV]]]]];[left;exact BAD|].
 right;exists a';split;[exact EQ|];split;[exact SA|].
 inversion STEP;subst.

 - match goal with LR:lred ?GG ?EE ?A ?MM ?A' ?M',HC:Csem.context LV RV ?C|-_=>
   destruct(full_math_lred_context GG EE MM A A' M' RV C HC MATH LR)as[ME MG];
   match goal with EQ0:ExprState _ _ _ _ _=ExprState _ _ _ _ _|-_=>inversion EQ0;subst;exact MG end end.
 - match goal with RR:rred ?GG ?A ?MM ?TT ?A' ?M',HC:Csem.context RV RV ?C|-_=>
   assert(SA0:simple A=true)by(eapply simple_context_hole;eauto);
   destruct(full_math_simple_rred_context GG e MM A A' M' TT RV C HC SA0 MATH RR)as[ME[TE MG]];
   match goal with EQ0:ExprState _ _ _ _ _=ExprState _ _ _ _ _|-_=>inversion EQ0;subst;exact MG end end.
 - match goal with CR:callred ?GG ?A _ _ _ _,HC:Csem.context RV RV ?C|-_=>
   assert(SA0:simple A=true)by(eapply simple_context_hole;eauto);inversion CR;subst;discriminate end.
 - discriminate.
Qed.
Theorem full_math_every_pure_prefix ge f k e m original mf residual:
 simple original=true->full_math_guarded ge e m original->
 expression_prefix ge f k e m original mf residual->mf=m /\full_math_guarded ge e mf residual.
Proof.
 intros SIMPLE MATH PREFIX;revert SIMPLE MATH;induction PREFIX;intros SIMPLE MATH;[auto|].
 destruct(full_math_simple_estep ge f a k e m t(ExprState f a1 k e m1)SIMPLE MATH H)as[BAD|[a'[EQ[SA MG]]]];[discriminate|].
 inversion EQ;subst;apply IHPREFIX;assumption.
Qed.
Print Assumptions full_math_every_pure_prefix.
