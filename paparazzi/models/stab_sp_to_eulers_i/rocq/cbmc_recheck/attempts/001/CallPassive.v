From Stdlib Require Import Bool List ZArith.
From compcert Require Import Coqlib Maps Values Memory Events Determinism Ctypes Csyntax Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import PlainCore BranchPure.
From StabCbmcAttempt001 Require Import FullMathGuards FullPureContext.
Fixpoint call_passive(a:expr):bool:=
 match a with
 |Eval _ ty|Eloc _ _ _ ty|Evar _ ty|Esizeof _ ty|Ealignof _ ty=>nv ty
 |Evalof a ty|Ederef a ty|Eaddrof a ty|Eunop _ a ty|Ecast a ty|Eparen a _ ty|Efield a _ ty=>nv ty&&call_passive a
 |Ebinop _ a b ty=>nv ty&&call_passive a&&call_passive b
 |Econdition a b c ty=>nv ty&&call_passive a&&call_passive b&&call_passive c
 |Ecall a args ty=>nv ty&&call_passive a&&call_passive_list args
 |_=>false end
with call_passive_list(args:exprlist):bool:=match args with Enil=>true|Econs a r=>call_passive a&&call_passive_list r end.
Lemma call_passive_context_hole:
 (forall fr to C,Csem.context fr to C->forall a,call_passive(C a)=true->call_passive a=true)/\
 (forall fr C,Csem.contextlist fr C->forall a,call_passive_list(C a)=true->call_passive a=true).
Proof. apply full_context_math_mutind;cbn[call_passive call_passive_list];intros;core_unpack;try discriminate;eauto. Qed.
Lemma call_passive_context_replace:
 (forall fr to C,Csem.context fr to C->forall a b,call_passive(C a)=true->typeof a=typeof b->call_passive b=true->call_passive(C b)=true)/\
 (forall fr C,Csem.contextlist fr C->forall a b,call_passive_list(C a)=true->typeof a=typeof b->call_passive b=true->call_passive_list(C b)=true).
Proof. apply full_context_math_mutind;cbn[call_passive call_passive_list];intros;core_unpack;try discriminate;core_build;eauto. Qed.
Lemma call_passive_rred ge e a m t a' m':call_passive a=true->rred ge a m t a' m'->
 m'=m/\t=E0/\typeof a'=typeof a/\call_passive a'=true/\branch_eq ge e m RV a a'.
Proof.
 intros PASS RED;inversion RED;subst;cbn[call_passive]in PASS;core_unpack;try discriminate;
 cbn[branch_eq branch_rval branch_lval];repeat split;core_build;auto;try rewrite H;auto.
 - eapply deref_loc_silent;eauto.
 - assert(T:t=E0)by(eapply deref_loc_silent;eauto);subst t;rewrite dec_eq_true.
   rewrite(do_deref_loc_complete ge branch_world ty m' b ofs bf branch_world E0 v H(possible_trace_nil _));reflexivity.
 - destruct b;try assumption;try reflexivity;try rewrite H;try reflexivity.
   all:cbn[call_passive];core_build;auto.
 - cbn[typeof];try rewrite H;try rewrite H0;reflexivity.
Qed.
Lemma call_passive_math_rred ge e a m t a' m':call_passive a=true->full_math_guarded ge e m a->rred ge a m t a' m'->full_math_guarded ge e m' a'.
Proof.
 intros PASS MATH RED;inversion RED;subst;cbn[call_passive]in PASS;core_unpack;try discriminate;cbn[full_math_guarded]in MATH|-*;try exact I;try tauto.
 match goal with b:bool|-_=>destruct b;tauto end.
Qed.
Definition flat_call_passive(a:expr):bool:=match a with Eassign l r _=>call_passive l&&call_passive r|_=>call_passive a end.
Lemma flat_call_passive_of_passive a:call_passive a=true->flat_call_passive a=true.
Proof. destruct a;cbn[call_passive flat_call_passive];intros;auto;discriminate. Qed.
Definition call_passive_expr_context_hole:=proj1 call_passive_context_hole.
Definition call_passive_list_context_hole:=proj2 call_passive_context_hole.
Lemma flat_call_passive_context_hole fr to C:Csem.context fr to C->forall a,flat_call_passive(C a)=true->flat_call_passive a=true.
Proof. induction 1;cbn[flat_call_passive call_passive];intros a PASS;core_unpack;try discriminate;eauto using flat_call_passive_of_passive,call_passive_expr_context_hole,call_passive_list_context_hole. Qed.
Lemma flat_call_passive_assign_root C:Csem.context RV RV C->forall l r ty,
 flat_call_passive(C(Eassign l r ty))=true->forall z,C z=z.
Proof.
 intros CTX l r ty PASS;inversion CTX;subst;cbn[flat_call_passive call_passive]in PASS;core_unpack;try discriminate;auto;
 exfalso;first[match goal with H:Csem.context _ _ ?CC,P:call_passive(?CC(Eassign _ _ _))=true|-_=>
 pose proof(proj1 call_passive_context_hole _ _ _ H _ P);discriminate end|match goal with H:Csem.contextlist _ ?CC,P:call_passive_list(?CC(Eassign _ _ _))=true|-_=>pose proof(proj2 call_passive_context_hole _ _ H _ P);discriminate end].
Qed.
Lemma full_math_call_passive_estep ge f a k e m t next:
 flat_call_passive a=true->full_math_guarded ge e m a->Csem.estep ge(ExprState f a k e m)t next->
 next=Stuckstate \/(exists a' m',next=ExprState f a' k e m'/\full_math_guarded ge e m' a')\/exists fd args kc mc,next=Callstate fd args kc mc.
Proof.
 intros PASS MATH STEP;inversion STEP;subst.
 - match goal with LR:lred ?GG ?EE ?A ?MM ?A' ?M',HC:Csem.context LV RV ?C|-_=>
   destruct(full_math_lred_context GG EE MM A A' M' RV C HC MATH LR)as[ME MG];
   subst;right;left;eexists;eexists;split;[reflexivity|exact MG]end.
 - match goal with RR:rred ?GG ?A ?MM ?TT ?A' ?M',HC:Csem.context RV RV ?C|-_=>
   assert(PA:flat_call_passive A=true)by(eapply flat_call_passive_context_hole;eauto);
   destruct A eqn:AA;try(assert(SA:call_passive A=true)by(rewrite AA;exact PA));subst A end.
   all:try discriminate PA.
   all:try match goal with RR:rred ?GG ?AA ?MM ?TT ?AA' ?MM',SA:call_passive ?AA=true,HC:Csem.context RV RV ?C|-_=>
    assert(GA:full_math_guarded GG e MM AA)by(eapply(proj1 full_general_math_context_hole);eauto);
    pose proof(call_passive_math_rred GG e AA MM TT AA' MM' SA GA RR)as MG0;
    destruct(call_passive_rred GG e AA MM TT AA' MM' SA RR)as[ME[TE[TY[SP EQ]]]];subst MM';
    right;left;exists(C AA'),MM;split;[reflexivity|];
    eapply(proj1 full_general_math_context_replace);[exact HC|exact MATH|symmetry;exact TY|exact EQ|exact MG0]end.
   match goal with RR:rred ?GG(Eassign ?l ?r ?ty)?MM ?TT ?AA' ?MM',HC:Csem.context RV RV ?C|-_=>
    assert(ID:forall z,C z=z)by(eapply flat_call_passive_assign_root;eauto);
    repeat rewrite ID in *;inversion RR;subst;right;left;eexists;eexists;split;[reflexivity|exact I]end.
 - right;right;eexists;eexists;eexists;eexists;reflexivity.
 - left;reflexivity.
Qed.
Theorem full_math_non_nested_store_estep ge f a k e m t a' k' e' m':
 flat_call_passive a=true->full_math_guarded ge e m a->
 Csem.estep ge(ExprState f a k e m)t(ExprState f a' k' e' m')->full_math_guarded ge e' m' a'.
Proof.
 intros P G STEP;destruct(full_math_call_passive_estep ge f a k e m t _ P G STEP)as[BAD|[[b[mf[EQ MG]]]|[fd[args[kc[mc EQ]]]]]];[discriminate|inversion EQ;subst;exact MG|discriminate].
Qed.
Print Assumptions full_math_non_nested_store_estep.
