From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control SideEffects.
Import ListNotations.
Local Open Scope nat_scope.

Inductive TrueTree(ge:genv)(e:env)(m:mem):expr->Prop:=
| tree_pure : forall a,simple a=true->typeof a=tint->pure_rval ge e m a=Some(Vint Int.one)->TrueTree ge e m a
| tree_and : forall a b,TrueTree ge e m a->TrueTree ge e m b->TrueTree ge e m(Eseqand a b tint)
| tree_paren : forall a,TrueTree ge e m a->TrueTree ge e m(Eparen a type_bool tint).
Fixpoint bool_rank(a:expr):nat:=match a with
|Eseqand a b _=>2+bool_rank a+bool_rank b
|Eparen a _ _=>1+bool_rank a
|_=>expr_rank a end.
Lemma simple_bool_rank a:simple a=true->bool_rank a=expr_rank a.
Proof.
 induction a;cbn[simple bool_rank expr_rank];intros S;try reflexivity;try discriminate.
Qed.
Lemma true_tree_type ge e m a:TrueTree ge e m a->typeof a=tint.
Proof. intros T;inversion T;subst;auto. Qed.
Lemma true_tree_value ge e m v ty:TrueTree ge e m(Eval v ty)->v=Vint Int.one /\ty=tint.
Proof. intros T;inversion T;subst;cbn[pure_rval typeof]in *;split;congruence. Qed.
Lemma seqand_context_split : forall from C sub a b ty,
 context from RV C -> C sub=Eseqand a b ty ->
 (from=RV /\sub=Eseqand a b ty /\(forall x,C x=x)) \/
 exists D,context from RV D /\a=D sub /\(forall x,C x=Eseqand(D x)b ty).
Proof.
 intros from C sub a b ty CT EQ;inversion CT;subst;cbn in EQ;try discriminate EQ.
 - left;auto.
 - inversion EQ;subst;right;exists C0;auto.
Qed.
Lemma paren_context_split : forall from C sub a ty1 ty2,
 context from RV C -> C sub=Eparen a ty1 ty2 ->
 (from=RV /\sub=Eparen a ty1 ty2 /\(forall x,C x=x)) \/
 exists D,context from RV D /\a=D sub /\(forall x,C x=Eparen(D x)ty1 ty2).
Proof.
 intros from C sub a ty1 ty2 CT EQ;inversion CT;subst;cbn in EQ;try discriminate EQ.
 - left;auto.
 - inversion EQ;subst;right;exists C0;auto.
Qed.
Lemma true_tree_immediate ge e m a:TrueTree ge e m a->Csem.imm_safe ge e RV a m.
Proof.
 intros T;induction T as[a SA TY VAL|a b TA IA TB IB|a TA IA].
 - apply simple_immediate;[exact SA|rewrite VAL;discriminate].
 - destruct(literal RV a)eqn:NL.
   + destruct(literal_r_inv _ NL)as[v[ty EQ]];subst a.
     destruct(true_tree_value _ _ _ _ _ TA)as[V TY];subst v ty.
     eapply imm_safe_rred with(C:=fun x=>x);[|constructor].
     eapply red_seqand_true;reflexivity.
   + eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqand x b tint);[constructor;constructor|exact NL|exact IA].
 - destruct(literal RV a)eqn:NL.
   + destruct(literal_r_inv _ NL)as[v[ty EQ]];subst a.
     destruct(true_tree_value _ _ _ _ _ TA)as[V TY];subst v ty.
     eapply imm_safe_rred with(C:=fun x=>x);[|constructor].
     eapply red_paren;reflexivity.
   + eapply lift_immediate with(from:=RV)(C:=fun x=>Eparen x type_bool tint);[constructor;constructor|exact NL|exact IA].
Qed.
Lemma true_tree_not_stuck ge e m a:TrueTree ge e m a->Csem.not_stuck ge e a m.
Proof.
 intros T;induction T as[a SA TY VAL|a b TA IA TB IB|a TA IA];intros from C sub CT EQ.
 - eapply pure_not_stuck;eauto.
 - destruct(seqand_context_split from C sub a b tint CT(eq_sym EQ))as[[K[SAME ID]]|[D[DC[SUB COMP]]]].
   + subst from sub;apply true_tree_immediate;constructor;assumption.
   + eapply IA;[exact DC|exact SUB].
 - destruct(paren_context_split from C sub a type_bool tint CT(eq_sym EQ))as[[K[SAME ID]]|[D[DC[SUB COMP]]]].
   + subst from sub;apply true_tree_immediate;constructor;assumption.
   + eapply IA;[exact DC|exact SUB].
Qed.

Lemma true_tree_estep ge e m a:TrueTree ge e m a->forall f k t next,
 Csem.estep ge(ExprState f a k e m)t next ->
 exists a',next=ExprState f a' k e m /\TrueTree ge e m a' /\bool_rank a'<bool_rank a.
Proof.
 intros T;induction T as[a SA TY VAL|a b TA IA TB IB|a TA IA];intros f k t next ES.
 - destruct(simple_estep ge f a k e m t next SA ES)as[BAD|[a'[EQ[TYPE[SIMPLE PURE]]]]].
   + exfalso;eapply simple_estep_not_stuck;[exact SA|exact VAL|exact ES|exact BAD].
   + exists a';split;[exact EQ|]. split.
     * constructor;auto;[rewrite TYPE;exact TY|rewrite <-PURE;exact VAL].
     * rewrite(simple_bool_rank a' SIMPLE),(simple_bool_rank a SA).
       eapply simple_estep_rank;[exact SA|rewrite <-EQ;exact ES].
 - inversion ES;subst.
   + destruct(seqand_context_split LV C a0 a b tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
     assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
     { rewrite SUB;eapply step_lred;eauto. }
     destruct(IA f k E0 _ INNER)as[aa[STATE[TT RK]]];inversion STATE;subst aa m'.
     exists(Eseqand(D a')b tint);rewrite(COMP a');split;[reflexivity|]. split;[apply tree_and;assumption|].
     rewrite H0;change(2+bool_rank(D a')+bool_rank b<2+bool_rank a+bool_rank b);lia.
   + destruct(seqand_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6;subst.
       -- destruct(true_tree_value _ _ _ _ _ TA)as[V TY];subst v1 ty1.
          exists(Eparen b type_bool tint);rewrite ID;split;[reflexivity|]. split;[apply tree_paren;assumption|rewrite ?H0;cbn[bool_rank];lia].
       -- destruct(true_tree_value _ _ _ _ _ TA)as[V TY];subst v1 ty1;discriminate.
     * assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_rred;eauto. }
       destruct(IA f k t _ INNER)as[aa[STATE[TT RK]]];inversion STATE;subst aa m'.
       exists(Eseqand(D a')b tint);rewrite(COMP a');split;[reflexivity|]. split;[apply tree_and;assumption|].
     rewrite H0;change(2+bool_rank(D a')+bool_rank b<2+bool_rank a+bool_rank b);lia.
   + destruct(seqand_context_split RV C a0 a b tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6.
     * assert(INNER:Csem.estep ge(ExprState f a k e m)E0(Callstate fd vargs(Kcall f e D ty k)m)).
       { rewrite SUB;eapply Csem.step_call;eauto. }
       destruct(IA f k E0 _ INNER)as[aa[STATE REST]];discriminate STATE.
   + exfalso;apply H7;eapply(true_tree_not_stuck ge e m(Eseqand a b tint));[apply tree_and;assumption|exact H6|symmetry;exact H0].
 - inversion ES;subst.
   + destruct(paren_context_split LV C a0 a type_bool tint H7 H0)as[[BAD _]|[D[DC[SUB COMP]]]];[discriminate|].
     assert(INNER:Csem.estep ge(ExprState f a k e m)E0(ExprState f(D a')k e m')).
     { rewrite SUB;eapply step_lred;eauto. }
     destruct(IA f k E0 _ INNER)as[aa[STATE[TT RK]]];inversion STATE;subst aa m'.
     exists(Eparen(D a')type_bool tint);rewrite(COMP a');split;[reflexivity|]. split;[apply tree_paren;assumption|rewrite ?H0;cbn[bool_rank];lia].
   + destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6;subst.
       destruct(true_tree_value _ _ _ _ _ TA)as[V TY];subst v1 ty1.
       match goal with H:sem_cast(Vint Int.one)tint type_bool ?mm=Some ?v|-_=>change(Some(Vint Int.one)=Some v)in H;inversion H;subst end.
       exists(Eval(Vint Int.one)tint);rewrite ID;split;[reflexivity|]. split;[constructor;reflexivity|rewrite ?H0;cbn[bool_rank];lia].
     * assert(INNER:Csem.estep ge(ExprState f a k e m)t(ExprState f(D a')k e m')).
       { rewrite SUB;eapply step_rred;eauto. }
       destruct(IA f k t _ INNER)as[aa[STATE[TT RK]]];inversion STATE;subst aa m'.
       exists(Eparen(D a')type_bool tint);rewrite(COMP a');split;[reflexivity|]. split;[apply tree_paren;assumption|rewrite ?H0;cbn[bool_rank];lia].
   + destruct(paren_context_split RV C a0 a type_bool tint H7 H0)as[[_[SAME ID]]|[D[DC[SUB COMP]]]].
     * subst a0;inversion H6.
     * assert(INNER:Csem.estep ge(ExprState f a k e m)E0(Callstate fd vargs(Kcall f e D ty k)m)).
       { rewrite SUB;eapply Csem.step_call;eauto. }
       destruct(IA f k E0 _ INNER)as[aa[STATE REST]];discriminate STATE.
   + exfalso;apply H7;eapply(true_tree_not_stuck ge e m(Eparen a type_bool tint));[apply tree_paren;assumption|exact H6|symmetry;exact H0].
Qed.

Theorem true_tree_total :forall ge Q f e m k a,TrueTree ge e m a ->
 total ge Q(ExprState f(Eval(Vint Int.one)tint)k e m)->total ge Q(ExprState f a k e m).
Proof.
 intros ge Q f e m k.
 apply(well_founded_induction(well_founded_ltof _ bool_rank)
  (fun a=>TrueTree ge e m a->total ge Q(ExprState f(Eval(Vint Int.one)tint)k e m)->total ge Q(ExprState f a k e m))).
 intros a IH TREE END;destruct(literal RV a)eqn:NL.
 - destruct(literal_r_inv _ NL)as[v[ty EQ]];subst a.
   destruct(true_tree_value _ _ _ _ _ TREE)as[V TY];subst;exact END.
 - apply total_next.
   + pose proof(true_tree_immediate _ _ _ _ TREE)as IM;inversion IM;subst;try(solve[discriminate NL]).
     * eexists;eexists;left;eapply step_lred;eauto.
     * eexists;eexists;left;eapply step_rred;eauto.
     * eexists;eexists;left;eapply Csem.step_call;eauto.
   + intros t next[ES|SS];[|inversion SS;subst;discriminate NL].
     destruct(true_tree_estep _ _ _ _ TREE f k t next ES)as[a'[EQ[TT RK]]];subst next.
     eapply IH;[exact RK|exact TT|exact END].
Qed.
Print Assumptions true_tree_total.
