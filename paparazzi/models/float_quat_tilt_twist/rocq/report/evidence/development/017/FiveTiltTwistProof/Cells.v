From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From PprzTrigRelationSupport Require Import PureEval Total.
From PprzTrigInitSupport Require Import Control.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Fields Atomic.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Definition Single(m:mem)(b:block)(z:Z):Prop:=
 Mem.valid_access m Mfloat32 b z Writable /\ exists x,Mem.load Mfloat32 m b z=Some(Vsingle x).
Lemma single_store:forall m mf b z wb wz x,
 Single m b z->Mem.valid_access m Mfloat32 wb wz Writable->
 Mem.store Mfloat32 m wb wz(Vsingle x)=Some mf->Single mf b z.
Proof.
 intros m mf b z wb wz x [W[y LD]] WW ST;split.
 - eapply Mem.store_valid_access_1;eauto.
 - destruct(peq b wb)as[EQ|NE];[subst wb|].
   + destruct(Z.eq_dec z wz)as[EQ|NE].
     * subst wz;exists x;erewrite Mem.load_store_same by exact ST;reflexivity.
     * exists y;erewrite Mem.load_store_other;[exact LD|exact ST|right].
       destruct(proj2 W)as[k K];destruct(proj2 WW)as[l L];cbn[align_chunk size_chunk]in *;lia.
   + exists y;erewrite Mem.load_store_other;[exact LD|exact ST|left;exact NE].
Qed.
Lemma single_written:forall m mf b z x,
 Mem.valid_access m Mfloat32 b z Writable->Mem.store Mfloat32 m b z(Vsingle x)=Some mf->Single mf b z.
Proof. intros;split;[eapply Mem.store_valid_access_1;eauto|exists x;erewrite Mem.load_store_same by exact H0;reflexivity]. Qed.
Lemma single_except:forall m mf target b z,
 Except m target mf->b<>target->Single m b z->Single mf b z.
Proof.
 intros m mf target b z F NE[W[x LD]];split;[eapply ex_access;eauto|].
 exists x;rewrite(ex_load _ _ _ F _ _ _ NE);[exact LD|eapply Mem.valid_access_implies;[exact W|constructor]].
Qed.
Lemma local_float_access:forall original e m ds id b ty n i,
 Locals original e m ds->e!id=Some(b,ty)->sizeof QE.ge ty=4*Z.of_nat n->
 (i<n)%nat->Mem.valid_access m Mfloat32 b(4*Z.of_nat i)Writable.
Proof.
 intros original e m ds id b ty n i L LOOK SZ I;constructor;[|exists(Z.of_nat i);cbn[align_chunk];lia].
 intros z Z;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ L id b ty LOOK);rewrite SZ;cbn[size_chunk]in Z;lia|constructor].
Qed.
Lemma local_distinct:forall original e m ds id id' b b' ty ty',
 Locals original e m ds->id<>id'->e!id=Some(b,ty)->e!id'=Some(b',ty')->b<>b'.
Proof. intros;intro EQ;subst b';pose proof(loc_sep _ _ _ _ H _ _ _ _ _ H1 H2);congruence. Qed.
Lemma atomic_single:forall e m mf lhs rhs b p x f k Q,
 simple lhs=true->simple rhs=true->typeof lhs=tfloat->
 pure_lval QE.ge e m lhs=Some(b,p,Full)->
 pure_rval QE.ge e m rhs=Some(Vsingle x)->typeof rhs=tfloat->
 Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle x)=Some mf->
 Total.total QE.ge Q(State f Sskip k e mf)->
 Total.total QE.ge Q(State f(Sdo(Eassign lhs rhs tfloat))k e m).
Proof.
 intros e m mf lhs rhs b p x f k Q SL SR TL LV RV TR B ST END.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite SL,SR,TL;reflexivity.
 - change(PureDenotation.pure_lval QE.ge e m lhs=Some(b,p,Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some(Vsingle x))in RV.
   cbn[atomic_eval];rewrite TL,dec_eq_true,LV,RV;cbn[commit];rewrite TR.
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m b p Full(Vsingle x)with
 |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite zle_true;[rewrite ST;reflexivity|exact B].
 - exact END.
Qed.

Lemma atomic_cast:forall e m mf lhs rhs b p v x f k Q,
 simple lhs=true->simple rhs=true->typeof lhs=tfloat->
 pure_lval QE.ge e m lhs=Some(b,p,Full)->
 pure_rval QE.ge e m rhs=Some v->sem_cast v(typeof rhs)tfloat m=Some(Vsingle x)->
 Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle x)=Some mf->
 Total.total QE.ge Q(State f Sskip k e mf)->
 Total.total QE.ge Q(State f(Sdo(Eassign lhs rhs tfloat))k e m).
Proof.
 intros e m mf lhs rhs b p v x f k Q SL SR TL LV RV TR B ST END.
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total with(v:=Vsingle x)(mf:=mf).
 - cbn[atomic_expr];rewrite SL,SR,TL;reflexivity.
 - change(PureDenotation.pure_lval QE.ge e m lhs=Some(b,p,Full))in LV.
   change(PureDenotation.pure_rval QE.ge e m rhs=Some v)in RV.
   cbn[atomic_eval];rewrite TL,dec_eq_true,LV,RV;cbn[commit];rewrite TR.
   change((match Cexec.do_assign_loc QE.ge PureDenotation.quiet_world tfloat m b p Full(Vsingle x)with
 |Some(_,_,mm,v)=>Some(v,mm)|None=>None end)=Some(Vsingle x,mf)).
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite zle_true;[rewrite ST;reflexivity|exact B].
 - exact END.
Qed.
