From Stdlib Require Import Bool List ZArith Lia Arith Reals Wellfounded.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Determinism Ctypes Cop Csyntax Csem Cexec Cstrategy.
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
Scheme fp_context_math_ind := Induction for Csem.context Sort Prop
with fp_contextlist_math_ind := Induction for Csem.contextlist Sort Prop.
Combined Scheme fp_context_math_mutind from fp_context_math_ind,fp_contextlist_math_ind.
Lemma fp_general_math_context_hole :
 (forall fr to C,Csem.context fr to C->forall ge e m a,fp_math_guarded ge e m(C a)->fp_math_guarded ge e m a) /\
 (forall fr C,Csem.contextlist fr C->forall ge e m a,fp_math_guarded_list ge e m(C a)->fp_math_guarded ge e m a).
Proof. apply fp_context_math_mutind;cbn[fp_math_guarded fp_math_guarded_list];intuition eauto. Qed.
Lemma fp_general_math_context_replace :
 (forall fr to C,Csem.context fr to C->forall ge e m a b,fp_math_guarded ge e m(C a)->
 typeof a=typeof b->pure_eq ge e m fr a b->fp_math_guarded ge e m b->fp_math_guarded ge e m(C b)) /\
 (forall fr C,Csem.contextlist fr C->forall ge e m a b,fp_math_guarded_list ge e m(C a)->
 typeof a=typeof b->pure_eq ge e m fr a b->fp_math_guarded ge e m b->fp_math_guarded_list ge e m(C b)).
Proof.
 apply fp_context_math_mutind;intros;cbn[fp_math_guarded fp_math_guarded_list]in *.
 all:repeat match goal with H:_/\_|-_=>destruct H end.
 all:repeat split;intros;try solve[eauto].
 all:repeat match goal with
 |EV0:pure_eq ?gg ?ee ?mm ?fr ?aa ?bb,TY0:typeof ?aa=typeof ?bb,
 HC:Csem.context ?fr RV ?Ctx,H:pure_rval ?gg ?ee ?mm(?Ctx ?bb)=Some ?vv|-_=>
   rewrite<-(pure_context_congr gg ee mm fr RV Ctx HC aa bb TY0 EV0)in H
 end.
 all:eauto.
Qed.

Definition compound_guard(ge:Csem.genv)(e:env)(m:mem)(a:expr):Prop:=match a with
 Eassignop op l r _ _=>forall vl vr,pure_rval ge e m(Evalof l(typeof l))=Some vl->pure_rval ge e m r=Some vr->fp_binary_math_guard op vl vr
 |_=>True end.
Definition atomic_math_guarded(ge:Csem.genv)(e:env)(m:mem)(a:expr):Prop:=fp_math_guarded ge e m a/\compound_guard ge e m a.
Lemma rvalof_congr:forall ge e m a b,typeof a=typeof b->pure_lval ge e m a=pure_lval ge e m b->
 pure_rval ge e m(Evalof a(typeof a))=pure_rval ge e m(Evalof b(typeof b)).
Proof.
 intros ge e m a b TY LV.
 change((if type_eq(typeof a)(typeof a)then match pure_lval ge e m a with Some(bb,pp,bf)=>match Cexec.do_deref_loc ge quiet_world(typeof a)m bb pp bf with Some(_,_,v)=>Some v|None=>None end|None=>None end else None)=
 (if type_eq(typeof b)(typeof b)then match pure_lval ge e m b with Some(bb,pp,bf)=>match Cexec.do_deref_loc ge quiet_world(typeof b)m bb pp bf with Some(_,_,v)=>Some v|None=>None end|None=>None end else None)).
 rewrite !dec_eq_true,TY,LV;reflexivity.
Qed.

Lemma compound_context_congr:forall ge e m from C a b,
 context from RV C->typeof a=typeof b->simple a=true->simple b=true->pure_eq ge e m from a b->
 compound_guard ge e m(C a)->compound_guard ge e m(C b).
Proof.
 intros ge e m from C a b CT TY SA SB EQ G;inversion CT;subst;try exact I.
 all:try solve[destruct b;cbn[simple]in SB;try discriminate;exact I].
 all:cbn[compound_guard]in G|-*.
 all:first[
 match goal with HC:Csem.context ?fr LV ?D|-_=>
 assert(READ:pure_rval ge e m(Evalof(D a)(typeof(D a)))=pure_rval ge e m(Evalof(D b)(typeof(D b))))by(apply rvalof_congr;[exact(context_type_eq fr LV D HC a b TY)|exact(pure_context_congr ge e m fr LV D HC a b TY EQ)]);
 intros vl vr VL VR;apply(G vl vr);[rewrite READ;exact VL|exact VR]end|
 match goal with HC:Csem.context ?fr RV ?D|-_=>
 assert(READ:pure_rval ge e m(D a)=pure_rval ge e m(D b))by(exact(pure_context_congr ge e m fr RV D HC a b TY EQ));
 intros vl vr VL VR;apply(G vl vr);[exact VL|rewrite READ;exact VR]end].
Qed.
Lemma atomic_guard_context_replace:forall ge e m from C a b,
 context from RV C->typeof a=typeof b->simple a=true->simple b=true->pure_eq ge e m from a b->
 atomic_math_guarded ge e m(C a)->atomic_math_guarded ge e m b->atomic_math_guarded ge e m(C b).
Proof.
 intros ge e m from C a b CT TY SA SB EQ[G EXTRA][GB EB];split.
 - eapply(proj1 fp_general_math_context_replace);eauto.
 - eapply compound_context_congr;eauto.
Qed.
Definition BinaryOccurrence(a:expr)(op:binary_operation)(v w:val):Prop:=
 exists C tv tw ty,context RV RV C/\a=C(Ebinop op(Eval v tv)(Eval w tw)ty).
Theorem current_binary_guard:forall ge e m a op v w,
 fp_math_guarded ge e m a->BinaryOccurrence a op v w->fp_binary_math_guard op v w.
Proof.
 intros ge e m a op v w G[C[tv[tw[ty[CT EQ]]]]];subst a.
 pose proof(proj1 fp_general_math_context_hole _ _ _ CT ge e m _ G)as[_[_ GUARD]];apply GUARD;reflexivity.
Qed.

Lemma simple_compound:forall ge e m a,simple a=true->compound_guard ge e m a.
Proof. intros ge e m a S;destruct a;cbn[simple]in S;try discriminate;exact I. Qed.
Lemma load_rval:forall ge e m b p bf ty t v,nv ty=true->deref_loc ge ty m b p bf t v->
 pure_rval ge e m(Evalof(Eloc b p bf ty)ty)=Some v.
Proof.
 intros ge e m b p bf ty t v NV LOAD;pose proof(deref_loc_silent _ _ _ _ _ _ _ _ NV LOAD)as TRACE;subst t.
 change((if type_eq ty ty then match Cexec.do_deref_loc ge quiet_world ty m b p bf with Some(_,_,w)=>Some w|None=>None end else None)=Some v).
 rewrite dec_eq_true,(Cexec.do_deref_loc_complete ge quiet_world _ _ _ _ _ quiet_world E0 _ LOAD(possible_trace_nil _));reflexivity.
Qed.
Lemma atomic_math_lred:forall ge e m C a a' mf,
 context LV RV C->atomic_math_guarded ge e m(C a)->lred ge e a m a' mf->
 atomic_math_guarded ge e mf(C a').
Proof.
 intros ge e m C a a' mf CT G LR;destruct(pure_lred _ _ _ _ _ _ LR)as[MEM[TY[SB EQ]]];subst mf.
 assert(SA:simple a=true)by(inversion LR;subst;reflexivity).
 eapply atomic_guard_context_replace with(a:=a);[exact CT|symmetry;exact TY|exact SA|exact SB|exact EQ|exact G|].
 split;[eapply fp_math_lred;[exact SA|eapply(proj1 fp_general_math_context_hole);[exact CT|exact(proj1 G)]|exact LR]|apply simple_compound;exact SB].
Qed.
Lemma atomic_math_rred:forall ge e m C a a' t mf,
 context RV RV C->atomic_expr(C a)=true->atomic_math_guarded ge e m(C a)->rred ge a m t a' mf->
 atomic_math_guarded ge e mf(C a').
Proof.
 intros ge e m C a a' t mf CT AT G RR;destruct(simple a)eqn:SA.
 - destruct(pure_rred ge e a m t a' mf SA RR)as[MEM[TRACE[TY[SB EQ]]]];subst mf.
   eapply atomic_guard_context_replace with(a:=a);[exact CT|symmetry;exact TY|exact SA|exact SB|exact EQ|exact G|].
   split;[eapply fp_math_rred;[exact SA|eapply(proj1 fp_general_math_context_hole);[exact CT|exact(proj1 G)]|exact RR]|apply simple_compound;exact SB].
 - pose proof(atomic_context_hole _ _ _ CT a AT)as AA.
   pose proof(atomic_effect_root C CT a AT SA)as ROOT;rewrite(ROOT a)in AT,G;rewrite(ROOT a').
   destruct a;cbn[simple atomic_expr]in SA,AA;try congruence;core_unpack;try discriminate.
   + inversion RR;subst;split;exact I.
   + inversion RR;subst;destruct G as[MG CG];cbn[compound_guard]in CG.
     split;[|exact I];cbn[fp_math_guarded];split;[exact I|];split;[exact I|];split;[exact I|].
     intros left right LEFT RIGHT;cbn[pure_rval]in LEFT,RIGHT;inversion LEFT;inversion RIGHT;subst.
     apply CG;[eapply load_rval;eauto|reflexivity].
Qed.
Theorem atomic_math_estep:forall ge f a k e m t next v mf,
 atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->atomic_math_guarded ge e m a->
 Csem.estep ge(ExprState f a k e m)t next->exists a' m',next=ExprState f a' k e m'/\atomic_math_guarded ge e m' a'.
Proof.
 intros ge f a k e m t next v mf AT EV G STEP.
 inversion STEP;subst.
 - eexists;eexists;split;[reflexivity|eapply atomic_math_lred;eauto].
 - eexists;eexists;split;[reflexivity|eapply atomic_math_rred;eauto].
 - match goal with CR:callred _ ?b _ _ _ _,CT:Csem.context RV RV ?C|-_=>pose proof(atomic_context_hole _ _ _ CT b AT)as BAD;inversion CR;subst;discriminate end.
 - exfalso;match goal with N:~_|-_=>apply N;eapply atomic_not_stuck;eauto end.
Qed.
Print Assumptions atomic_math_estep.
