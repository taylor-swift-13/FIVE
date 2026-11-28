From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Bits Memory.
From FivePIDCompleteResetBound Require Import Spec.
From FivePIDCompleteResetBoundSupport Require Import Initializer.
Import ListNotations.
Local Opaque FE.ge.
Definition local_float(id:ident):expr:=Evalof(Evar id tfloat)tfloat.
Lemma local_value:forall e m id bb v,e!id=Some(bb,tfloat)->Mem.load Mfloat32 m bb 0=Some(Vsingle v)->
 PureDenotation.pure_rval FE.ge e m(local_float id)=Some(Vsingle v).
Proof.
 intros e m id bb v LOOK LOAD;unfold local_float;eapply pure_read;[reflexivity|eapply pure_var;exact LOOK|].
 cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite LOAD;reflexivity.
Qed.
Lemma float_binop:forall e m op a b x y z,typeof a=tfloat->typeof b=tfloat->
 PureDenotation.pure_rval FE.ge e m a=Some(Vsingle x)->PureDenotation.pure_rval FE.ge e m b=Some(Vsingle y)->
 sem_binary_operation FE.ge op(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle z)->
 PureDenotation.pure_rval FE.ge e m(Ebinop op a b tfloat)=Some(Vsingle z).
Proof. intros;change(match PureDenotation.pure_rval FE.ge e m a,PureDenotation.pure_rval FE.ge e m b with Some v,Some w=>sem_binary_operation FE.ge op v(typeof a)w(typeof b)m|_,_=>None end=Some(Vsingle z));rewrite H,H0,H1,H2;exact H3. Qed.

Lemma float_unop:forall e m op a x z,typeof a=tfloat->
 PureDenotation.pure_rval FE.ge e m a=Some(Vsingle x)->
 sem_unary_operation op(Vsingle x)tfloat m=Some(Vsingle z)->
 PureDenotation.pure_rval FE.ge e m(Eunop op a tfloat)=Some(Vsingle z).
Proof. intros;change(match PureDenotation.pure_rval FE.ge e m a with Some v=>sem_unary_operation op v(typeof a)m|_=>None end=Some(Vsingle z));rewrite H,H0;exact H1. Qed.
