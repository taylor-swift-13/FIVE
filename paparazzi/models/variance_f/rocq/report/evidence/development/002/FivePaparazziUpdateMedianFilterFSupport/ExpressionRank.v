From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Csyntax Csem.

(** A syntax measure for every original C expression constructor. Head
    expansions of postincrement and compound assignment have extra weight.
    It does not constrain values, memory, floating-point classes or order. *)
Fixpoint expression_rank (a:expr) : nat :=
 match a with
 | Eval _ _ | Eloc _ _ _ _ => 0
 | Evar _ _ | Esizeof _ _ | Ealignof _ _ => 1
 | Efield a _ _ | Evalof a _ | Ederef a _ | Eaddrof a _
 | Eunop _ a _ | Ecast a _ | Eparen a _ _ => 1+expression_rank a
 | Ebinop _ a b _ | Eassign a b _ | Ecomma a b _ =>
     1+expression_rank a+expression_rank b
 | Eseqand a b _ | Eseqor a b _ => 2+expression_rank a+expression_rank b
 | Econdition a b c _ => 2+expression_rank a+expression_rank b+expression_rank c
 | Eassignop _ a b _ _ => 3+expression_rank a+expression_rank b
 | Epostincr _ a _ => 4+expression_rank a
 | Ecall a al _ => 1+expression_rank a+argument_rank al
 | Ebuiltin _ _ al _ => 1+argument_rank al
 end
with argument_rank (al:exprlist) : nat :=
 match al with Enil=>0 | Econs a al=>expression_rank a+argument_rank al end.

Lemma lred_rank : forall ge e a m a' m',
 lred ge e a m a' m' -> expression_rank a' < expression_rank a.
Proof. intros; inversion H; subst; simpl; lia. Qed.
Lemma rred_rank : forall ge a m t a' m',
 rred ge a m t a' m' -> expression_rank a' < expression_rank a.
Proof. intros; inversion H; subst; simpl; try lia. destruct b; simpl; lia. Qed.

Scheme context_mut := Induction for context Sort Prop
with contextlist_mut := Induction for contextlist Sort Prop.
Combined Scheme contexts_mut from context_mut, contextlist_mut.

Lemma context_rank_pair :
 (forall from to C, context from to C -> forall a b,
    expression_rank b < expression_rank a ->
    expression_rank(C b) < expression_rank(C a)) /\
 (forall from C, contextlist from C -> forall a b,
    expression_rank b < expression_rank a ->
    argument_rank(C b) < argument_rank(C a)).
Proof. apply contexts_mut; simpl; intros; try lia;
 match goal with IH:forall a b, _ |- _=>specialize(IH a b ltac:(assumption));lia end.
Qed.
Lemma context_rank : forall from to C, context from to C -> forall a b,
 expression_rank b < expression_rank a ->
 expression_rank(C b) < expression_rank(C a).
Proof. exact(proj1 context_rank_pair). Qed.

(** Each local expression reduction, under ANY Csem evaluation context,
    decreases the measure. Function-call transfer is treated separately. *)
Theorem expression_local_step_rank : forall ge f a k e m t f' a' k' e' m',
 estep ge (ExprState f a k e m) t (ExprState f' a' k' e' m') ->
 expression_rank a' < expression_rank a.
Proof.
 intros; inversion H; subst;
 eapply context_rank; eauto using lred_rank,rred_rank.
Qed.
Print Assumptions expression_local_step_rank.

Lemma lred_type : forall ge e a m a' m',
 lred ge e a m a' m' -> typeof a'=typeof a.
Proof. intros;inversion H;subst;reflexivity. Qed.
Lemma rred_type : forall ge a m t a' m',
 rred ge a m t a' m' -> typeof a'=typeof a.
Proof. intros;inversion H;subst;reflexivity. Qed.
Lemma context_type : forall from to C, context from to C -> forall a b,
 typeof a=typeof b -> typeof(C a)=typeof(C b).
Proof. induction 1;simpl;auto. Qed.
Theorem expression_local_step_type : forall ge f a k e m t f' a' k' e' m',
 estep ge(ExprState f a k e m)t(ExprState f' a' k' e' m') ->
 typeof a'=typeof a.
Proof. intros;inversion H;subst;eapply context_type;eauto using lred_type,rred_type. Qed.
