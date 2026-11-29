From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory Matrix Locals CompState.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source.
Module QE:=FiveRmatIntegrate.Execution.
Lemma assign_zero:forall ty ch m b v mf,
 access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.store ch m b 0 v=Some mf->assign_loc QE.ge ty m b Ptrofs.zero Full v E0 mf v.
Proof.
 intros;eapply assign_loc_value with(chunk:=ch);[exact H|exact H0|].
 unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true;[exact H1|].
 change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia.
Qed.
Theorem initialize:forall original ob op rb rp qb qp,
 base op+36<=Ptrofs.modulus->MMemory original rb rp->MMemory original qb qp->
 (forall i,(i<9)%nat->Mem.valid_access original Mfloat32 ob(offset op i)Writable)->
 exists e ma m,
 Cexec.do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_rmat_comp)
 [Vptr ob op;Vptr rb rp;Vptr qb qp]=Some m /\
 Live original e ob op rb rp qb qp m[]/\Frame original m.
Proof.
 intros original ob op rb rp qb qp BOUND RM QM WRITE.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._m_a2c mptr ltac:(left;reflexivity))as[so LO].
 destruct(ALL QS._m_a2b mptr ltac:(right;left;reflexivity))as[sr LR].
 destruct(ALL QS._m_b2c mptr ltac:(right;right;left;reflexivity))as[sq LQ].
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block original b).
 { intros id b ty LOOK VB;exact(Locals.loc_fresh _ _ _ _ L b VB id ty LOOK). }
 assert(OR:so<>sr).
 { intro EQ;subst sr;pose proof(Locals.loc_sep _ _ _ _ L QS._m_a2c QS._m_a2b so mptr mptr LO LR)as EQ;vm_compute in EQ;discriminate. }
 assert(OQ:so<>sq).
 { intro EQ;subst sq;pose proof(Locals.loc_sep _ _ _ _ L QS._m_a2c QS._m_b2c so mptr mptr LO LQ)as EQ;vm_compute in EQ;discriminate. }
 assert(RQ:sr<>sq).
 { intro EQ;subst sq;pose proof(Locals.loc_sep _ _ _ _ L QS._m_a2b QS._m_b2c sr mptr mptr LR LQ)as EQ;vm_compute in EQ;discriminate. }
 destruct(Mem.valid_access_store ma Mint64 so 0(Vptr ob op)(local_access original e ma ds QS._m_a2c so mptr Mint64 L LO eq_refl))as[m1 SO].
 pose proof(Locals.locals_store _ _ _ _ _ _ _ _ _ L SO)as L1.
 destruct(Mem.valid_access_store m1 Mint64 sr 0(Vptr rb rp)(local_access original e m1 ds QS._m_a2b sr mptr Mint64 L1 LR eq_refl))as[m2 SR].
 pose proof(Locals.locals_store _ _ _ _ _ _ _ _ _ L1 SR)as L2.
 destruct(Mem.valid_access_store m2 Mint64 sq 0(Vptr qb qp)(local_access original e m2 ds QS._m_b2c sq mptr Mint64 L2 LQ eq_refl))as[m SQ].
 pose proof(Locals.locals_store _ _ _ _ _ _ _ _ _ L2 SQ)as LM.
 assert(F1:Frame original m1)by(eapply Locals.frame_fresh_store;[exact F|eapply FRESH;exact LO|exact SO]).
 assert(F2:Frame original m2)by(eapply Locals.frame_fresh_store;[exact F1|eapply FRESH;exact LR|exact SR]).
 assert(FM:Frame original m)by(eapply Locals.frame_fresh_store;[exact F2|eapply FRESH;exact LQ|exact SQ]).
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_rmat_comp)[Vptr ob op;Vptr rb rp;Vptr qb qp]=Some m).
 { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LO|eapply assign_zero;[reflexivity|reflexivity|exact SO]|].
   eapply bind_parameters_cons;[exact LR|eapply assign_zero;[reflexivity|reflexivity|exact SR]|].
   eapply bind_parameters_cons;[exact LQ|eapply assign_zero;[reflexivity|reflexivity|exact SQ]|constructor]. }

 exists e,ma,m;split;[exact AL|];split;[exact BIND|];split;[|exact FM].
 constructor.
 - exact LM.
 - intros id b p IN;destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst.
   + exists so;split;[exact LO|].
     erewrite Mem.load_store_other;[|exact SQ|left;exact OQ].
     erewrite Mem.load_store_other;[|exact SR|left;exact OR].
     erewrite Mem.load_store_same by exact SO;reflexivity.
   + exists sr;split;[exact LR|].
     erewrite Mem.load_store_other;[|exact SQ|left;exact RQ].
     erewrite Mem.load_store_same by exact SR;reflexivity.
   + exists sq;split;[exact LQ|].
     erewrite Mem.load_store_same by exact SQ;reflexivity.
 - exact BOUND.
 - eapply m_after_frame;[exact FM|exact RM].
 - eapply m_after_frame;[exact FM|exact QM].
 - intros i I;eapply frame_access;[exact FM|exact(WRITE i I)].
 - intros i BAD;contradiction.
 - apply outside_of_frame;exact FM.
 - exact(access_valid _ _ _ _ _(WRITE 0%nat ltac:(lia))).
Qed.
