
from pathlib import Path
c=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support')
b=Path('paparazzi/models/float_quat_integrate_fi/rocq/support')
for src,dst in [('Locals.v','Allocation.v'),('Rates.v','Rates.v')]:
 s=(b/src).read_text().replace('FiveQuatIntegrate','FiveQuatLagrange').replace('Require Import Memory.','Require Import QuatMemory.').replace('QS._omega','QS._r')
 (c/dst).write_text(s)
p=c/'Closure.v';s=p.read_text()
for n in ['float_quat_normalize','float_quat_comp','float_quat_wrap_shortest']:
 s=s.replace(';QS.f_'+n,'').replace(' QS.f_'+n,'')
s=s.replace('as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]','as[EQ|[EQ|[EQ|BAD]]]')
p.write_text(s)
(c/'Pending.v').write_text(r"""From Stdlib Require Import List ZArith Lia Wellfounded FunctionalExtensionality.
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
 - reflexivity.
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
 all:try match goal with H:context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion LR;subst;try rewrite KLOOK in *;try congruence.
 all:split;[reflexivity|constructor].
Qed.
Lemma k_rred:forall C a a' tr mf,
 KSide(C a)->context RV RV C->rred QE.ge a m tr a' mf->
 mf=m/\KSide(C a').
Proof.
 intros C a a' tr mf KS CT RR;inversion KS;subst.
 all:inversion CT;subst;cbn in *;try discriminate.
 all:try match goal with H:context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion RR;subst;try discriminate.
 all:match goal with H:deref_loc _ _ _ _ _ _ _ _ _ |- _=>inversion H;subst;try discriminate end.
 all:cbn[Mem.loadv]in *;rewrite Ptrofs.unsigned_zero in *;
 try match goal with H:context[Mem.load Mfloat32 m kb 0] |- _=>rewrite KLOAD in H;inversion H;subst end.
 all:split;[reflexivity|constructor].
Qed.
Lemma h_lred:forall from C a a' mf,
 HSide(C a)->context from RV C->from=LV->lred QE.ge e a m a' mf->
 mf=m/\HSide(C a').
Proof.
 intros from C a a' mf HS CT EQ LR;subst from;inversion HS;subst.
 all:inversion CT;subst;cbn[halfneg]in *;try discriminate.
 all:try match goal with H:context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion LR.
Qed.
Lemma h_rred:forall C a a' tr mf,
 HSide(C a)->context RV RV C->rred QE.ge a m tr a' mf->
 mf=m/\HSide(C a').
Proof.
 intros C a a' tr mf HS CT RR;inversion HS;subst.
 all:inversion CT;subst;cbn[halfneg]in *;try discriminate.
 all:try match goal with H:context _ _ _ |- _=>inversion H;subst;cbn in *;try discriminate end.
 all:inversion RR;subst;cbn[sem_unary_operation sem_neg classify_neg]in *;try discriminate.
 all:match goal with H:Some _=Some _ |- _=>inversion H;subst end.
 all:split;[reflexivity|constructor].
Qed.
Lemma slot_lred:forall from C a a' mf,
 Slot(C a)->context from LV C->from=LV->lred QE.ge e a m a' mf->
 mf=m/\Slot(C a').
Proof.
 intros from C a a' mf SL CT EQ LR;subst from;inversion SL;subst;
 inversion CT;subst;cbn in *;try discriminate;inversion LR;subst;rewrite CLOOK in *;try congruence.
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
End PREFIX.
""")
