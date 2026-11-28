From Stdlib Require Import List ZArith Lia Bool FunctionalExtensionality.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval PureProgress.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From PprzTrigInitSupport Require Import Control.
Import ListNotations.
Lemma simple_lred_context:forall ge e m from D a a' mf,
 context from RV D->from=LV->simple(D a)=true->lred ge e a m a' mf->
 mf=m /\ simple(D a')=true /\ typeof(D a')=typeof(D a) /\
 PureDenotation.pure_rval ge e m(D a)=PureDenotation.pure_rval ge e m(D a').
Proof.
 intros ge e m from D a a' mf CT KIND SI RED;subst from.
 destruct(PureDenotation.pure_lred ge e a m a' mf RED)as[MM[TY[SA EQ]]];subst mf.
 split;[reflexivity|];split.
 - eapply PureDenotation.simple_context_replace;[exact CT|symmetry;exact TY|exact SI|exact SA].
 - split;[eapply PureDenotation.context_type_eq;[exact CT|exact TY]|].
   exact(PureDenotation.pure_context_congr ge e m LV RV D CT a a'(eq_sym TY)EQ).
Qed.
Lemma simple_rred_context:forall ge e m D a a' tr mf,
 context RV RV D->simple(D a)=true->rred ge a m tr a' mf->
 mf=m /\ tr=E0 /\ simple(D a')=true /\ typeof(D a')=typeof(D a) /\
 PureDenotation.pure_rval ge e m(D a)=PureDenotation.pure_rval ge e m(D a').
Proof.
 intros ge e m D a a' tr mf CT SI RED.
 pose proof(PureDenotation.simple_context_hole _ _ _ CT a SI)as SA.
 destruct(PureDenotation.pure_rred ge e a m tr a' mf SA RED)as[MM[TR[TY[NEW EQ]]]];subst mf tr.
 split;[reflexivity|];split;[reflexivity|];split.
 - eapply PureDenotation.simple_context_replace;[exact CT|symmetry;exact TY|exact SI|exact NEW].
 - split;[eapply PureDenotation.context_type_eq;[exact CT|exact TY]|].
   exact(PureDenotation.pure_context_congr ge e m RV RV D CT a a'(eq_sym TY)EQ).
Qed.
Fixpoint math_rank(a:expr):nat:=match a with
 |Ecall _ _ _=>S(CallPrefix.call_rank a)
 |Ebinop _ lhs rhs _=>S(math_rank lhs+math_rank rhs)
 |_=>Total.expr_rank a end.
Lemma math_rank_simple:forall a,simple a=true->math_rank a=Total.expr_rank a.
Proof. induction a;cbn[simple math_rank Total.expr_rank];intros SI;try reflexivity;try discriminate;apply andb_true_iff in SI;destruct SI as[L R];rewrite(IHa1 L),(IHa2 R);reflexivity. Qed.
Lemma math_rank_call:forall ge e m a fd args ty,CallPrefix.pure_call ge e m a fd args ty->math_rank a=S(CallPrefix.call_rank a).
Proof. intros ge e m a fd args ty[rf[ar[vf[vs[EQ REST]]]]];subst a;reflexivity. Qed.
Section RESIDUAL.
Variables(ge:Csem.genv)(e:env)(m:mem)(fd:Csyntax.fundef)(args:list val)(res:float32).
Inductive pending:expr->expr->Prop:=
 |pending_call:forall call,CallPrefix.pure_call ge e m call fd args tfloat->pending call(Eval(Vsingle res)tfloat)
 |pending_left:forall op a normalized b ty,pending a normalized->simple b=true->
 pending(Ebinop op a b ty)(Ebinop op normalized b ty)
 |pending_right:forall op a b normalized ty,simple a=true->pending b normalized->
 pending(Ebinop op a b ty)(Ebinop op a normalized ty).
Lemma pending_simple:forall a normalized,pending a normalized->simple normalized=true.
Proof. induction 1;cbn;auto;rewrite IHpending,H0||rewrite H,IHpending;reflexivity. Qed.
Lemma pending_type:forall a normalized,pending a normalized->typeof a=typeof normalized.
Proof. induction 1;try reflexivity;destruct H as[rf[ar[vf[vs[EQ REST]]]]];subst call;reflexivity. Qed.
Lemma pending_not_value:forall a normalized,pending a normalized->forall v ty,a<>Eval v ty.
Proof. induction 1;intros;try discriminate;destruct H as[rf[ar[vf[vs[EQ REST]]]]];subst call;discriminate. Qed.
Lemma pending_lred:forall a normalized,pending a normalized->forall from D sub sub' mf,
 context from RV D->from=LV->a=D sub->lred ge e sub m sub' mf->
 mf=m /\ exists normalized',pending(D sub')normalized' /\
 typeof normalized'=typeof normalized /\
 PureDenotation.pure_rval ge e m normalized=PureDenotation.pure_rval ge e m normalized'.
Proof.
 intros a normalized P;induction P as[call PC|op a normalized b ty P IH SB|op a b normalized ty SA P IH];intros from D sub sub' mf CT KIND EQ RED.
 - rewrite EQ in PC;destruct(CallPrefix.call_lred ge e m from D sub sub' mf fd args tfloat CT KIND RED PC)as[MM[NEW RK]].
   subst mf;split;[reflexivity|];exists(Eval(Vsingle res)tfloat);split;[constructor;exact NEW|auto].
 - subst from;inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst;clear EQ.
   + match goal with C0:Csem.context LV RV ?CC|-_=>
      destruct(IH LV CC sub sub' mf C0 eq_refl eq_refl RED)as[MM[norm[PN[TY DEN]]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_left;[exact PN|exact SB]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
   + match goal with C0:Csem.context LV RV ?CC|-_=>
      destruct(simple_lred_context ge e m LV CC sub sub' mf C0 eq_refl SB RED)as[MM[NEW[TY DEN]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_left;[exact P|exact NEW]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
 - subst from;inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst;clear EQ.
   + match goal with C0:Csem.context LV RV ?CC|-_=>
      destruct(simple_lred_context ge e m LV CC sub sub' mf C0 eq_refl SA RED)as[MM[NEW[TY DEN]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_right;[exact NEW|exact P]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
   + match goal with C0:Csem.context LV RV ?CC|-_=>
      destruct(IH LV CC sub sub' mf C0 eq_refl eq_refl RED)as[MM[norm[PN[TY DEN]]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_right;[exact SA|exact PN]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
Qed.
Lemma pending_rred:forall a normalized,pending a normalized->forall D sub sub' tr mf,
 context RV RV D->a=D sub->rred ge sub m tr sub' mf->
 mf=m /\ exists normalized',pending(D sub')normalized' /\
 typeof normalized'=typeof normalized /\
 PureDenotation.pure_rval ge e m normalized=PureDenotation.pure_rval ge e m normalized'.
Proof.
 intros a normalized P;induction P as[call PC|op a normalized b ty P IH SB|op a b normalized ty SA P IH];intros D sub sub' tr mf CT EQ RED.
 - rewrite EQ in PC;destruct(CallPrefix.call_rred ge e m D sub sub' mf tr fd args tfloat CT RED PC)as[MM[NEW RK]].
   subst mf.
   split;[reflexivity|];exists(Eval(Vsingle res)tfloat);split;[constructor;exact NEW|auto].
 - inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + inversion RED;subst;try discriminate;try(match goal with H:Ebinop _ _ _ _=Ebinop _ _ _ _|-_=>inversion H;subst;clear H end);exfalso;eapply pending_not_value;[exact P|reflexivity].
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(IH CC sub sub' tr mf C0 eq_refl RED)as[MM[norm[PN[TY DEN]]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_left;[exact PN|exact SB]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(simple_rred_context ge e m CC sub sub' tr mf C0 SB RED)as[MM[TR[NEW[TY DEN]]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_left;[exact P|exact NEW]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
 - inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + inversion RED;subst;try discriminate;try(match goal with H:Ebinop _ _ _ _=Ebinop _ _ _ _|-_=>inversion H;subst;clear H end);exfalso;eapply pending_not_value;[exact P|reflexivity].
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(simple_rred_context ge e m CC sub sub' tr mf C0 SA RED)as[MM[TR[NEW[TY DEN]]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_right;[exact NEW|exact P]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(IH CC sub sub' tr mf C0 eq_refl RED)as[MM[norm[PN[TY DEN]]]] end.
     subst mf;split;[reflexivity|];eexists;split;[apply pending_right;[exact SA|exact PN]|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TY;reflexivity.
Qed.
Lemma pending_callred:forall a normalized,pending a normalized->forall D sub fd0 args0 ty0,
 context RV RV D->a=D sub->callred ge sub m fd0 args0 ty0->
 fd0=fd /\ args0=args /\ ty0=tfloat /\ simple(D(Eval(Vsingle res)tfloat))=true /\
 typeof(D(Eval(Vsingle res)tfloat))=typeof normalized /\
 PureDenotation.pure_rval ge e m normalized=PureDenotation.pure_rval ge e m(D(Eval(Vsingle res)tfloat)).
Proof.
 intros a normalized P;induction P as[call PC|op a normalized b ty P IH SB|op a b normalized ty SA P IH];intros D sub fd0 args0 ty0 CT EQ CR.
 - rewrite EQ in PC;destruct(CallPrefix.call_callred ge e m D sub fd0 args0 ty0 fd args tfloat CT CR PC)as[FD[ARGS[TY DC]]].
   rewrite(DC(Eval(Vsingle res)tfloat));repeat split;assumption||reflexivity.
 - inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + inversion CR;subst;discriminate.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(IH CC sub fd0 args0 ty0 C0 eq_refl CR)as[FD[ARGS[TY[SI[TT DEN]]]]] end.
     split;[exact FD|];split;[exact ARGS|];split;[exact TY|];split;[cbn;rewrite SI,SB;reflexivity|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TT;reflexivity.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      pose proof(PureDenotation.simple_context_hole _ _ _ C0 sub SB)as SIMPLE end.
     inversion CR;subst;discriminate.
 - inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + inversion CR;subst;discriminate.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      pose proof(PureDenotation.simple_context_hole _ _ _ C0 sub SA)as SIMPLE end.
     inversion CR;subst;discriminate.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(IH CC sub fd0 args0 ty0 C0 eq_refl CR)as[FD[ARGS[TY[SI[TT DEN]]]]] end.
     split;[exact FD|];split;[exact ARGS|];split;[exact TY|];split;[cbn;rewrite SA,SI;reflexivity|];split;[reflexivity|].
     cbn[PureDenotation.pure_rval];rewrite DEN,TT;reflexivity.
Qed.
Lemma pending_nonliteral:forall a normalized,pending a normalized->literal RV a=false.
Proof. intros a normalized P;destruct a;try reflexivity;exfalso;eapply pending_not_value;[exact P|reflexivity]. Qed.
Lemma pending_immediate:forall a normalized,pending a normalized->imm_safe ge e RV a m.
Proof.
 induction 1.
 - eapply CallPrefix.call_immediate;exact H.
 - eapply PureProgress.lift_immediate with(from:=RV)(C:=fun x=>Ebinop op x b ty).
   + constructor;constructor.
   + eapply pending_nonliteral;exact H.
   + exact IHpending.
 - eapply PureProgress.lift_immediate with(from:=RV)(C:=fun x=>Ebinop op a x ty).
   + constructor;constructor.
   + eapply pending_nonliteral;exact H0.
   + exact IHpending.
Qed.
Lemma pending_not_stuck:forall a normalized,pending a normalized->forall value,
 PureDenotation.pure_rval ge e m normalized=Some value->not_stuck ge e a m.
Proof.
 intros a normalized P;induction P as[call PC|op a normalized b ty P IH SB|op a b normalized ty SA P IH];intros value VALUE from D sub CT EQ.
 - eapply CallPrefix.pure_call_not_stuck;[exact PC|exact CT|exact EQ].
 - cbn[PureDenotation.pure_rval]in VALUE.
   destruct(PureDenotation.pure_rval ge e m normalized)as[vn|]eqn:N;try discriminate.
   destruct(PureDenotation.pure_rval ge e m b)as[vb|]eqn:B;try discriminate.
   inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + try subst sub;apply pending_immediate with(normalized:=Ebinop op normalized b ty);apply pending_left;assumption.
   + eapply IH;[reflexivity|eassumption|reflexivity].
   + eapply PureProgress.pure_not_stuck;[exact SB|exact B|eassumption|reflexivity].
 - cbn[PureDenotation.pure_rval]in VALUE.
   destruct(PureDenotation.pure_rval ge e m a)as[va|]eqn:A;try discriminate.
   destruct(PureDenotation.pure_rval ge e m normalized)as[vn|]eqn:N;try discriminate.
   inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + try subst sub;apply pending_immediate with(normalized:=Ebinop op a normalized ty);apply pending_right;assumption.
   + eapply PureProgress.pure_not_stuck;[exact SA|exact A|eassumption|reflexivity].
   + eapply IH;[reflexivity|eassumption|reflexivity].
Qed.
Lemma pending_lred_rank:forall a normalized,pending a normalized->forall from D sub sub' mf,
 context from RV D->from=LV->a=D sub->lred ge e sub m sub' mf->
 (math_rank(D sub')<math_rank a)%nat.
Proof.
 intros a normalized P;induction P as[call PC|op a normalized b ty P IH SB|op a b normalized ty SA P IH];intros from D sub sub' mf CT KIND EQ RED.
 - rewrite EQ in PC;destruct(CallPrefix.call_lred ge e m from D sub sub' mf fd args tfloat CT KIND RED PC)as[MM[NEW RK]].
   subst mf;rewrite EQ,(math_rank_call _ _ _ _ _ _ _ PC),(math_rank_call _ _ _ _ _ _ _ NEW);lia.
 - subst from;inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst;clear EQ.
   + match goal with C0:Csem.context LV RV ?CC|-_=>pose proof(IH LV CC sub sub' mf C0 eq_refl eq_refl RED)as RK end;cbn[math_rank];lia.
   + match goal with C0:Csem.context LV RV ?CC|-_=>
      destruct(simple_lred_context ge e m LV CC sub sub' mf C0 eq_refl SB RED)as[MM[NEW[TY DEN]]];
      pose proof(Total.simple_rank_context LV RV CC C0 sub sub' SB(Total.simple_rank_lred _ _ _ _ _ _ RED))as RK end.
     cbn[math_rank];rewrite(math_rank_simple _ SB),(math_rank_simple _ NEW);lia.
 - subst from;inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst;clear EQ.
   + match goal with C0:Csem.context LV RV ?CC|-_=>
      destruct(simple_lred_context ge e m LV CC sub sub' mf C0 eq_refl SA RED)as[MM[NEW[TY DEN]]];
      pose proof(Total.simple_rank_context LV RV CC C0 sub sub' SA(Total.simple_rank_lred _ _ _ _ _ _ RED))as RK end.
     cbn[math_rank];rewrite(math_rank_simple _ SA),(math_rank_simple _ NEW);lia.
   + match goal with C0:Csem.context LV RV ?CC|-_=>pose proof(IH LV CC sub sub' mf C0 eq_refl eq_refl RED)as RK end;cbn[math_rank];lia.
Qed.
Lemma pending_rred_rank:forall a normalized,pending a normalized->forall D sub sub' tr mf,
 context RV RV D->a=D sub->rred ge sub m tr sub' mf->
 (math_rank(D sub')<math_rank a)%nat.
Proof.
 intros a normalized P;induction P as[call PC|op a normalized b ty P IH SB|op a b normalized ty SA P IH];intros D sub sub' tr mf CT EQ RED.
 - rewrite EQ in PC;destruct(CallPrefix.call_rred ge e m D sub sub' mf tr fd args tfloat CT RED PC)as[MM[NEW RK]].
   subst mf;rewrite EQ,(math_rank_call _ _ _ _ _ _ _ PC),(math_rank_call _ _ _ _ _ _ _ NEW);lia.
 - inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + inversion RED;subst;try discriminate;try(match goal with H:Ebinop _ _ _ _=Ebinop _ _ _ _|-_=>inversion H;subst;clear H end);exfalso;eapply pending_not_value;[exact P|reflexivity].
   + match goal with C0:Csem.context RV RV ?CC|-_=>pose proof(IH CC sub sub' tr mf C0 eq_refl RED)as RK end;cbn[math_rank];lia.
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(simple_rred_context ge e m CC sub sub' tr mf C0 SB RED)as[MM[TR[NEW[TY DEN]]]];
      pose proof(PureDenotation.simple_context_hole _ _ _ C0 sub SB)as SUB;
      pose proof(Total.simple_rank_context RV RV CC C0 sub sub' SB(Total.simple_rank_rred ge sub m tr sub' mf SUB RED))as RK end.
     cbn[math_rank];rewrite(math_rank_simple _ SB),(math_rank_simple _ NEW);lia.
 - inversion CT;subst;try(cbn in EQ);try discriminate;try(inversion EQ;subst;clear EQ).
   + inversion RED;subst;try discriminate;try(match goal with H:Ebinop _ _ _ _=Ebinop _ _ _ _|-_=>inversion H;subst;clear H end);exfalso;eapply pending_not_value;[exact P|reflexivity].
   + match goal with C0:Csem.context RV RV ?CC|-_=>
      destruct(simple_rred_context ge e m CC sub sub' tr mf C0 SA RED)as[MM[TR[NEW[TY DEN]]]];
      pose proof(PureDenotation.simple_context_hole _ _ _ C0 sub SA)as SUB;
      pose proof(Total.simple_rank_context RV RV CC C0 sub sub' SA(Total.simple_rank_rred ge sub m tr sub' mf SUB RED))as RK end.
     cbn[math_rank];rewrite(math_rank_simple _ SA),(math_rank_simple _ NEW);lia.
   + match goal with C0:Csem.context RV RV ?CC|-_=>pose proof(IH CC sub sub' tr mf C0 eq_refl RED)as RK end;cbn[math_rank];lia.
Qed.
Theorem pending_prefix_total:forall Q f k a normalized value,
 pending a normalized->PureDenotation.pure_rval ge e m normalized=Some value->
 (forall base,Total.total ge Q(Returnstate(Vsingle res)base m)->Total.total ge Q(Callstate fd args base m))->
 Total.total ge Q(ExprState f(Eval value(typeof normalized))k e m)->
 Total.total ge Q(ExprState f a k e m).
Proof.
 intros Q f k.
 apply(well_founded_induction(well_founded_ltof _ math_rank)(fun a=>forall normalized value,
 pending a normalized->PureDenotation.pure_rval ge e m normalized=Some value->
 (forall base,Total.total ge Q(Returnstate(Vsingle res)base m)->Total.total ge Q(Callstate fd args base m))->
 Total.total ge Q(ExprState f(Eval value(typeof normalized))k e m)->
 Total.total ge Q(ExprState f a k e m))).
 intros a IH normalized value P VALUE CALL END;apply Total.total_next.
 - pose proof(pending_immediate _ _ P)as IM;inversion IM;subst.
   + exfalso;eapply pending_not_value;[exact P|reflexivity].
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros tr next[ES|SS].
   + inversion ES;subst.
     * match goal with LR:lred ge e ?sub m ?sub' ?mf,CT:Csem.context LV RV ?D|-_=>
        pose proof(pending_lred_rank _ _ P LV D sub sub' mf CT eq_refl eq_refl LR)as RK;
        destruct(pending_lred _ _ P LV D sub sub' mf CT eq_refl eq_refl LR)as[MM[norm[PN[TY DEN]]]] end.
       subst m';eapply IH with(normalized:=norm)(value:=value);[exact RK|exact PN|rewrite<-DEN;exact VALUE|exact CALL|rewrite TY;exact END].
     * match goal with RR:rred ge ?sub m tr ?sub' ?mf,CT:Csem.context RV RV ?D|-_=>
        pose proof(pending_rred_rank _ _ P D sub sub' tr mf CT eq_refl RR)as RK;
        destruct(pending_rred _ _ P D sub sub' tr mf CT eq_refl RR)as[MM[norm[PN[TY DEN]]]] end.
       subst m';eapply IH with(normalized:=norm)(value:=value);[exact RK|exact PN|rewrite<-DEN;exact VALUE|exact CALL|rewrite TY;exact END].
     * match goal with CR:callred ge ?sub m ?fd0 ?args0 ?ty0,CT:Csem.context RV RV ?D|-_=>
        destruct(pending_callred _ _ P D sub fd0 args0 ty0 CT eq_refl CR)as[FD[ARGS[TY[SI[TT DEN]]]]] end.
       subst;apply CALL;apply Control.return_to_caller_total.
       eapply Total.pure_prefix_total with(v:=value);[exact SI|exact(eq_trans(eq_sym DEN)VALUE)|rewrite TT;exact END].
     * exfalso;match goal with N:~imm_safe _ _ _ _ _,CT:Csem.context _ _ _|-_=>
        apply N;eapply pending_not_stuck;[exact P|exact VALUE|exact CT|reflexivity]end.
   + destruct P as[call PC|op lhs lhsn rhs ty PP SB|op lhs rhs rhsn ty SA PP].
     * destruct PC as[rf[ar[vf[vs[EQ REST]]]]];subst call;inversion SS.
     * inversion SS.
     * inversion SS.
Qed.
Print Assumptions pending_prefix_total.
End RESIDUAL.
