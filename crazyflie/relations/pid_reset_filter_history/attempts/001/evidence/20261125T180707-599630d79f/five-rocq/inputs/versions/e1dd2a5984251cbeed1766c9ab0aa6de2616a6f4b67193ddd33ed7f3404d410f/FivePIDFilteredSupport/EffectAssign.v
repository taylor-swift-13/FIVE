From Stdlib Require Import List ZArith Lia Wellfounded FunctionalExtensionality.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PlainCore PureEval PureProgress.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Bits Atomic Selectors.
Import ListNotations.
Lemma lvalue_denotations_same:forall ge e m a,
 PureDenotation.pure_lval ge e m a=PureEval.pure_lval ge e m a.
Proof. reflexivity. Qed.
Section ASSIGN_CALL.
Variables(ge:Csem.genv)(e:env)(m:mem)(Slot:expr->Prop)(b:block)(p:ptrofs).
Hypothesis SLOT_DATA:forall lhs,Slot lhs->simple lhs=true/\typeof lhs=tfloat/\
 forall mf,OldFrame m mf->PureEval.pure_lval ge e mf lhs=Some(b,p,Full).
Hypothesis SLOT_L:forall lhs from C a a' mf,Slot lhs->context from LV C->from=LV->lhs=C a->
 lred ge e a m a' mf->mf=m/\Slot(C a').
Hypothesis SLOT_R:forall lhs C a a' t mf,Slot lhs->context RV LV C->lhs=C a->
 rred ge a m t a' mf->mf=m/\Slot(C a').
Definition assignment_call(a:expr)(fd:Csyntax.fundef)(args:list val):Prop:=
 exists lhs rhs,a=Eassign lhs rhs tfloat/\Slot lhs/\CallPrefix.pure_call ge e m rhs fd args tfloat.
Lemma assignment_immediate:forall lhs rhs fd args,Slot lhs->CallPrefix.pure_call ge e m rhs fd args tfloat->
 imm_safe ge e RV(Eassign lhs rhs tfloat)m.
Proof.
 intros lhs rhs fd args SL PC;eapply lift_immediate with(from:=RV)(C:=fun x=>Eassign lhs x tfloat).
 - constructor;constructor.
 - destruct PC as[rf[ar[vf[vs[EQ REST]]]]];subst rhs;reflexivity.
 - eapply call_immediate;exact PC.
Qed.
Lemma assignment_not_stuck:forall a fd args,assignment_call a fd args->Csem.not_stuck ge e a m.
Proof.
 intros a fd args[lhs[rhs[EQ[SL PC]]]];subst a;intros from C sub CT EQ.
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst sub;eapply assignment_immediate;eauto.
 - inversion EQ;subst.
   destruct(SLOT_DATA _ SL)as[SI[TY DEN]].
   pose proof(big_context_hole _ _ _ H sub ge e m SI ltac:(unfold big_defined;eexists;eexists;eexists;eapply(proj2(pure_eval_big _ ge e m SI));apply DEN;apply old_frame_refl))as BIG.
   destruct from;cbn[big_defined]in BIG.
   + destruct BIG as[bb[pp[bf V]]];eapply(proj2(big_immediate ge e m));exact V.
   + destruct BIG as[v V];eapply(proj1(big_immediate ge e m));exact V.
 - inversion EQ;subst;eapply call_context_defined;eauto.
Qed.
Lemma assignment_lred:forall from C a a' mf fd args,
 context from RV C->from=LV->lred ge e a m a' mf->assignment_call(C a)fd args->
 mf=m/\assignment_call(C a')fd args.
Proof.
 intros from C a a' mf fd args CT KIND LR[lhs[rhs[EQ[SL PC]]]].
 inversion CT;subst;cbn in EQ;try discriminate.
 - inversion EQ;subst.
   destruct(SLOT_L(C0 a)LV C0 a a' mf SL H eq_refl eq_refl LR)as[MM NEW];subst mf;split;[reflexivity|].
   exists(C0 a'),rhs;auto.
 - inversion EQ;subst.
   destruct(call_lred ge e m LV C0 a a' mf fd args tfloat H eq_refl LR PC)as[MM[NEW RANK]];subst mf;split;[reflexivity|].
   exists lhs,(C0 a');auto.
Qed.
Lemma assignment_rred:forall C a a' t mf fd args,
 context RV RV C->rred ge a m t a' mf->assignment_call(C a)fd args->
 mf=m/\assignment_call(C a')fd args.
Proof.
 intros C a a' t mf fd args CT RR[lhs[rhs[EQ[SL PC]]]].
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst a;inversion RR;subst;destruct PC as[rf[ar[vf[vs[EQ REST]]]]];discriminate.
 - inversion EQ;subst.
   destruct(SLOT_R(C0 a)C0 a a' t mf SL H eq_refl RR)as[MM NEW];subst mf;split;[reflexivity|].
   exists(C0 a'),rhs;auto.
 - inversion EQ;subst.
   destruct(call_rred ge e m C0 a a' mf t fd args tfloat H RR PC)as[MM[NEW RANK]];subst mf;split;[reflexivity|].
   exists lhs,(C0 a');auto.
Qed.
Lemma assignment_callred:forall C a fd0 vs0 ty0 fd args,
 context RV RV C->callred ge a m fd0 vs0 ty0->assignment_call(C a)fd args->
 fd0=fd/\vs0=args/\ty0=tfloat/\exists lhs,Slot lhs/\forall x,C x=Eassign lhs x tfloat.
Proof.
 intros C a fd0 vs0 ty0 fd args CT CR[lhs[rhs[EQ[SL PC]]]].
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst a;inversion CR.
 - inversion EQ;subst;destruct(SLOT_DATA _ SL)as[SI REST].
   pose proof(simple_context_hole _ _ _ H a SI)as BAD;inversion CR;subst;discriminate.
 - inversion EQ;subst.
   destruct(call_callred ge e m C0 a fd0 vs0 ty0 fd args tfloat H CR PC)as[FD[VS[TY CTX]]].
   repeat split;auto;exists lhs;split;[exact SL|intro x;rewrite CTX;reflexivity].
Qed.
Variable Effect:mem->Prop.
Hypothesis SLOT_AFTER:forall lhs mf,Slot lhs->Effect mf->PureEval.pure_lval ge e mf lhs=Some(b,p,Full).
Theorem assignment_call_prefix_total_effect:forall Q f k a fd args res,
 assignment_call a fd args->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 (forall base,is_call_cont base->
 (forall mf,Effect mf->Total.total ge Q(Returnstate(Vsingle res)base mf))->
 Total.total ge Q(Callstate fd args base m))->
 (forall mf,Effect mf->exists ms,Mem.store Mfloat32 mf b(Ptrofs.unsigned p)(Vsingle res)=Some ms/\Total.total ge Q(State f Sskip k e ms))->
 Total.total ge Q(ExprState f a(Kdo k)e m).
Proof.
 intros Q f k a fd args res INV BOUND CALL END.
 revert a INV;apply(well_founded_induction(well_founded_ltof _ atomic_rank)(fun a=>assignment_call a fd args->Total.total ge Q(ExprState f a(Kdo k)e m))).
 intros a IH INV;apply Total.total_next.
 - destruct INV as[lhs[rhs[EQ[SL PC]]]];subst a.
   pose proof(assignment_immediate lhs rhs fd args SL PC)as IM;inversion IM;subst.
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros t next[ES|SS].
   + inversion ES;subst.
     * destruct(assignment_lred _ _ _ _ _ _ _ H7 eq_refl H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(assignment_rred _ _ _ _ _ _ _ H7 H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(assignment_callred _ _ _ _ _ _ _ H7 H6 INV)as[FD[VS[TY[lhs[SL CTX]]]]];subst.
       assert(C=(fun x=>Eassign lhs x tfloat))by(apply functional_extensionality;exact CTX);subst C.
       apply CALL;[exact I|];intros mf FRAME;apply Control.return_to_caller_total.
       destruct(SLOT_DATA lhs SL)as[SI[TY DEN]].
       destruct(END mf FRAME)as[ms[STORE POST]].
       eapply atomic_do_prefix_total with(v:=Vsingle res)(mf:=ms).
       -- cbn[atomic_expr];rewrite SI,TY;reflexivity.
       -- unfold atomic_eval;rewrite TY,dec_eq_true.
          rewrite lvalue_denotations_same,(SLOT_AFTER lhs mf SL FRAME);cbn[PureDenotation.pure_rval AtomicDenotation.commit typeof].
          rewrite same_float_cast.
          cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
          rewrite zle_true by exact BOUND;rewrite STORE;reflexivity.
       -- exact POST.
     * exfalso;match goal with N:~_|-_=>apply N end;eapply assignment_not_stuck;eauto.
   + destruct INV as[lhs[rhs[EQ REST]]];subst a;inversion SS.
Qed.
End ASSIGN_CALL.
Print Assumptions assignment_call_prefix_total_effect.
