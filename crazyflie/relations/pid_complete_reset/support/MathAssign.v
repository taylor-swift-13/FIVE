From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval PureProgress.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Atomic.
From FivePIDCompleteResetSupport Require Import MathContext.
Import ListNotations.
Section ASSIGN.
Variables(ge:Csem.genv)(e:env)(m:mem)(fd:Csyntax.fundef)(args:list val)(res value:float32)(b:block)(p:ptrofs).
Definition Slot(lhs:expr):Prop:=simple lhs=true/\typeof lhs=tfloat/\PureDenotation.pure_lval ge e m lhs=Some(b,p,Full).
Lemma slot_lred:forall from D a a' mf,context from LV D->from=LV->Slot(D a)->lred ge e a m a' mf->
 mf=m/\Slot(D a').
Proof.
 intros from D a a' mf CT KIND[SI[TY DEN]]RED;subst from.
 destruct(PureDenotation.pure_lred ge e a m a' mf RED)as[MM[TT[NEW EQ]]];subst mf.
 split;[reflexivity|];unfold Slot;split.
 - eapply PureDenotation.simple_context_replace;[exact CT|symmetry;exact TT|exact SI|exact NEW].
 - split;[rewrite<-(PureDenotation.context_type_eq _ _ _ CT a a'(eq_sym TT));exact TY|].
   rewrite<-(PureDenotation.pure_context_congr ge e m LV LV D CT a a'(eq_sym TT)EQ);exact DEN.
Qed.
Lemma slot_rred:forall D a a' tr mf,context RV LV D->Slot(D a)->rred ge a m tr a' mf->
 mf=m/\Slot(D a').
Proof.
 intros D a a' tr mf CT[SI[TY DEN]]RED.
 pose proof(PureDenotation.simple_context_hole _ _ _ CT a SI)as SA.
 destruct(PureDenotation.pure_rred ge e a m tr a' mf SA RED)as[MM[TR[TT[NEW EQ]]]];subst mf.
 split;[reflexivity|];unfold Slot;split.
 - eapply PureDenotation.simple_context_replace;[exact CT|symmetry;exact TT|exact SI|exact NEW].
 - split;[rewrite<-(PureDenotation.context_type_eq _ _ _ CT a a'(eq_sym TT));exact TY|].
   rewrite<-(PureDenotation.pure_context_congr ge e m RV LV D CT a a'(eq_sym TT)EQ);exact DEN.
Qed.
Definition marked(a:expr):Prop:=exists lhs rhs normalized,
 a=Eassign lhs rhs tfloat/\Slot lhs/\MathContext.pending ge e m fd args res rhs normalized/\
 typeof normalized=tfloat/\PureDenotation.pure_rval ge e m normalized=Some(Vsingle value).
Definition assign_rank(a:expr):nat:=match a with Eassign lhs rhs _=>S(Total.expr_rank lhs+MathContext.math_rank rhs)|_=>O end.
Lemma marked_immediate:forall a,marked a->imm_safe ge e RV a m.
Proof.
 intros a[lhs[rhs[norm[EQ[SLOT[PN[TY VALUE]]]]]]];subst a.
 eapply PureProgress.lift_immediate with(from:=RV)(C:=fun x=>Eassign lhs x tfloat);[constructor;constructor| |].
 - exact(MathContext.pending_nonliteral ge e m fd args res rhs norm PN).
 - exact(MathContext.pending_immediate ge e m fd args res rhs norm PN).
Qed.
Lemma marked_not_stuck:forall a,marked a->not_stuck ge e a m.
Proof.
 intros a[lhs[rhs[norm[EQ[[SI[TL LL]][PN[TN RVAL]]]]]]];subst a;intros from D sub CT EQ.
 inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
 - try subst sub;apply marked_immediate;exists lhs,rhs,norm;exact(conj eq_refl(conj(conj SI(conj TL LL))(conj PN(conj TN RVAL)))).
 - pose proof(PureProgress.big_context_hole _ _ _ H sub ge e m SI ltac:(unfold big_defined;eexists;eexists;eexists;eapply(proj2(pure_eval_big _ ge e m SI));exact LL))as BIG.
   destruct from;cbn[big_defined]in BIG.
   + destruct BIG as[bb[pp[bf V]]];eapply(proj2(PureProgress.big_immediate ge e m));exact V.
   + destruct BIG as[v V];eapply(proj1(PureProgress.big_immediate ge e m));exact V.
 - eapply MathContext.pending_not_stuck;[exact PN|exact RVAL|eassumption|reflexivity].
Qed.
Lemma erased_assignment:forall lhs normalized mf,
 Slot lhs->typeof normalized=tfloat->PureDenotation.pure_rval ge e m normalized=Some(Vsingle value)->
 Ptrofs.unsigned p+4<=Ptrofs.modulus->Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle value)=Some mf->
 atomic_eval ge e m(Eassign lhs normalized tfloat)=Some(Vsingle value,mf).
Proof.
 intros lhs normalized mf[SI[TL LL]]TN RVAL END STORE;cbn[atomic_eval];rewrite TL,dec_eq_true,LL,RVAL;unfold commit;rewrite ?TL,?TN.
 cbv[sem_cast classify_cast tfloat noattr Cexec.do_assign_loc access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite zle_true by exact END;rewrite STORE;reflexivity.
Qed.
Lemma marked_lred:forall from D sub sub' mf,context from RV D->from=LV->lred ge e sub m sub' mf->marked(D sub)->
 mf=m/\marked(D sub')/\(assign_rank(D sub')<assign_rank(D sub))%nat.
Proof.
 intros from D sub sub' mf CT KIND RED[lhs[rhs[norm[EQ[SLOT[PN[TN RVAL]]]]]]];subst from.
 inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst;clear EQ.
 - destruct(slot_lred LV C sub sub' mf H eq_refl SLOT RED)as[MM NEW];subst mf.
   split;[reflexivity|];split.
   + exists(C sub'),rhs,norm;auto.
   + cbn[assign_rank];pose proof(Total.simple_rank_context LV LV C H sub sub'(proj1 SLOT)(Total.simple_rank_lred _ _ _ _ _ _ RED));lia.
 - destruct(MathContext.pending_lred ge e m fd args res _ _ PN LV C sub sub' mf H eq_refl eq_refl RED)as[MM[norm'[PN'[TY DEN]]]];subst mf.
   split;[reflexivity|];split.
   + exists lhs,(C sub'),norm';split;[reflexivity|];split;[exact SLOT|];split;[exact PN'|];split;[rewrite TY;exact TN|rewrite<-DEN;exact RVAL].
   + cbn[assign_rank];pose proof(MathContext.pending_lred_rank ge e m fd args res _ _ PN LV C sub sub' m H eq_refl eq_refl RED);lia.
Qed.
Lemma marked_rred:forall D sub sub' tr mf,context RV RV D->rred ge sub m tr sub' mf->marked(D sub)->
 mf=m/\marked(D sub')/\(assign_rank(D sub')<assign_rank(D sub))%nat.
Proof.
 intros D sub sub' tr mf CT RED[lhs[rhs[norm[EQ[SLOT[PN[TN RVAL]]]]]]].
 inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
 - inversion RED;subst;try discriminate;try(match goal with H:Eassign _ _ _=Eassign _ _ _|-_=>inversion H;subst;clear H end);exfalso;eapply MathContext.pending_not_value;[exact PN|reflexivity].
 - destruct(slot_rred C sub sub' tr mf H SLOT RED)as[MM NEW];subst mf.
   split;[reflexivity|];split.
   + exists(C sub'),rhs,norm;auto.
   + cbn[assign_rank];pose proof(PureDenotation.simple_context_hole _ _ _ H sub(proj1 SLOT))as SA;
     pose proof(Total.simple_rank_context RV LV C H sub sub'(proj1 SLOT)(Total.simple_rank_rred ge sub m tr sub' m SA RED));lia.
 - destruct(MathContext.pending_rred ge e m fd args res _ _ PN C sub sub' tr mf H eq_refl RED)as[MM[norm'[PN'[TY DEN]]]];subst mf.
   split;[reflexivity|];split.
   + exists lhs,(C sub'),norm';split;[reflexivity|];split;[exact SLOT|];split;[exact PN'|];split;[rewrite TY;exact TN|rewrite<-DEN;exact RVAL].
   + cbn[assign_rank];pose proof(MathContext.pending_rred_rank ge e m fd args res _ _ PN C sub sub' tr m H eq_refl RED);lia.
Qed.
Lemma marked_callred:forall D sub fd0 args0 ty0 ms,
 context RV RV D->callred ge sub m fd0 args0 ty0->marked(D sub)->
 Ptrofs.unsigned p+4<=Ptrofs.modulus->Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle value)=Some ms->
 fd0=fd/\args0=args/\ty0=tfloat/\atomic_expr(D(Eval(Vsingle res)tfloat))=true/\
 atomic_eval ge e m(D(Eval(Vsingle res)tfloat))=Some(Vsingle value,ms).
Proof.
 intros D sub fd0 args0 ty0 ms CT CR[lhs[rhs[norm[EQ[SLOT[PN[TN RVAL]]]]]]]BOUND STORE.
 inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
 - inversion CR;subst;discriminate.
 - pose proof(PureDenotation.simple_context_hole _ _ _ H sub(proj1 SLOT))as SIMPLE;inversion CR;subst;discriminate.
 - destruct(MathContext.pending_callred ge e m fd args res _ _ PN C sub fd0 args0 ty0 H eq_refl CR)as[FD[ARGS[TY[SI[TT DEN]]]]].
   split;[exact FD|];split;[exact ARGS|];split;[exact TY|];split.
   + cbn[atomic_expr];rewrite(proj1 SLOT),(proj1(proj2 SLOT)),SI;reflexivity.
   + eapply erased_assignment;[exact SLOT|rewrite TT;exact TN|exact(eq_trans(eq_sym DEN)RVAL)|exact BOUND|exact STORE].
Qed.
Theorem marked_assignment_total:forall Q f k a ms,
 marked a->Ptrofs.unsigned p+4<=Ptrofs.modulus->Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle value)=Some ms->
 (forall base,Total.total ge Q(Returnstate(Vsingle res)base m)->Total.total ge Q(Callstate fd args base m))->
 Total.total ge Q(State f Sskip k e ms)->Total.total ge Q(ExprState f a(Kdo k)e m).
Proof.
 intros Q f k.
 apply(well_founded_induction(well_founded_ltof _ assign_rank)(fun a=>forall ms,
 marked a->Ptrofs.unsigned p+4<=Ptrofs.modulus->Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle value)=Some ms->
 (forall base,Total.total ge Q(Returnstate(Vsingle res)base m)->Total.total ge Q(Callstate fd args base m))->
 Total.total ge Q(State f Sskip k e ms)->Total.total ge Q(ExprState f a(Kdo k)e m))).
 intros a IH ms MARK BOUND STORE CALL END;apply Total.total_next.
 - pose proof(marked_immediate _ MARK)as IM;inversion IM;subst.
   + destruct MARK as[lhs[rhs[norm[EQ REST]]]];discriminate.
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros tr next[ES|SS].
   + inversion ES;subst.
     * match goal with LR:lred ge e ?sub m ?sub' ?mf,CT:Csem.context LV RV ?D|-_=>
        destruct(marked_lred LV D sub sub' mf CT eq_refl LR MARK)as[MM[NEW RK]]end.
       subst m';eapply IH;[exact RK|exact NEW|exact BOUND|exact STORE|exact CALL|exact END].
     * match goal with RR:rred ge ?sub m tr ?sub' ?mf,CT:Csem.context RV RV ?D|-_=>
        destruct(marked_rred D sub sub' tr mf CT RR MARK)as[MM[NEW RK]]end.
       subst m';eapply IH;[exact RK|exact NEW|exact BOUND|exact STORE|exact CALL|exact END].
     * match goal with CR:callred ge ?sub m ?fd0 ?args0 ?ty0,CT:Csem.context RV RV ?D|-_=>
        destruct(marked_callred D sub fd0 args0 ty0 ms CT CR MARK BOUND STORE)as[FD[ARGS[TY[AT EV]]]]end.
       subst;apply CALL;apply Control.return_to_caller_total.
       eapply atomic_do_prefix_total;[exact AT|exact EV|exact END].
     * exfalso;match goal with N:~imm_safe _ _ _ _ _,CT:Csem.context _ _ _|-_=>apply N;eapply marked_not_stuck;[exact MARK|exact CT|reflexivity]end.
   + destruct MARK as[lhs[rhs[norm[EQ REST]]]];subst a;inversion SS.
Qed.
Print Assumptions marked_assignment_total.
End ASSIGN.
