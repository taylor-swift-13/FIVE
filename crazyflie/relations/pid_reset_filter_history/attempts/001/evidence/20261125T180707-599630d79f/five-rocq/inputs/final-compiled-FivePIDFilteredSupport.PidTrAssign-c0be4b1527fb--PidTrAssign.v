From Stdlib Require Import List ZArith Lia Wellfounded FunctionalExtensionality.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Bits Atomic Selectors CallAssign.
From FivePIDRecheckSupport Require Import MathGuards.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDFilteredSupport Require Import Tracked PidControl PidAtomic.
Import ListNotations.
Lemma call_rred_simple:forall ge e m C a a' mf t fd args ty,
 context RV RV C->rred ge a m t a' mf->pure_call ge e m(C a)fd args ty->simple a=true.
Proof.
 intros ge e m C a a' mf t fd args ty CT RR PC.
 inversion CT;subst;destruct PC as[rf[ar[vf[vs[EC[SR[SA REST]]]]]]];cbn in EC;try discriminate.
 - subst a;inversion RR.
 - inversion EC;subst;eapply simple_context_hole;eauto.
 - inversion EC;subst;eapply simple_args_hole;eauto.
Qed.
Section ASSIGN.
Variables(e:env)(m:mem)(Slot:expr->Prop)(b:block)(p:ptrofs).
Let ge:=FiveCrazyfliePID.Execution.ge.
Hypothesis SLOT_DATA:forall lhs,Slot lhs->simple lhs=true/\typeof lhs=tfloat/\forall mf,OldFrame m mf->PureEval.pure_lval ge e mf lhs=Some(b,p,Full).
Hypothesis SLOT_L:forall lhs from C a a' mf,Slot lhs->context from LV C->from=LV->lhs=C a->lred ge e a m a' mf->mf=m/\Slot(C a').
Hypothesis SLOT_R:forall lhs C a a' t mf,Slot lhs->context RV LV C->lhs=C a->rred ge a m t a' mf->mf=m/\Slot(C a').
Hypothesis SLOT_MATH:forall lhs,Slot lhs->forall mf,OldFrame m mf->fp_math_guarded ge e mf lhs.
Let Inv:=CallAssign.assignment_call ge e m Slot.
Lemma assignment_rred_simple:forall C a a' t mf fd args,
 context RV RV C->rred ge a m t a' mf->Inv(C a)fd args->simple a=true.
Proof.
 intros C a a' t mf fd args CT RR[lhs[rhs[EQ[SL PC]]]].
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst a;inversion RR;subst;destruct PC as[rf[ar[vf[vs[EQ REST]]]]];discriminate.
 - inversion EQ;subst;destruct(SLOT_DATA _ SL)as[SI REST];eapply simple_context_hole;eauto.
 - inversion EQ;subst;eapply call_rred_simple;eauto.
Qed.
Lemma math_rred_context:forall C a a' t mf,context RV RV C->simple a=true->fp_math_guarded ge e m(C a)->rred ge a m t a' mf->fp_math_guarded ge e mf(C a').
Proof.
 intros C a a' t mf CT SA G RR;destruct(PureDenotation.pure_rred ge e a m t a' mf SA RR)as[MM[TR[TY[SB EQ]]]];subst mf.
 eapply(proj1 fp_general_math_context_replace);[exact CT|exact G|symmetry;exact TY|exact EQ|].
 eapply fp_math_rred;[exact SA|eapply(proj1 fp_general_math_context_hole);[exact CT|exact G]|exact RR].
Qed.
Theorem assignment_call_prefix_total:forall Q k a fd args res,
 Inv a fd args->fp_math_guarded ge e m a->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 (forall base,is_call_cont base->(forall mf,OldFrame m mf->FivePIDFilteredSupport.Tracked.total ge Q(Returnstate(Vsingle res)base mf))->FivePIDFilteredSupport.Tracked.total ge Q(Callstate fd args base m))->
 (forall mf,OldFrame m mf->exists ms,Mem.store Mfloat32 mf b(Ptrofs.unsigned p)(Vsingle res)=Some ms/\FivePIDFilteredSupport.Tracked.total ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e ms))->
 FivePIDFilteredSupport.Tracked.total ge Q(ExprState FiveCrazyfliePID.Source.f_pidUpdate a(Kdo k)e m).
Proof.
 intros Q k a fd args res INV MATH BOUND CALL END.
 revert a INV MATH;apply(well_founded_induction(well_founded_ltof _ atomic_rank)(fun a=>Inv a fd args->fp_math_guarded ge e m a->FivePIDFilteredSupport.Tracked.total ge Q(ExprState FiveCrazyfliePID.Source.f_pidUpdate a(Kdo k)e m))).
 intros a IH INV MATH;apply FivePIDFilteredSupport.Tracked.next.
 - apply PidControl.expression_control;exact MATH.
 - destruct INV as[lhs[rhs[EQ[SL PC]]]];subst a.
   assert(IM:imm_safe ge e RV(Eassign lhs rhs tfloat)m)by(eapply CallAssign.assignment_immediate;eauto).
   inversion IM;subst.
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros t next[ES|SS].
   + inversion ES;subst.
     * assert(TRANS:m'=m/\Inv(C a')fd args)by(eapply CallAssign.assignment_lred;eauto).
       destruct TRANS as[MM NEW];subst m'.
       match goal with LR:lred ge e ?sub m ?red m,HC:Csem.context LV RV ?ctx|-_=>
       assert(GUARD:atomic_math_guarded ge e m(ctx sub))by(split;[exact MATH|destruct INV as[lhs[rhs[EQ REST]]];rewrite EQ;exact I]);
       pose proof(atomic_math_lred ge e m ctx sub red m HC GUARD LR)as GM end.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW|exact(proj1 GM)].
     * assert(TRANS:m'=m/\Inv(C a')fd args)by(eapply CallAssign.assignment_rred;eauto).
       destruct TRANS as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW|].
       eapply math_rred_context;[exact H7|eapply assignment_rred_simple;eauto|exact MATH|exact H6].
     * match goal with CR:callred ge _ m ?newfd ?vs ?ret,HC:Csem.context RV RV ?ctx|-_=>assert(TRANS:newfd=fd/\vs=args/\ret=tfloat/\exists lhs,Slot lhs/\forall x,ctx x=Eassign lhs x tfloat)by(eapply CallAssign.assignment_callred;eauto)end.
       destruct TRANS as[FD[VS[TY[lhs[SL CTX]]]]];subst.
       assert(C=(fun x=>Eassign lhs x tfloat))by(apply functional_extensionality;exact CTX);subst C.
       apply CALL;[exact I|];intros mf FRAME;apply PidControl.return_to_caller_total.
       destruct(SLOT_DATA lhs SL)as[SI[TY DEN]].
       destruct(END mf FRAME)as[ms[STORE POST]].
       eapply PidAtomic.atomic_do_prefix_total with(v:=Vsingle res)(mf:=ms).
       -- cbn[atomic_expr];rewrite SI,TY;reflexivity.
       -- pose proof(DEN mf FRAME)as LOAD;change(PureEval.pure_lval FiveCrazyfliePID.Execution.ge e mf lhs=Some(b,p,Full))in LOAD.
          unfold atomic_eval;rewrite TY,dec_eq_true;rewrite CallAssign.lvalue_denotations_same,LOAD;cbn[PureDenotation.pure_rval AtomicDenotation.commit typeof];rewrite same_float_cast.
          cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite zle_true by exact BOUND;rewrite STORE;reflexivity.
       -- split;[cbn[fp_math_guarded];split;[apply SLOT_MATH;assumption|exact I]|exact I].
       -- exact POST.
     * exfalso;match goal with N:~_|-_=>apply N end;eapply CallAssign.assignment_not_stuck;eauto.
   + destruct INV as[lhs[rhs[EQ REST]]];subst a;inversion SS.
Qed.
Variable Effect:mem->Prop.
Hypothesis SLOT_AFTER:forall lhs mf,Slot lhs->Effect mf->PureEval.pure_lval ge e mf lhs=Some(b,p,Full).
Hypothesis SLOT_MATH_AFTER:forall lhs,Slot lhs->forall mf,Effect mf->fp_math_guarded ge e mf lhs.
Theorem assignment_call_prefix_total_effect:forall Q k a fd args res,
 Inv a fd args->fp_math_guarded ge e m a->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 (forall base,is_call_cont base->(forall mf,Effect mf->FivePIDFilteredSupport.Tracked.total ge Q(Returnstate(Vsingle res)base mf))->FivePIDFilteredSupport.Tracked.total ge Q(Callstate fd args base m))->
 (forall mf,Effect mf->exists ms,Mem.store Mfloat32 mf b(Ptrofs.unsigned p)(Vsingle res)=Some ms/\FivePIDFilteredSupport.Tracked.total ge Q(State FiveCrazyfliePID.Source.f_pidUpdate Sskip k e ms))->
 FivePIDFilteredSupport.Tracked.total ge Q(ExprState FiveCrazyfliePID.Source.f_pidUpdate a(Kdo k)e m).
Proof.
 intros Q k a fd args res INV MATH BOUND CALL END.
 revert a INV MATH;apply(well_founded_induction(well_founded_ltof _ atomic_rank)(fun a=>Inv a fd args->fp_math_guarded ge e m a->FivePIDFilteredSupport.Tracked.total ge Q(ExprState FiveCrazyfliePID.Source.f_pidUpdate a(Kdo k)e m))).
 intros a IH INV MATH;apply FivePIDFilteredSupport.Tracked.next.
 - apply PidControl.expression_control;exact MATH.
 - destruct INV as[lhs[rhs[EQ[SL PC]]]];subst a.
   assert(IM:imm_safe ge e RV(Eassign lhs rhs tfloat)m)by(eapply CallAssign.assignment_immediate;eauto).
   inversion IM;subst.
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros t next[ES|SS].
   + inversion ES;subst.
     * assert(TRANS:m'=m/\Inv(C a')fd args)by(eapply CallAssign.assignment_lred;eauto).
       destruct TRANS as[MM NEW];subst m'.
       match goal with LR:lred ge e ?sub m ?red m,HC:Csem.context LV RV ?ctx|-_=>
       assert(GUARD:atomic_math_guarded ge e m(ctx sub))by(split;[exact MATH|destruct INV as[lhs[rhs[EQ REST]]];rewrite EQ;exact I]);
       pose proof(atomic_math_lred ge e m ctx sub red m HC GUARD LR)as GM end.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW|exact(proj1 GM)].
     * assert(TRANS:m'=m/\Inv(C a')fd args)by(eapply CallAssign.assignment_rred;eauto).
       destruct TRANS as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW|].
       eapply math_rred_context;[exact H7|eapply assignment_rred_simple;eauto|exact MATH|exact H6].
     * match goal with CR:callred ge _ m ?newfd ?vs ?ret,HC:Csem.context RV RV ?ctx|-_=>assert(TRANS:newfd=fd/\vs=args/\ret=tfloat/\exists lhs,Slot lhs/\forall x,ctx x=Eassign lhs x tfloat)by(eapply CallAssign.assignment_callred;eauto)end.
       destruct TRANS as[FD[VS[TY[lhs[SL CTX]]]]];subst.
       assert(C=(fun x=>Eassign lhs x tfloat))by(apply functional_extensionality;exact CTX);subst C.
       apply CALL;[exact I|];intros mf FRAME;apply PidControl.return_to_caller_total.
       destruct(SLOT_DATA lhs SL)as[SI[TY DEN]].
       destruct(END mf FRAME)as[ms[STORE POST]].
       eapply PidAtomic.atomic_do_prefix_total with(v:=Vsingle res)(mf:=ms).
       -- cbn[atomic_expr];rewrite SI,TY;reflexivity.
       -- pose proof(SLOT_AFTER lhs mf SL FRAME)as LOAD;change(PureEval.pure_lval FiveCrazyfliePID.Execution.ge e mf lhs=Some(b,p,Full))in LOAD.
          unfold atomic_eval;rewrite TY,dec_eq_true;rewrite CallAssign.lvalue_denotations_same,LOAD;cbn[PureDenotation.pure_rval AtomicDenotation.commit typeof];rewrite same_float_cast.
          cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite zle_true by exact BOUND;rewrite STORE;reflexivity.
       -- split;[cbn[fp_math_guarded];split;[apply SLOT_MATH_AFTER;assumption|exact I]|exact I].
       -- exact POST.
     * exfalso;match goal with N:~_|-_=>apply N end;eapply CallAssign.assignment_not_stuck;eauto.
   + destruct INV as[lhs[rhs[EQ REST]]];subst a;inversion SS.
Qed.
End ASSIGN.
Print Assumptions assignment_call_prefix_total.
