From Stdlib Require Import List ZArith Lia Wellfounded FunctionalExtensionality.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PlainCore PureEval PureProgress.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveQuatLagrangeProof Require Import QuatMemory Atomic.
Import ListNotations.
Local Open Scope Z_scope.
Module QS:=FiveQuatLagrange.Source.
Module QE:=FiveQuatLagrange.Execution.
Definition half:=Float.of_bits(Int64.repr 4602678819172646912).
Definition one:Csyntax.expr:=Csyntax.Eval(Vint(Int.repr 1))tint.
Definition halfneg:Csyntax.expr:=Eunop Oneg(Csyntax.Eval(Vfloat half)tdouble)tdouble.
Section PREFIX.
Variables(e:env)(m:mem)(kb:block)(kval:float32)(cb:block).
Hypotheses(KLOOK:e!QS._K_LAGRANGE=Some(kb,tfloat))
 (KLOAD:Mem.load Mfloat32 m kb 0=Some(Vsingle kval))
 (CLOOK:e!QS._c=Some(cb,tfloat)).
Inductive KSide:expr->Prop:=
| ks_var:KSide(Evalof(Evar QS._K_LAGRANGE tfloat)tfloat)
| ks_loc:KSide(Evalof(Eloc kb Ptrofs.zero Full tfloat)tfloat)
| ks_val:KSide(Csyntax.Eval(Vsingle kval)tfloat).
Inductive HSide:expr->Prop:=
| hs_neg:HSide halfneg
| hs_val:HSide(Csyntax.Eval(Vfloat(Float.neg half))tdouble).
Inductive Slot:expr->Prop:=
| slot_var:Slot(Evar QS._c tfloat)
| slot_loc:Slot(Eloc cb Ptrofs.zero Full tfloat).
Lemma k_data:forall a,KSide a->simple a=true/\typeof a=tfloat/\
 forall mf,Frame m mf->pure_rval QE.ge e mf a=Some(Vsingle kval).
Proof.
 intros a A;destruct A;split;[reflexivity| |reflexivity| |reflexivity|];
 split;try reflexivity;intros mf F.
 - eapply FiveGuidanceSoftwareProof.LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto.
   rewrite(frame_load _ _ F);[exact KLOAD|eapply Mem.load_valid_access;eauto].
 - cbn[pure_rval pure_lval typeof];rewrite dec_eq_true.
   cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
   rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia).
   rewrite(frame_load _ _ F);[rewrite KLOAD;reflexivity|eapply Mem.load_valid_access;eauto].
Qed.
Lemma h_data:forall a,HSide a->simple a=true/\typeof a=tdouble/\
 forall mf,pure_rval QE.ge e mf a=Some(Vfloat(Float.neg half)).
Proof. intros a A;destruct A;repeat split;reflexivity. Qed.
Lemma slot_data:forall a,Slot a->simple a=true/\typeof a=tfloat/\
 forall mf,pure_lval QE.ge e mf a=Some(cb,Ptrofs.zero,Full).
Proof. intros a A;destruct A;repeat split;try reflexivity;intros;cbn[pure_lval];rewrite CLOOK,dec_eq_true;reflexivity. Qed.
Lemma k_lred:forall from C a a' mf,
 KSide(C a)->context from RV C->from=LV->lred QE.ge e a m a' mf->
 mf=m/\KSide(C a').
Proof.
 intros from C a a' mf KS CT EQ LR;subst from;inversion KS;subst.
 all:inversion CT;subst;cbn in *;try discriminate.
 all:try match goal with H:Csem.context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion LR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;try rewrite KLOOK in *;try congruence.
 all:repeat match goal with H:Some _=Some _ |- _=>inversion H;clear H;subst end.
 all:split;[reflexivity|constructor].
Qed.
Lemma k_rred:forall C a a' tr mf,
 KSide(C a)->context RV RV C->rred QE.ge a m tr a' mf->
 mf=m/\KSide(C a').
Proof.
 intros C a a' tr mf KS CT RR;inversion KS;subst.
 all:inversion CT;subst;cbn in *;try discriminate.
 all:try match goal with H:Csem.context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion RR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;try discriminate.
 all:try match goal with H:deref_loc _ _ _ _ _ _ _ _ |- _=>inversion H;subst;try discriminate end.
 all:cbn[access_mode tfloat noattr]in *;try match goal with H:By_value _=By_value _ |- _=>inversion H;clear H;subst end.
 all:cbn[Mem.loadv]in *;rewrite ?Ptrofs.unsigned_zero in *;rewrite ?zle_true in * by(change(4<=18446744073709551616);lia);
 try rewrite KLOAD in *.
 all:repeat match goal with H:Some _=Some _ |- _=>inversion H;clear H;subst end.
 all:split;[reflexivity|constructor].
Qed.
Lemma h_lred:forall from C a a' mf,
 HSide(C a)->context from RV C->from=LV->lred QE.ge e a m a' mf->
 mf=m/\HSide(C a').
Proof.
 intros from C a a' mf HS CT EQ LR;subst from;inversion HS;subst.
 all:inversion CT;subst;cbn[halfneg]in *;try discriminate.
 all:try match goal with H:Csem.context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion LR.
Qed.
Lemma h_rred:forall C a a' tr mf,
 HSide(C a)->context RV RV C->rred QE.ge a m tr a' mf->
 mf=m/\HSide(C a').
Proof.
 intros C a a' tr mf HS CT RR;inversion HS;subst.
 all:inversion CT;subst;cbn[halfneg]in *;try discriminate.
 all:try match goal with H:Csem.context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion RR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;cbn[sem_unary_operation sem_neg classify_neg tdouble]in *;try discriminate.
 all:try match goal with H:Some _=Some _ |- _=>inversion H;subst end.
 all:repeat match goal with H:Some _=Some _ |- _=>inversion H;clear H;subst end.
 all:split;[reflexivity|constructor].
Qed.
Lemma slot_lred:forall from C a a' mf,
 Slot(C a)->context from LV C->from=LV->lred QE.ge e a m a' mf->
 mf=m/\Slot(C a').
Proof.
 intros from C a a' mf SL CT EQ LR;subst from;inversion SL;subst;
 inversion CT;subst;cbn in *;try discriminate;inversion LR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;try rewrite CLOOK in *;try congruence.
 all:repeat match goal with H:Some _=Some _ |- _=>inversion H;clear H;subst end.
 split;[reflexivity|constructor].
Qed.
Lemma slot_rred:forall C a a' tr mf,
 Slot(C a)->context RV LV C->rred QE.ge a m tr a' mf->
 mf=m/\Slot(C a').
Proof. intros C a a' tr mf SL CT RR;inversion SL;subst;inversion CT;cbn in *;discriminate. Qed.
Variables(fd:Csyntax.fundef)(args:list val).
Inductive Waiting:expr->type->Prop:=
| w_call:forall rf ar,CallPrefix.pure_call QE.ge e m(Ecall rf ar tfloat)fd args tfloat->
 Waiting(Ecall rf ar tfloat)tfloat
| w_sub:forall a,Waiting a tfloat->Waiting(Ebinop Osub one a tfloat)tfloat
| w_mul:forall ks a,KSide ks->Waiting a tfloat->Waiting(Ebinop Omul ks a tfloat)tfloat
| w_div:forall a hs,Waiting a tfloat->HSide hs->Waiting(Ebinop Odiv a hs tdouble)tdouble.
Lemma waiting_type:forall a ty,Waiting a ty->typeof a=ty.
Proof. intros a ty W;destruct W;reflexivity. Qed.
Lemma waiting_simple:forall a ty,Waiting a ty->simple a=false.
Proof. intros a ty W;induction W;cbn[simple];rewrite ?IHW;try reflexivity;destruct(k_data _ H)as[S _];rewrite S;reflexivity. Qed.
Lemma waiting_immediate:forall a ty,Waiting a ty->imm_safe QE.ge e RV a m.
Proof.
 intros a ty W;induction W.
 - eapply call_immediate;eauto.
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Osub one x tfloat);[constructor;constructor|rewrite(waiting_simple _ _ W);reflexivity|exact IHW].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Omul ks x tfloat);[constructor;constructor|rewrite(waiting_simple _ _ W);reflexivity|exact IHW].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Odiv x hs tdouble);[constructor;constructor|rewrite(waiting_simple _ _ W);reflexivity|exact IHW].
Qed.

Lemma literal_lred_absurd:forall from C a a' mf v ty,
 context from RV C->from=LV->C a=Csyntax.Eval v ty->lred QE.ge e a m a' mf->False.
Proof. intros from C a a' mf v ty CT EQ EX LR;subst from;inversion CT;discriminate. Qed.
Lemma literal_rred_absurd:forall C a a' tr mf v ty,
 context RV RV C->C a=Csyntax.Eval v ty->rred QE.ge a m tr a' mf->False.
Proof. intros C a a' tr mf v ty CT EX RR;inversion CT;cbn in EX;try discriminate;subst a;inversion RR. Qed.
Lemma waiting_lred:forall a ty,Waiting a ty->forall from C sub sub' mf,
 context from RV C->from=LV->a=C sub->lred QE.ge e sub m sub' mf->
 mf=m/\Waiting(C sub')ty.
Proof.
 intros a ty W;induction W;intros from C sub sub' mf CT KIND EX LR.
 - destruct(call_lred QE.ge e m from C sub sub' mf fd args tfloat CT KIND LR ltac:(rewrite<-EX;exact H))as[MM[PC R]].
   split;[exact MM|];destruct PC as[rf'[ar'[vf[vs[EQ REST]]]]];rewrite EQ;constructor;exists rf',ar',vf,vs;auto.
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;exfalso;eapply literal_lred_absurd;[exact H|exact KIND|reflexivity|exact LR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H KIND eq_refl LR)as[MM WW];split;[exact MM|constructor;exact WW].
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;destruct(k_lred _ _ _ _ _ H H0 KIND LR)as[MM KS];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 KIND eq_refl LR)as[MM WW];split;[exact MM|constructor;assumption].
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 KIND eq_refl LR)as[MM WW];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(h_lred _ _ _ _ _ H H0 KIND LR)as[MM HS];split;[exact MM|constructor;assumption].
Qed.
Lemma waiting_rred:forall a ty,Waiting a ty->forall C sub sub' tr mf,
 context RV RV C->a=C sub->rred QE.ge sub m tr sub' mf->
 mf=m/\Waiting(C sub')ty.
Proof.
 intros a ty W;induction W;intros C sub sub' tr mf CT EX RR.
 - destruct(call_rred QE.ge e m C sub sub' mf tr fd args tfloat CT RR ltac:(rewrite<-EX;exact H))as[MM[PC R]].
   split;[exact MM|];destruct PC as[rf'[ar'[vf[vs[EQ REST]]]]];rewrite EQ;constructor;exists rf',ar',vf,vs;auto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
   + inversion EX;subst;exfalso;eapply literal_rred_absurd;[exact H|reflexivity|exact RR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H eq_refl RR)as[MM WW];split;[exact MM|constructor;exact WW].
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
   + inversion EX;subst;destruct(k_rred _ _ _ _ _ H H0 RR)as[MM KS];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl RR)as[MM WW];split;[exact MM|constructor;assumption].
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl RR)as[MM WW];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(h_rred _ _ _ _ _ H H0 RR)as[MM HS];split;[exact MM|constructor;assumption].
Qed.
Lemma simple_context_immediate:forall from C a (ty:type) v,
 context from RV C->simple(C a)=true->pure_rval QE.ge e m(C a)=Some v->imm_safe QE.ge e from a m.
Proof.
 intros from C a ty v CT SI RV.
 pose proof(big_context_hole _ _ _ CT a QE.ge e m SI ltac:(unfold big_defined;eexists;eapply(proj1(pure_eval_big _ QE.ge e m SI));exact RV))as BIG.
 destruct from;cbn[big_defined]in BIG.
 - destruct BIG as[b[p[bf EV]]];eapply(proj2(big_immediate QE.ge e m));exact EV.
 - destruct BIG as[v' EV];eapply(proj1(big_immediate QE.ge e m));exact EV.
Qed.
Lemma waiting_context_immediate:forall a ty,Waiting a ty->forall from C sub,
 context from RV C->a=C sub->imm_safe QE.ge e from sub m.
Proof.
 intros a ty W;induction W;intros from C sub CT EX.
 - eapply call_context_defined;[exact CT|rewrite<-EX;exact H].
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;apply waiting_immediate;constructor;exact W.
   + inversion EX;subst;eapply simple_context_immediate with(ty:=tint)(v:=Vint(Int.repr 1));[exact H|reflexivity|reflexivity].
   + inversion EX;subst;eapply IHW;eauto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;apply waiting_immediate;constructor;assumption.
   + inversion EX;subst;destruct(k_data _ H)as[SI[TY RV]].
     eapply simple_context_immediate with(ty:=tfloat)(v:=Vsingle kval);[exact H0|exact SI|apply RV;apply frame_refl].
   + inversion EX;subst;eapply IHW;eauto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;apply waiting_immediate;constructor;assumption.
   + inversion EX;subst;eapply IHW;eauto.
   + inversion EX;subst;destruct(h_data _ H)as[SI[TY RV]].
     eapply simple_context_immediate with(ty:=tdouble)(v:=Vfloat(Float.neg half));[exact H0|exact SI|apply RV].
Qed.
End PREFIX.

