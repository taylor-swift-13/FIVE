From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy Smallstep.
Import ListNotations.
Local Open Scope Z_scope.
Definition Steps(ge:Csem.genv)(m:mem)(a b:expr):Prop:=forall f k e C,Csem.context RV RV C->
 star Csem.step ge(ExprState f(C a)k e m)E0(ExprState f(C b)k e m).
Lemma steps_trans:forall ge m a b c,Steps ge m a b->Steps ge m b c->Steps ge m a c.
Proof. intros ge m a b c A B f k e C CT;eapply star_trans;[apply A;exact CT|apply B;exact CT|reflexivity]. Qed.
Lemma steps_head:forall ge m a b,Csem.rred ge a m E0 b m->Steps ge m a b.
Proof. intros ge m a b RED f k e C CT;apply star_one;left;eapply step_rred;eauto. Qed.
Lemma steps_lift:forall ge m a b D,Csem.context RV RV D->Steps ge m a b->Steps ge m(D a)(D b).
Proof. intros ge m a b D DT H f k e C CT;apply(H f k e(fun x=>C(D x)));eapply Cstrategy.context_compose;eauto. Qed.
Lemma steps_simple:forall ge m a v,(forall e,eval_simple_rvalue ge e m a v)->Steps ge m a(Eval v(typeof a)).
Proof. intros ge m a v EVAL f k e C CT;eapply eval_simple_rvalue_steps;[apply EVAL|exact CT]. Qed.
Lemma steps_and_true:forall ge m a b,typeof a=tint->typeof b=tint->Steps ge m a(Eval(Vint Int.one)tint)->Steps ge m b(Eval(Vint Int.one)tint)->Steps ge m(Eseqand a b tint)(Eval(Vint Int.one)tint).
Proof. intros ge m a b TA TB A B;eapply steps_trans;[eapply steps_lift with(D:=fun x=>Eseqand x b tint);[apply ctx_seqand;constructor|exact A]|].
 eapply steps_trans;[apply steps_head;apply red_seqand_true;reflexivity|].
 eapply steps_trans;[eapply steps_lift with(D:=fun x=>Eparen x type_bool tint);[apply ctx_paren;constructor|exact B]|].
 apply steps_head;apply red_paren;reflexivity. Qed.
Lemma uint32_location:forall ge e m b z bits,0<=z->z+4<=Ptrofs.modulus->Mem.load Mint32 m b z=Some(Vint bits)->
 eval_simple_rvalue ge e m(Evalof(Eloc b(Ptrofs.repr z)Full tuint)tuint)(Vint bits).
Proof. intros ge e m b z bits Z BD LD;eapply esr_rvalof with(b:=b)(ofs:=Ptrofs.repr z)(bf:=Full);[constructor|reflexivity|reflexivity|].
 eapply deref_loc_value;[reflexivity|reflexivity|];unfold Mem.loadv;rewrite Ptrofs.unsigned_repr by(change Ptrofs.max_unsigned with 18446744073709551615;change Ptrofs.modulus with 18446744073709551616 in BD;lia);rewrite zle_true;[exact LD|exact BD]. Qed.
Lemma uchar_location:forall ge e m b z bits,0<=z->z+1<=Ptrofs.modulus->Mem.load Mint8unsigned m b z=Some(Vint bits)->
 eval_simple_rvalue ge e m(Evalof(Eloc b(Ptrofs.repr z)Full tuchar)tuchar)(Vint bits).
Proof. intros ge e m b z bits Z BD LD;eapply esr_rvalof with(b:=b)(ofs:=Ptrofs.repr z)(bf:=Full);[constructor|reflexivity|reflexivity|].
 eapply deref_loc_value;[reflexivity|reflexivity|];unfold Mem.loadv;rewrite Ptrofs.unsigned_repr by(change Ptrofs.max_unsigned with 18446744073709551615;change Ptrofs.modulus with 18446744073709551616 in BD;lia);rewrite zle_true;[exact LD|exact BD]. Qed.
Lemma eq_uu:forall ge m x y,sem_binary_operation ge Oeq(Vint x)tuint(Vint y)tuint m=Some(Val.of_bool(Int.eq x y)).
Proof. reflexivity. Qed.
Lemma eq_ui:forall ge m x y,sem_binary_operation ge Oeq(Vint x)tuint(Vint y)tint m=Some(Val.of_bool(Int.eq x y)).
Proof. reflexivity. Qed.
Lemma eq_cc:forall ge m x y,sem_binary_operation ge Oeq(Vint x)tuchar(Vint y)tuchar m=Some(Val.of_bool(Int.eq x y)).
Proof. reflexivity. Qed.
Lemma steps_compare:forall ge m lhs rhs x y result,
 (forall e,eval_simple_rvalue ge e m lhs(Vint x))->(forall e,eval_simple_rvalue ge e m rhs(Vint y))->
 sem_binary_operation ge Oeq(Vint x)(typeof lhs)(Vint y)(typeof rhs)m=Some(Vint result)->
 Steps ge m(Ebinop Oeq lhs rhs tint)(Eval(Vint result)tint).
Proof. intros ge m lhs rhs x y result A B OP;apply steps_simple;intro e;eapply esr_binop;[apply A|apply B|exact OP]. Qed.
Print Assumptions steps_compare.
