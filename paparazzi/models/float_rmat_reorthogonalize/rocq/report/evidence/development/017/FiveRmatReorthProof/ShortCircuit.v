From Stdlib Require Import String List Arith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveStabEulerSupport Require Import EntryControl.
Import ListNotations.
Local Open Scope nat_scope.
Local Open Scope string_scope.

Lemma seqand_context_split : forall from C sub a b ty,
 context from RV C -> C sub=Eseqand a b ty ->
 (from=RV /\ sub=Eseqand a b ty /\ (forall x,C x=x)) \/
 exists D,context from RV D /\ a=D sub /\ (forall x,C x=Eseqand(D x)b ty).
Proof.
 intros from C sub a b ty CT EQ;inversion CT;subst;cbn in EQ;try discriminate EQ.
 - left;auto.
 - inversion EQ;subst;right;exists C0;auto.
Qed.

Lemma seqand_pure_not_stuck : forall ge e m a b ty v,
 simple a=true -> pure_rval ge e m a=Some v -> literal RV a=false ->
 Csem.not_stuck ge e(Eseqand a b ty)m.
Proof.
 intros ge e m a b ty v SA EV NL from C sub CT EQ.
 destruct(seqand_context_split from C sub a b ty CT(eq_sym EQ))as[[K[SAME ID]]|[D[DC[SUB COMP]]]].
 - subst from sub.
   eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqand x b ty);[exact(ctx_seqand RV(fun x=>x)b ty(ctx_top RV))|exact NL|].
   apply simple_immediate;[exact SA|rewrite EV;discriminate].
 - eapply pure_not_stuck;[exact SA|exact EV|exact DC|exact SUB].
Qed.

Theorem pure_seqand_true_total : forall ge Q f e m k a b,
 simple a=true ->pure_rval ge e m a=Some(Vint Int.one) ->typeof a=tint ->
 quiet_expr b=true ->
 total ge Q(ExprState f(Eparen b type_bool tint)k e m) ->
 total ge Q(ExprState f(Eseqand a b tint)k e m).
Proof.
 intros ge Q f e m k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>forall b,simple a=true ->pure_rval ge e m a=Some(Vint Int.one) ->typeof a=tint ->
  quiet_expr b=true ->total ge Q(ExprState f(Eparen b type_bool tint)k e m) ->
  total ge Q(ExprState f(Eseqand a b tint)k e m))).
 intros a IH b SA EV TY QB END.
 destruct(literal RV a)eqn:NL.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst v;cbn[typeof]in TY;subst t.
   eapply quiet_singleton_total with(rule:="red_seqand_true").
   + cbn[quiet_expr];rewrite QB;reflexivity.
   + reflexivity.
   + exact END.
 - apply total_next.
   + assert(OUT:imm_safe ge e RV(Eseqand a b tint)m).
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqand x b tint);[exact(ctx_seqand RV(fun x=>x)b tint(ctx_top RV))|exact NL|].
       apply simple_immediate;[exact SA|rewrite EV;discriminate]. }
     inversion OUT;subst.
     * eexists;eexists;left;eapply step_lred;eauto.
     * eexists;eexists;left;eapply step_rred;eauto.
     * inversion H;subst;exists E0,(Callstate fd args(Kcall f e C ty k)m);left;eapply Csem.step_call with(C:=C);eauto.
   + intros t next[ES|SS];[|inversion SS].
     inversion ES;subst.
     * destruct(seqand_context_split LV C a0 a b tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_lred;eauto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
       inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
       -- unfold ltof;eapply simple_estep_rank;eauto.
       -- exact SS.
       -- rewrite <-PP;exact EV.
       -- rewrite TT;exact TY.
       -- exact QB.
       -- exact END.
     * destruct(seqand_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6;subst;discriminate NL.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
          { rewrite SUB;eapply step_rred;eauto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
          inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
          ++ unfold ltof;eapply simple_estep_rank;eauto.
          ++ exact SS.
          ++ rewrite <-PP;exact EV.
          ++ rewrite TT;exact TY.
          ++ exact QB.
          ++ exact END.
     * destruct(seqand_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA]).
          inversion H6;subst;discriminate.
     * exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end.
       eapply(seqand_pure_not_stuck ge e m a b tint(Vint Int.one)SA EV NL);[exact H6|symmetry;exact H0].
Qed.
Print Assumptions pure_seqand_true_total.


Theorem pure_seqand_false_total : forall ge Q f e m k a b,
 simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
 quiet_expr b=true ->
 total ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m) ->
 total ge Q(ExprState f(Eseqand a b tint)k e m).
Proof.
 intros ge Q f e m k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>forall b,simple a=true ->pure_rval ge e m a=Some(Vint Int.zero) ->typeof a=tint ->
  quiet_expr b=true ->total ge Q(ExprState f(Eval(Vint Int.zero)tint)k e m) ->
  total ge Q(ExprState f(Eseqand a b tint)k e m))).
 intros a IH b SA EV TY QB END.
 destruct(literal RV a)eqn:NL.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst v;cbn[typeof]in TY;subst t.
   eapply quiet_singleton_total with(rule:="red_seqand_false").
   + cbn[quiet_expr];rewrite QB;reflexivity.
   + reflexivity.
   + exact END.
 - apply total_next.
   + assert(OUT:imm_safe ge e RV(Eseqand a b tint)m).
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqand x b tint);[exact(ctx_seqand RV(fun x=>x)b tint(ctx_top RV))|exact NL|].
       apply simple_immediate;[exact SA|rewrite EV;discriminate]. }
     inversion OUT;subst.
     * eexists;eexists;left;eapply step_lred;eauto.
     * eexists;eexists;left;eapply step_rred;eauto.
     * inversion H;subst;exists E0,(Callstate fd args(Kcall f e C ty k)m);left;eapply Csem.step_call with(C:=C);eauto.
   + intros t next[ES|SS];[|inversion SS].
     inversion ES;subst.
     * destruct(seqand_context_split LV C a0 a b tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_lred;eauto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
       inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
       -- unfold ltof;eapply simple_estep_rank;eauto.
       -- exact SS.
       -- rewrite <-PP;exact EV.
       -- rewrite TT;exact TY.
       -- exact QB.
       -- exact END.
     * destruct(seqand_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6;subst;discriminate NL.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
          { rewrite SUB;eapply step_rred;eauto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
          inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
          ++ unfold ltof;eapply simple_estep_rank;eauto.
          ++ exact SS.
          ++ rewrite <-PP;exact EV.
          ++ rewrite TT;exact TY.
          ++ exact QB.
          ++ exact END.
     * destruct(seqand_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA]).
          inversion H6;subst;discriminate.
     * exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end.
       eapply(seqand_pure_not_stuck ge e m a b tint(Vint Int.zero)SA EV NL);[exact H6|symmetry;exact H0].
Qed.
Print Assumptions pure_seqand_false_total.


Theorem pure_paren_one_total : forall ge Q f e m k a,
 simple a=true ->pure_rval ge e m a=Some(Vint Int.one) ->typeof a=tint ->
 total ge Q(ExprState f(Eval(Vint Int.one)tint)k e m) ->
 total ge Q(ExprState f(Eparen a type_bool tint)k e m).
Proof.
 intros ge Q f e m k.
 apply(well_founded_induction(well_founded_ltof _ expr_rank)
  (fun a=>simple a=true ->pure_rval ge e m a=Some(Vint Int.one) ->typeof a=tint ->
  total ge Q(ExprState f(Eval(Vint Int.one)tint)k e m) ->
  total ge Q(ExprState f(Eparen a type_bool tint)k e m))).
 intros a IH SA EV TY END.
 destruct(literal RV a)eqn:NL.
 - destruct(literal_r_inv _ NL)as[v[t EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst v;cbn[typeof]in TY;subst t.
   eapply quiet_singleton_total with(rule:="red_paren").
   + reflexivity.
   + reflexivity.
   + exact END.
 - apply total_next.
   + assert(OUT:imm_safe ge e RV(Eparen a type_bool tint)m).
     { eapply lift_immediate with(from:=RV)(C:=fun x=>Eparen x type_bool tint);[constructor;constructor|exact NL|].
       apply simple_immediate;[exact SA|rewrite EV;discriminate]. }
     inversion OUT;subst.
     * eexists;eexists;left;eapply step_lred;eauto.
     * eexists;eexists;left;eapply step_rred;eauto.
     * inversion H;subst;exists E0,(Callstate fd args(Kcall f e C ty k)m);left;eapply Csem.step_call with(C:=C);eauto.
   + intros t next[ES|SS];[|inversion SS].
     inversion ES;subst.
     * destruct(paren_context_split LV C a0 a type_bool tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
       assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_lred;eauto. }
       destruct(simple_estep ge f a k e m E0(ExprState f(D a')k e m')SA INNER)
        as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
       inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
       -- unfold ltof;eapply simple_estep_rank;eauto.
       -- exact SS.
       -- rewrite <-PP;exact EV.
       -- rewrite TT;exact TY.
       -- exact END.
     * destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6;subst;discriminate NL.
       -- assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
          { rewrite SUB;eapply step_rred;eauto. }
          destruct(simple_estep ge f a k e m t(ExprState f(D a')k e m')SA INNER)
           as[BAD|[aa[STATE[TT[SS PP]]]]];[discriminate|].
          inversion STATE;subst aa m';rewrite(COMP a');eapply IH.
          ++ unfold ltof;eapply simple_estep_rank;eauto.
          ++ exact SS.
          ++ rewrite <-PP;exact EV.
          ++ rewrite TT;exact TY.
          ++ exact END.
     * destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
       -- subst a0;inversion H6.
       -- assert(SUBS:simple a0=true)by(eapply simple_context_hole;[exact DC|rewrite <-SUB;exact SA]).
          inversion H6;subst;discriminate.
     * exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N end.
       eapply(paren_pure_not_stuck ge e m a type_bool tint(Vint Int.one)SA EV NL);[exact H6|symmetry;exact H0].
Qed.
Print Assumptions pure_paren_one_total.
