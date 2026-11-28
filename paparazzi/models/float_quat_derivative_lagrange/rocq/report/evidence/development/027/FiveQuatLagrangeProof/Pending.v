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
Local Opaque QE.ge half.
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
Proof.
 intros C a a' tr mf SL CT RR;inversion SL;subst;inversion CT;subst;cbn in *;
 repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end.
Qed.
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
Lemma waiting_literal:forall a ty,Waiting a ty->literal RV a=false.
Proof. intros a ty W;destruct W;reflexivity. Qed.
Lemma waiting_immediate:forall a ty,Waiting a ty->imm_safe QE.ge e RV a m.
Proof.
 intros a ty W;induction W.
 - eapply call_immediate;eauto.
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Osub one x tfloat);[exact(ctx_binop_right RV(fun x=>x) Osub one tfloat(ctx_top RV))|apply waiting_literal with(ty:=tfloat);exact W|exact IHW].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Omul ks x tfloat);[exact(ctx_binop_right RV(fun x=>x) Omul ks tfloat(ctx_top RV))|apply waiting_literal with(ty:=tfloat);exact W|exact IHW].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ebinop Odiv x hs tdouble);[exact(ctx_binop_left RV(fun x=>x) Odiv hs tdouble(ctx_top RV))|apply waiting_literal with(ty:=tfloat);exact W|exact IHW].
Qed.

Lemma literal_lred_absurd:forall from C a a' mf v ty,
 context from RV C->from=LV->C a=Csyntax.Eval v ty->lred QE.ge e a m a' mf->False.
Proof. intros from C a a' mf v ty CT EQ EX LR;subst from;inversion CT;subst;cbn in EX;discriminate. Qed.
Lemma literal_rred_absurd:forall C a a' tr mf v ty,
 context RV RV C->C a=Csyntax.Eval v ty->rred QE.ge a m tr a' mf->False.
Proof. intros C a a' tr mf v ty CT EX RR;inversion CT;subst;cbn in EX;try discriminate;subst a;inversion RR. Qed.
Lemma waiting_lred:forall a ty,Waiting a ty->forall from C sub sub' mf,
 context from RV C->from=LV->a=C sub->lred QE.ge e sub m sub' mf->
 mf=m/\Waiting(C sub')ty.
Proof.
 intros a ty W;induction W;intros from C sub sub' mf CT KIND EX LR.
 - destruct(call_lred QE.ge e m from C sub sub' mf fd args tfloat CT KIND LR ltac:(rewrite<-EX;exact H))as[MM[PC R]].
   split;[exact MM|];destruct PC as[rf'[ar'[vf[vs[EQ REST]]]]];rewrite EQ;constructor;exists rf',ar',vf,vs;auto.
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;exfalso;exact(literal_lred_absurd LV C0 sub sub' mf(Vint(Int.repr 1))tint H eq_refl(eq_sym H2)LR).
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H eq_refl eq_refl LR)as[MM WW];split;[exact MM|constructor;exact WW].
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;destruct(k_lred _ _ _ _ _ H H0 eq_refl LR)as[MM KS];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl eq_refl LR)as[MM WW];split;[exact MM|constructor;assumption].
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl eq_refl LR)as[MM WW];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(h_lred _ _ _ _ _ H H0 eq_refl LR)as[MM HS];split;[exact MM|constructor;assumption].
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
   + inversion EX;subst;exfalso;exact(literal_rred_absurd C0 sub sub' tr mf(Vint(Int.repr 1))tint H(eq_sym H2)RR).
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
   + subst sub;eapply waiting_immediate;constructor;exact W.
   + inversion EX;subst;eapply simple_context_immediate with(ty:=tint)(v:=Vint(Int.repr 1));[exact H|match goal with E:one=_ |- _=>rewrite<-E;reflexivity end|match goal with E:one=_ |- _=>rewrite<-E;reflexivity end].
   + inversion EX;subst;eapply IHW;eauto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;eapply waiting_immediate;constructor;assumption.
   + inversion EX;subst;destruct(k_data _ H)as[SI[TY RV]].
     eapply simple_context_immediate with(ty:=tfloat)(v:=Vsingle kval);[exact H0|exact SI|apply RV;apply frame_refl].
   + inversion EX;subst;eapply IHW;eauto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;eapply waiting_immediate;constructor;assumption.
   + inversion EX;subst;eapply IHW;eauto.
   + inversion EX;subst;destruct(h_data _ H)as[SI[TY RV]].
     eapply simple_context_immediate with(ty:=tdouble)(v:=Vfloat(Float.neg half));[exact H0|exact SI|apply RV].
Qed.

Inductive ScalarValue:type->val->Prop:=
| scalar_single:forall x,ScalarValue tfloat(Vsingle x)
| scalar_double:forall x,ScalarValue tdouble(Vfloat x).
Definition Returned(C:expr->expr)(ty:type):Prop:=
 forall res mf,Frame m mf->
 simple(C(Csyntax.Eval(Vsingle res)tfloat))=true/\
 typeof(C(Csyntax.Eval(Vsingle res)tfloat))=ty/\
 exists v,ScalarValue ty v/\pure_rval QE.ge e mf(C(Csyntax.Eval(Vsingle res)tfloat))=Some v.
Lemma returned_id:Returned(fun x=>x)tfloat.
Proof. intros res mf F;split;[reflexivity|];split;[reflexivity|];eexists;split;[constructor|reflexivity]. Qed.
Lemma returned_sub:forall C,Returned C tfloat->Returned(fun x=>Ebinop Osub one(C x)tfloat)tfloat.
Proof.
 intros C R res mf F;destruct(R res mf F)as[SI[TY[v[SV RV]]]];inversion SV;subst.
 split;[cbn[simple];rewrite SI;reflexivity|];split;[reflexivity|].
 exists(Vsingle(Float32.sub(Float32.of_int(Int.repr 1))x));split;[constructor|].
 cbn[pure_rval one];fold(pure_rval QE.ge e mf);rewrite RV,TY;reflexivity.
Qed.
Lemma returned_mul:forall ks C,KSide ks->Returned C tfloat->Returned(fun x=>Ebinop Omul ks(C x)tfloat)tfloat.
Proof.
 intros ks C KS R res mf F;destruct(R res mf F)as[SI[TY[v[SV RV]]]];inversion SV;subst.
 destruct(k_data _ KS)as[KI[KT KR]].
 split;[cbn[simple];rewrite KI,SI;reflexivity|];split;[reflexivity|].
 exists(Vsingle(Float32.mul kval x));split;[constructor|].
 cbn[pure_rval];fold(pure_rval QE.ge e mf);rewrite(KR mf F),RV,KT,TY;reflexivity.
Qed.
Lemma returned_div:forall C hs,Returned C tfloat->HSide hs->Returned(fun x=>Ebinop Odiv(C x)hs tdouble)tdouble.
Proof.
 intros C hs R HS res mf F;destruct(R res mf F)as[SI[TY[v[SV RV]]]];inversion SV;subst.
 destruct(h_data _ HS)as[HI[HT HR]].
 split;[cbn[simple];rewrite SI,HI;reflexivity|];split;[reflexivity|].
 exists(Vfloat(Float.div(Float.of_single x)(Float.neg half)));split;[constructor|].
 cbn[pure_rval];fold(pure_rval QE.ge e mf);rewrite RV,(HR mf),TY,HT;reflexivity.
Qed.
Lemma simple_callred_absurd:forall C a fd' args' ty',
 context RV RV C->simple(C a)=true->callred QE.ge a m fd' args' ty'->False.
Proof. intros C a fd' args' ty' CT SI CR;pose proof(simple_context_hole _ _ _ CT a SI)as S;inversion CR;subst;discriminate. Qed.
Lemma waiting_callred:forall a ty,Waiting a ty->forall C sub fd' args' ty',
 context RV RV C->a=C sub->callred QE.ge sub m fd' args' ty'->
 fd'=fd/\args'=args/\ty'=tfloat/\Returned C ty.
Proof.
 intros a ty W;induction W;intros C sub fd' args' ty' CT EX CR.
 - destruct(call_callred QE.ge e m C sub fd' args' ty' fd args tfloat CT CR ltac:(rewrite<-EX;exact H))as[FD[AR[TY CX]]].
   split;[exact FD|];split;[exact AR|];split;[exact TY|].
   assert(C=(fun x=>x))by(apply functional_extensionality;exact CX);subst C;apply returned_id.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion CR.
   + inversion EX;subst;exfalso;eapply simple_callred_absurd;[exact H|match goal with E:one=_ |- _=>rewrite<-E;reflexivity end|exact CR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H eq_refl CR)as[FD[AR[TY RT]]].
     split;[exact FD|];split;[exact AR|];split;[exact TY|];apply returned_sub;exact RT.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion CR.
   + inversion EX;subst;exfalso;eapply simple_callred_absurd;[exact H0|exact(proj1(k_data _ H))|exact CR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl CR)as[FD[AR[TY RT]]].
     split;[exact FD|];split;[exact AR|];split;[exact TY|];apply returned_mul;assumption.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion CR.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl CR)as[FD[AR[TY RT]]].
     split;[exact FD|];split;[exact AR|];split;[exact TY|];apply returned_div;assumption.
   + inversion EX;subst;exfalso;eapply simple_callred_absurd;[exact H0|exact(proj1(h_data _ H))|exact CR].
Qed.

Definition Assignment(a:expr):Prop:=exists lhs rhs ty,
 a=Eassign lhs rhs tfloat/\Slot lhs/\Waiting rhs ty.
Lemma assignment_immediate:forall lhs rhs ty,Slot lhs->Waiting rhs ty->imm_safe QE.ge e RV(Eassign lhs rhs tfloat)m.
Proof.
 intros lhs rhs ty SL W;eapply lift_immediate with(from:=RV)(C:=fun x=>Eassign lhs x tfloat).
 - exact(ctx_assign_right RV(fun x=>x)lhs tfloat(ctx_top RV)).
 - eapply waiting_literal;exact W.
 - eapply waiting_immediate;exact W.
Qed.
Lemma assignment_not_stuck:forall a,Assignment a->Csem.not_stuck QE.ge e a m.
Proof.
 intros a[lhs[rhs[ty[EQ[SL W]]]]];subst a;intros from C sub CT EX.
 inversion CT;subst;cbn in EX;try discriminate.
 - subst sub;eapply assignment_immediate;eauto.
 - inversion EX;subst;destruct(slot_data _ SL)as[SI[TY DEN]].
   pose proof(big_context_hole _ _ _ H sub QE.ge e m SI ltac:(unfold big_defined;eexists;eexists;eexists;eapply(proj2(pure_eval_big _ QE.ge e m SI));apply DEN))as BIG.
   destruct from;cbn[big_defined]in BIG.
   + destruct BIG as[b[p[bf EV]]];eapply(proj2(big_immediate QE.ge e m));exact EV.
   + destruct BIG as[v EV];eapply(proj1(big_immediate QE.ge e m));exact EV.
 - inversion EX;subst;eapply waiting_context_immediate;eauto.
Qed.
Lemma assignment_lred:forall from C a a' mf,
 context from RV C->from=LV->lred QE.ge e a m a' mf->Assignment(C a)->
 mf=m/\Assignment(C a').
Proof.
 intros from C a a' mf CT KIND LR[lhs[rhs[ty[EX[SL W]]]]].
 inversion CT;subst;cbn in EX;try discriminate;try congruence.
 - inversion EX;subst;destruct(slot_lred _ _ _ _ _ SL H eq_refl LR)as[MM SS].
   split;[exact MM|exists(C0 a'),rhs,ty;auto].
 - inversion EX;subst;destruct(waiting_lred _ _ W _ _ _ _ _ H eq_refl eq_refl LR)as[MM WW].
   split;[exact MM|exists lhs,(C0 a'),ty;auto].
Qed.
Lemma assignment_rred:forall C a a' tr mf,
 context RV RV C->rred QE.ge a m tr a' mf->Assignment(C a)->
 mf=m/\Assignment(C a').
Proof.
 intros C a a' tr mf CT RR[lhs[rhs[ty[EX[SL W]]]]].
 inversion CT;subst;cbn in EX;try discriminate.
 - subst a;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
 - inversion EX;subst;destruct(slot_rred _ _ _ _ _ SL H RR)as[MM SS].
   split;[exact MM|exists(C0 a'),rhs,ty;auto].
 - inversion EX;subst;destruct(waiting_rred _ _ W _ _ _ _ _ H eq_refl RR)as[MM WW].
   split;[exact MM|exists lhs,(C0 a'),ty;auto].
Qed.
Lemma assignment_callred:forall C a fd' args' ty',
 context RV RV C->callred QE.ge a m fd' args' ty'->Assignment(C a)->
 fd'=fd/\args'=args/\ty'=tfloat/\
 exists lhs D ty,Slot lhs/\Returned D ty/\forall x,C x=Eassign lhs(D x)tfloat.
Proof.
 intros C a fd' args' ty' CT CR[lhs[rhs[ty[EX[SL W]]]]].
 inversion CT;subst;cbn in EX;try discriminate.
 - subst a;inversion CR.
 - inversion EX;subst;destruct(slot_data _ SL)as[SI REST].
   pose proof(simple_context_hole _ _ _ H a SI)as BAD;inversion CR;subst;discriminate.
 - inversion EX;subst;destruct(waiting_callred _ _ W _ _ _ _ _ H eq_refl CR)as[FD[AR[TY RT]]].
   split;[exact FD|];split;[exact AR|];split;[exact TY|];exists lhs,C0,ty;auto.
Qed.
Lemma scalar_cast:forall ty v,ScalarValue ty v->exists x,forall mf,sem_cast v ty tfloat mf=Some(Vsingle x).
Proof. intros ty v V;destruct V;[exists x|exists(Float32.of_double x)];reflexivity. Qed.
Theorem assignment_prefix_total:forall Q f k a res,
 Assignment a->
 (forall base,is_call_cont base->
  (forall mf,Frame m mf->Total.total QE.ge Q(Returnstate(Vsingle res)base mf))->
  Total.total QE.ge Q(Callstate fd args base m))->
 (forall mf x,Frame m mf->exists ms,Mem.store Mfloat32 mf cb 0(Vsingle x)=Some ms/\
 Total.total QE.ge Q(State f Sskip k e ms))->
 Total.total QE.ge Q(ExprState f a(Kdo k)e m).
Proof.
 intros Q f k a res INV CALL END;revert a INV.
 apply(well_founded_induction(well_founded_ltof _ atomic_rank)
 (fun a=>Assignment a->Total.total QE.ge Q(ExprState f a(Kdo k)e m))).
 intros a IH INV;apply Total.total_next.
 - destruct INV as[lhs[rhs[ty[EQ[SL W]]]]];subst a.
   pose proof(assignment_immediate _ _ _ SL W)as IM;inversion IM;subst.
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros tr next[ES|SS].
   + inversion ES;subst.
     * destruct(assignment_lred _ _ _ _ _ H7 eq_refl H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(assignment_rred _ _ _ _ _ H7 H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(assignment_callred _ _ _ _ _ H7 H6 INV)as[FD[AR[TY[lhs[D[outty[SL[RT CX]]]]]]]];subst.
       assert(C=(fun x=>Eassign lhs(D x)tfloat))by(apply functional_extensionality;exact CX);subst C.
       apply CALL;[exact I|];intros mf FR;apply Control.return_to_caller_total.
       destruct(RT res mf FR)as[SI[DT[v[SV RV]]]].
       destruct(scalar_cast _ _ SV)as[x CAST].
       destruct(END mf x FR)as[ms[ST POST]].
       destruct(slot_data _ SL)as[LS[LT LV]].
       eapply atomic_do_prefix_total with(v:=Vsingle x)(mf:=ms).
       -- cbn[atomic_expr];rewrite LS,SI,LT;reflexivity.
       -- unfold atomic_eval;rewrite LT,dec_eq_true.
          assert(LVD:PureDenotation.pure_lval QE.ge e mf lhs=Some(cb,Ptrofs.zero,Full))by apply LV.
          rewrite LVD;change(PureDenotation.pure_rval QE.ge e mf(D(Eval(Vsingle res)tfloat))=Some v)in RV.
          rewrite RV;unfold commit;rewrite LT,DT,CAST.
          cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
          rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite ST;reflexivity.
       -- exact POST.
     * exfalso;match goal with N:~_|-_=>apply N end;apply assignment_not_stuck;exact INV.
   + destruct INV as[lhs[rhs[ty[EQ REST]]]]];subst a;inversion SS.
Qed.
End PREFIX.
Print Assumptions assignment_prefix_total.



