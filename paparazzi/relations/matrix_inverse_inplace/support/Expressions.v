From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation CallfreeExecution.
From FiveLowpassSupport Require Import Expressions.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract BuiltinFabs Expressions.
From FiveMatrixInplaceSupport Require Import Contract Memory.
Import ListNotations.
Local Open Scope Z_scope.
Lemma out_value_current:forall e m bp bd b p f i,e!Source._mat_in=Some(bp,tptr tfloat)->e!Source._det=Some(bd,tfloat)->Mem.load Mptr m bp 0=Some(Vptr b p)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->Reads m b p 4 f->0<=i<4->pure_rval Execution.ge e m(OutExpr i)=Some(Vsingle(rhs f i)).
Proof. intros e m bp bd b p f i EI ED LI LD RD B.
 assert(D:pure_rval Execution.ge e m Dvar=Some(Vsingle d))by(unfold Dvar;eapply float_variable;eauto).
 assert(C:i=0\/i=1\/i=2\/i=3)by lia;destruct C as[-> | [-> | [-> | ->]]];cbn[OutExpr rhs];eapply rval_div;try reflexivity;try exact D;try(eapply rval_neg;try reflexivity);eapply matrix_value;eauto;lia. Qed.
Lemma output_assign_current:forall e m bo bp bd out inp po pi f i mf,e!Source._inv_out=Some(bo,tptr tfloat)->e!Source._mat_in=Some(bp,tptr tfloat)->e!Source._det=Some(bd,tfloat)->Mem.load Mptr m bo 0=Some(Vptr out po)->Mem.load Mptr m bp 0=Some(Vptr inp pi)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->WriteRegion m out po 4->Reads m inp pi 4 f->0<=i<4->Mem.store Mfloat32 m out(Ptrofs.unsigned po+4*i)(Vsingle(rhs f i))=Some mf->atomic_eval Execution.ge e m(OutAssign i)=Some(Vsingle(rhs f i),mf).
Proof. intros e m bo bp bd out inp po pi f i mf EO EI ED LO LI LD W RD B ST;unfold OutAssign;eapply assign_float.
 - reflexivity.
 - unfold OutExpr;repeat destruct Z.eq_dec;reflexivity.
 - eapply location;eauto.
 - eapply out_value_current;eauto.
 - rewrite(index_pointer po 4 i(proj1(proj2 W))B);destruct W as[_[NW _]];change Ptrofs.modulus with 18446744073709551616 in NW|-*;lia.
 - rewrite(index_pointer po 4 i(proj1(proj2 W))B);exact ST. Qed.
Lemma output_assign_snapshot:forall alias k e m bo bp bd out inp po pi mf,e!Source._inv_out=Some(bo,tptr tfloat)->e!Source._mat_in=Some(bp,tptr tfloat)->e!Source._det=Some(bd,tfloat)->Mem.load Mptr m bo 0=Some(Vptr out po)->Mem.load Mptr m bp 0=Some(Vptr inp pi)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->WriteRegion m out po 4->Reads m inp pi 4(snapshot alias k)->(k<4)%nat->Mem.store Mfloat32 m out(Ptrofs.unsigned po+4*Z.of_nat k)(Vsingle(output alias(Z.of_nat k)))=Some mf->atomic_eval Execution.ge e m(OutAssign(Z.of_nat k))=Some(Vsingle(output alias(Z.of_nat k)),mf).
Proof. intros alias k e m bo bp bd out inp po pi mf EO EI ED LO LI LD W RD K ST.
 rewrite<-(rhs_snapshot alias k K)in ST|-*;eapply output_assign_current;eauto;lia. Qed.
Lemma suffix_eval_current:forall alias e m bpo bpi bd bo bi po pi mf,
 e!Source._inv_out=Some(bpo,tptr tfloat)->e!Source._mat_in=Some(bpi,tptr tfloat)->e!Source._det=Some(bd,tfloat)->
 Mem.load Mptr m bpo 0=Some(Vptr bo po)->Mem.load Mptr m bpi 0=Some(Vptr bi pi)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->
 WriteRegion m bo po 4->Reads m bi pi 4 input->link alias bo bi po pi->bo<>bpo->bo<>bpi->bo<>bd->
 Writes m bo(Ptrofs.unsigned po)(outputs alias)mf->stmt_eval Execution.ge e tbool Suffix m=Some(Nreturn(Vint Int.zero),mf).
Proof. intros alias e m bpo bpi bd bo bi po pi mf EO EI ED LO LI LD W RD LINK OP OPI OD WS.
 unfold outputs in WS;cbn[Writes]in WS;destruct WS as[m1[S0[m2[S1[m3[S2[m4[S3 EQ]]]]]]]];subst m4.
 assert(W1:WriteRegion m1 bo po 4)by(eapply writable_store_preserved;[exact W|exact S0]).
 assert(RD1:Reads m1 bi pi 4(snapshot alias 1))by(eapply source_after_store with(k:=0%nat);eauto;lia).
 assert(LO1:Mem.load Mptr m1 bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact S0||(left;congruence));exact LO).
 assert(LI1:Mem.load Mptr m1 bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact S0||(left;congruence));exact LI).
 assert(LD1:Mem.load Mfloat32 m1 bd 0=Some(Vsingle d))by(erewrite Mem.load_store_other by(exact S0||(left;congruence));exact LD).
 assert(W2:WriteRegion m2 bo po 4)by(eapply writable_store_preserved;[exact W1|exact S1]).
 assert(RD2:Reads m2 bi pi 4(snapshot alias 2))by(eapply source_after_store with(k:=1%nat);eauto;lia).
 assert(LO2:Mem.load Mptr m2 bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LO1).
 assert(LI2:Mem.load Mptr m2 bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LI1).
 assert(LD2:Mem.load Mfloat32 m2 bd 0=Some(Vsingle d))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LD1).
 assert(W3:WriteRegion m3 bo po 4)by(eapply writable_store_preserved;[exact W2|exact S2]).
 assert(RD3:Reads m3 bi pi 4(snapshot alias 3))by(eapply source_after_store with(k:=2%nat);eauto;lia).
 assert(LO3:Mem.load Mptr m3 bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact S2||(left;congruence));exact LO2).
 assert(LI3:Mem.load Mptr m3 bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact S2||(left;congruence));exact LI2).
 assert(LD3:Mem.load Mfloat32 m3 bd 0=Some(Vsingle d))by(erewrite Mem.load_store_other by(exact S2||(left;congruence));exact LD2).
 assert(A0:atomic_eval Execution.ge e m(OutAssign 0)=Some(Vsingle(output alias 0),m1))by(eapply output_assign_snapshot with(k:=0%nat);eauto;lia).
 assert(A1:atomic_eval Execution.ge e m1(OutAssign 1)=Some(Vsingle(output alias 1),m2))by(eapply output_assign_snapshot with(k:=1%nat);eauto;lia).
 assert(A2:atomic_eval Execution.ge e m2(OutAssign 2)=Some(Vsingle(output alias 2),m3))by(eapply output_assign_snapshot with(k:=2%nat);eauto;lia).
 assert(A3:atomic_eval Execution.ge e m3(OutAssign 3)=Some(Vsingle(output alias 3),mf))by(eapply output_assign_snapshot with(k:=3%nat);eauto;lia).
 unfold Suffix;cbn[stmt_eval];rewrite A0,A1,A2,A3;reflexivity. Qed.
