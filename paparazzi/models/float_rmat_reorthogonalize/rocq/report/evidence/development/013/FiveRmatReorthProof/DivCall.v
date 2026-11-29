From Stdlib Require Import List ZArith Lia Wellfounded FunctionalExtensionality.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PlainCore PureEval PureProgress.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveRmatReorthProof Require Import Memory Atomic.
Import ListNotations.
Definition one:expr:=Csyntax.Eval(Vfloat(Float.of_bits(Int64.repr 4607182418800017408)))tdouble.
Definition reciprocal a:=Ebinop Odiv one a tdouble.
Section PREFIX.
Variables(ge:Csem.genv)(e:env)(m:mem)(fd:Csyntax.fundef)(args:list val).
Definition Pending(a:expr):Prop:=exists rhs,a=reciprocal rhs/\pure_call ge e m rhs fd args tfloat.
Lemma immediate:forall a,Pending a->imm_safe ge e RV a m.
Proof.
 intros a[rhs[EQ PC]];subst a;unfold reciprocal.
 eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Odiv one x tdouble).
 - exact(ctx_binop_right RV(fun x=>x)Odiv one tdouble(ctx_top RV)).
 - destruct PC as[rf[ar[vf[vs[EQ REST]]]]];subst rhs;reflexivity.
 - eapply call_immediate;exact PC.
Qed.
Lemma not_stuck:forall a,Pending a->Csem.not_stuck ge e a m.
Proof.
 intros a[rhs[EQ PC]];subst a;unfold reciprocal;intros from C sub CT EX.
 inversion CT;subst;cbn in EX;try discriminate.
 - subst sub;apply immediate;exists rhs;auto.
 - inversion EX;subst;eapply pure_not_stuck with(a:=one)(v:=Vfloat(Float.of_bits(Int64.repr 4607182418800017408)));[reflexivity|reflexivity|exact H|exact H2].
 - inversion EX;subst;eapply call_context_defined;[exact H|exact PC].
Qed.
Lemma literal_no_lred:forall C a a' mf v ty,
 context LV RV C->C a=Eval v ty->lred ge e a m a' mf->False.
Proof. intros C a a' mf v ty CT EX LR;inversion CT;subst;cbn in EX;discriminate. Qed.
Lemma literal_no_rred:forall C a a' tr mf v ty,
 context RV RV C->C a=Eval v ty->rred ge a m tr a' mf->False.
Proof. intros C a a' tr mf v ty CT EX RR;inversion CT;subst;cbn in EX;try discriminate;subst a;inversion RR. Qed.
Lemma pending_lred:forall from C a a' mf,
 context from RV C->from=LV->lred ge e a m a' mf->Pending(C a)->
 mf=m/\Pending(C a').
Proof.
 intros from C a a' mf CT KIND LR[rhs[EX PC]];unfold reciprocal in EX.
 inversion CT;subst;cbn in EX;try discriminate;try congruence.
 - inversion EX;subst;exfalso.
   exact(literal_no_lred C0 a a' mf(Vfloat(Float.of_bits(Int64.repr 4607182418800017408)))tdouble H H2 LR).
 - inversion EX;subst;destruct(call_lred ge e m LV C0 a a' mf fd args tfloat H eq_refl LR PC)as[MM[NEW RANK]].
   split;[exact MM|exists(C0 a');auto].
Qed.
Lemma pending_rred:forall C a a' tr mf,
 context RV RV C->rred ge a m tr a' mf->Pending(C a)->
 mf=m/\Pending(C a').
Proof.
 intros C a a' tr mf CT RR[rhs[EX PC]];unfold reciprocal in EX.
 inversion CT;subst;cbn in EX;try discriminate.
 - subst a;inversion RR;subst;destruct PC as[rf[ar[vf[vs[EQ REST]]]]];discriminate.
 - inversion EX;subst;exfalso.
   exact(literal_no_rred C0 a a' tr mf(Vfloat(Float.of_bits(Int64.repr 4607182418800017408)))tdouble H H2 RR).
 - inversion EX;subst;destruct(call_rred ge e m C0 a a' mf tr fd args tfloat H RR PC)as[MM[NEW RANK]].
   split;[exact MM|exists(C0 a');auto].
Qed.
Lemma pending_callred:forall C a fd' args' ty',
 context RV RV C->callred ge a m fd' args' ty'->Pending(C a)->
 fd'=fd/\args'=args/\ty'=tfloat/\forall x,C x=reciprocal x.
Proof.
 intros C a fd' args' ty' CT CR[rhs[EX PC]];unfold reciprocal in EX.
 inversion CT;subst;cbn in EX;try discriminate.
 - subst a;inversion CR.
 - inversion EX;subst;pose proof(simple_context_hole _ _ _ H a ltac:(rewrite H2;reflexivity))as S.
   inversion CR;subst;discriminate.
 - inversion EX;subst;destruct(call_callred ge e m C0 a fd' args' ty' fd args tfloat H CR PC)as[FD[AR[TY CX]]].
   split;[exact FD|];split;[exact AR|];split;[exact TY|];intro x;rewrite CX;reflexivity.
Qed.
Theorem prefix_total:forall Q f k a res,
 pure_call ge e m a fd args tfloat->
 (forall base,is_call_cont base->
 (forall mf,Frame m mf->Total.total ge Q(Returnstate(Vsingle res)base mf))->
 Total.total ge Q(Callstate fd args base m))->
 (forall mf,Frame m mf->Total.total ge Q(ExprState f(reciprocal(Eval(Vsingle res)tfloat))k e mf))->
 Total.total ge Q(ExprState f(reciprocal a)k e m).
Proof.
 intros Q f k a res PC CALL END.
 assert(INV:Pending(reciprocal a))by(exists a;auto).
 generalize(reciprocal a),INV;clear a PC INV.
 apply(well_founded_induction(well_founded_ltof _ atomic_rank)
 (fun a=>Pending a->Total.total ge Q(ExprState f a k e m))).
 intros a IH INV;apply Total.total_next.
 - destruct INV as[rhs[EQ PC]];subst a.
   pose proof(immediate(reciprocal rhs)ltac:(exists rhs;auto))as IM;unfold reciprocal in IM;inversion IM;subst.
   + unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;eexists;eexists;left;eapply Csem.step_lred;eauto.
   + unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;eexists;eexists;left;eapply Csem.step_rred;eauto.
   + unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros tr next[ES|SS].
   + inversion ES;subst.
     * destruct(pending_lred _ _ _ _ _ H7 eq_refl H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(pending_rred _ _ _ _ _ H7 H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(pending_callred _ _ _ _ _ H7 H6 INV)as[FD[AR[TY CX]]];subst.
       assert(C=reciprocal)by(apply functional_extensionality;exact CX);subst C.
       apply CALL;[exact I|];intros mf FR;apply Control.return_to_caller_total;apply END;exact FR.
     * exfalso;match goal with N:~_|-_=>apply N end;eapply not_stuck;eauto.
   + destruct INV as[rhs[EQ PC]];subst a;unfold reciprocal in SS;inversion SS.
Qed.
End PREFIX.
Print Assumptions prefix_total.
