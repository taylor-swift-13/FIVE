From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import PureEval.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition local_field(id:ident):=Efield(Evalof(Evar id mtype)mtype)QS._m(tarray tfloat 9).
Definition local_array id:=Evalof(local_field id)(tarray tfloat 9).
Definition local_cell id i:=Ederef(Ebinop Oadd(local_array id)(index i)(tptr tfloat))tfloat.
Lemma local_array_value:forall e m id b,e!id=Some(b,mtype)->
 pure_rval QE.ge e m(local_array id)=Some(Vptr b Ptrofs.zero).
Proof. intros;cbn[local_array local_field pure_rval pure_lval];rewrite H;reflexivity. Qed.
Lemma local_cell_location:forall e m id b i,
 e!id=Some(b,mtype)->(i<9)%nat->
 pure_lval QE.ge e m(local_cell id i)=Some(b,Ptrofs.repr(4*Z.of_nat i),Full).
Proof.
 intros e m id b i LOOK I.
 unfold local_cell;cbn[pure_lval pure_rval];fold(pure_rval QE.ge e m).
 rewrite(local_array_value _ _ _ _ LOOK).
 destruct i as[|[|[|[|[|[|[|[|[|i]]]]]]]]];try lia;reflexivity.
Qed.
Lemma local_matrix_access:forall original e m vars id b,
 Locals original e m vars->e!id=Some(b,mtype)->
 forall i,(i<9)%nat->Mem.valid_access m Mfloat32 b(4*Z.of_nat i)Writable.
Proof.
 intros original e m vars id b L LOOK i I;constructor;[|exists(Z.of_nat i);cbn[align_chunk];lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b mtype LOOK);change(0<=z<36);cbn[size_chunk]in Z;lia|constructor].
Qed.
Lemma local_matrix_all_perm:forall original e m vars id b,
 Locals original e m vars->e!id=Some(b,mtype)->Mem.range_perm m b 0 36 Cur Freeable.
Proof. intros original e m vars id b L LOOK;change(Mem.range_perm m b 0(sizeof QE.ge mtype)Cur Freeable);exact(loc_free _ _ _ _ L id b mtype LOOK). Qed.
