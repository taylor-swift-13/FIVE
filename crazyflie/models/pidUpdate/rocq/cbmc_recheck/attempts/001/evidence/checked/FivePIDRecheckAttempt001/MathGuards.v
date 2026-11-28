From Stdlib Require Import Bool List ZArith Lia Arith Reals Wellfounded.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress AtomicDenotation AtomicProgress.
From FivePIDSupport Require Import Contract.
From PprzTrigRelationSupport Require Import PlainCore.
Import ListNotations.
Definition fp_binary_math_guard(op:binary_operation)(v w:val):Prop:=
 match v,w with Vsingle x,Vsingle y=>match op with
 |Oadd=>finite32(Float32.add x y)|Osub=>finite32(Float32.sub x y)
 |Omul=>finite32(Float32.mul x y)|Odiv=>finite32(Float32.div x y)/\real32 y<>0%R
 |_=>True end|_,_=>True end.
Definition fp_unary_math_guard(op:unary_operation)(v:val):Prop:=
 match op,v with Oneg,Vsingle x=>finite32(Float32.neg x)|_,_=>True end.
Fixpoint fp_math_guarded(ge:Csem.genv)(e:env)(m:mem)(a:expr):Prop:=
 match a with
 |Eval _ _|Eloc _ _ _ _|Evar _ _|Esizeof _ _|Ealignof _ _=>True
 |Evalof a _|Ederef a _|Eaddrof a _|Ecast a _|Efield a _ _|Eparen a _ _|Epostincr _ a _=>fp_math_guarded ge e m a
 |Eunop op a _=>fp_math_guarded ge e m a /\forall v,pure_rval ge e m a=Some v->fp_unary_math_guard op v
 |Ebinop op a b _=>fp_math_guarded ge e m a /\fp_math_guarded ge e m b /\
   forall v w,pure_rval ge e m a=Some v->pure_rval ge e m b=Some w->fp_binary_math_guard op v w
 |Econdition a b c _=>fp_math_guarded ge e m a /\fp_math_guarded ge e m b /\fp_math_guarded ge e m c
 |Eseqand a b _|Eseqor a b _|Eassign a b _|Eassignop _ a b _ _|Ecomma a b _=>fp_math_guarded ge e m a /\fp_math_guarded ge e m b
 |Ecall a args _=>fp_math_guarded ge e m a /\fp_math_guarded_list ge e m args
 |Ebuiltin _ _ args _=>fp_math_guarded_list ge e m args end
with fp_math_guarded_list(ge:Csem.genv)(e:env)(m:mem)(args:exprlist):Prop:=
 match args with Enil=>True|Econs a rest=>fp_math_guarded ge e m a /\fp_math_guarded_list ge e m rest end.
Lemma fp_math_context_hole : forall from to C,Csem.context from to C->forall ge e m a,
 simple(C a)=true->fp_math_guarded ge e m(C a)->fp_math_guarded ge e m a.
Proof.
 induction 1;simpl;intros ge e m a S G;try exact G;core_unpack;try discriminate;
 try(eapply IHcontext;eauto);intuition eauto.
Qed.
Lemma fp_math_context_replace : forall from to C,Csem.context from to C->forall ge e m a b,
 simple(C a)=true->fp_math_guarded ge e m(C a)->typeof a=typeof b ->
 pure_eq ge e m from a b ->fp_math_guarded ge e m b ->fp_math_guarded ge e m(C b).
Proof.
 induction 1;intros ge e m a b S G TY EV GB;try exact GB;
 cbn[fp_math_guarded]in G|-*;cbn[simple]in S;core_unpack;try discriminate.
 all:try(eapply IHcontext;eauto).
 all:try match goal with
 |H:fp_math_guarded _ _ _ _ /\_ |- _=>destruct H end.
 all:try match goal with
 |H:fp_math_guarded _ _ _ _ /\_ |- _=>destruct H end.
 all:try match goal with
 |H:fp_math_guarded _ _ _ _ /\_ |- _=>destruct H end.
 all:repeat split;try assumption;try(eapply IHcontext;eauto).
 all:intros.
 all:repeat match goal with
 |EV0:pure_eq ?gg ?ee ?mm ?fr ?aa ?bb,TY0:typeof ?aa=typeof ?bb,
 HC:Csem.context ?fr RV ?Ctx,H:pure_rval ?gg ?ee ?mm(?Ctx ?bb)=Some ?vv|-_=>
   rewrite<-(pure_context_congr gg ee mm fr RV Ctx HC aa bb TY0 EV0)in H
 end.
 all:eauto.
Qed.

Lemma fp_math_lred : forall ge e a m a' m',simple a=true->fp_math_guarded ge e m a->
 lred ge e a m a' m'->fp_math_guarded ge e m' a'.
Proof. intros ge e a m a' m' S G H;inversion H;subst;cbn[fp_math_guarded];exact I. Qed.
Lemma fp_math_rred : forall ge e a m t a' m',simple a=true->fp_math_guarded ge e m a->
 rred ge a m t a' m'->fp_math_guarded ge e m' a'.
Proof.
 intros ge e a m t a' m' S G H;inversion H;subst;cbn[simple]in S;core_unpack;try discriminate;cbn[fp_math_guarded]in G|-*;try exact I;try tauto.
 all:try(match goal with B:bool|-_=>destruct B;tauto end).
Qed.
Lemma fp_math_estep : forall ge f a k e m t next,
 simple a=true->fp_math_guarded ge e m a->Csem.estep ge(ExprState f a k e m)t next->
 next=Stuckstate \/exists a',next=ExprState f a' k e m /\simple a'=true /\fp_math_guarded ge e m a'.
Proof.
 intros ge f a k e m t next SIMPLE MATH STEP;inversion STEP;subst.
 - match goal with LR:lred ge e ?A m ?A' ?M',HC:Csem.context LV RV ?C|-_=>
   assert(SA:simple A=true)by(eapply simple_context_hole;eauto);
   assert(GA:fp_math_guarded ge e m A)by(eapply fp_math_context_hole;eauto);
   destruct(pure_lred ge e A m A' M' LR)as[HM[TY[SB EQ]]];subst M';
   right;exists(C A');split;[reflexivity|];split;
   [exact(simple_context_replace _ _ _ HC A A'(eq_sym TY)SIMPLE SB)|
    eapply fp_math_context_replace;[exact HC|exact SIMPLE|exact MATH|symmetry;exact TY|exact EQ|exact(fp_math_lred ge e A m A' m SA GA LR)]]end.
 - match goal with RR:rred ge ?A m t ?A' ?M',HC:Csem.context RV RV ?C|-_=>
   assert(SA:simple A=true)by(eapply simple_context_hole;eauto);
   assert(GA:fp_math_guarded ge e m A)by(eapply fp_math_context_hole;eauto);
   destruct(pure_rred ge e A m t A' M' SA RR)as[HM[TT[TY[SB EQ]]]];subst M';
   right;exists(C A');split;[reflexivity|];split;
   [exact(simple_context_replace _ _ _ HC A A'(eq_sym TY)SIMPLE SB)|
    eapply fp_math_context_replace;[exact HC|exact SIMPLE|exact MATH|symmetry;exact TY|exact EQ|exact(fp_math_rred ge e A m t A' m SA GA RR)]]end.
 - match goal with CR:callred ge ?A _ _ _ _,HC:Csem.context RV RV ?C|-_=>
   assert(SA:simple A=true)by(eapply simple_context_hole;eauto);inversion CR;subst;discriminate end.
 - left;reflexivity.
Qed.
