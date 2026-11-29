From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates Locals.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Lemma assign_zero:forall ty ch m b v mf,
 access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.store ch m b 0 v=Some mf->assign_loc QE.ge ty m b Ptrofs.zero Full v E0 mf v.
Proof.
 intros;eapply assign_loc_value with(chunk:=ch);[exact H|exact H0|].
 unfold Mem.storev;rewrite Ptrofs.unsigned_zero;rewrite zle_true;[exact H1|].
 change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia.
Qed.

Module Main.
Definition ty1:=(mptr).
Definition ty2:=(rptr).
Definition ty3:=tfloat.
Definition ds:=fn_params QS.f_float_rmat_integrate_fi++fn_vars QS.f_float_rmat_integrate_fi.
Theorem initialize:forall original qb qp wb wp dt,
 exists e ma m sq sw sd,
 Cexec.do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_rmat_integrate_fi)
 [Vptr qb qp;Vptr wb wp;Vsingle dt]=Some m /\
 Locals original e m ds/\Frame original m/\
 (forall id ty,In(id,ty)ds->exists b,e!id=Some(b,ty))/\
 e!QS._rm=Some(sq,ty1)/\e!QS._omega=Some(sw,ty2)/\e!QS._dt=Some(sd,ty3)/\
 Mem.load Mint64 m sq 0=Some(Vptr qb qp)/\
 Mem.load Mint64 m sw 0=Some(Vptr wb wp)/\
 Mem.load Mfloat32 m sd 0=Some(Vsingle dt).
Proof.
 intros original qb qp wb wp dt.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._rm ty1 ltac:(left;reflexivity))as[sq LQ].
 destruct(ALL QS._omega ty2 ltac:(right;left;reflexivity))as[sw LW].
 destruct(ALL QS._dt ty3 ltac:(right;right;left;reflexivity))as[sd LD].
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block original b).
 { intros id b ty LOOK VB;exact(loc_fresh _ _ _ _ L b VB id ty LOOK). }
 assert(QW:sq<>sw).
 { intro EQ;subst sw;pose proof(loc_sep _ _ _ _ L QS._rm QS._omega sq ty1 ty2 LQ LW)as EQ;vm_compute in EQ;discriminate. }
 assert(QD:sq<>sd).
 { intro EQ;subst sd;pose proof(loc_sep _ _ _ _ L QS._rm QS._dt sq ty1 ty3 LQ LD)as EQ;vm_compute in EQ;discriminate. }
 assert(WD:sw<>sd).
 { intro EQ;subst sd;pose proof(loc_sep _ _ _ _ L QS._omega QS._dt sw ty2 ty3 LW LD)as EQ;vm_compute in EQ;discriminate. }
 destruct(Mem.valid_access_store ma Mint64 sq 0(Vptr qb qp)(local_access original e ma ds QS._rm sq ty1 Mint64 L LQ eq_refl))as[m1 SQ].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L SQ)as L1.
 destruct(Mem.valid_access_store m1 Mint64 sw 0(Vptr wb wp)(local_access original e m1 ds QS._omega sw ty2 Mint64 L1 LW eq_refl))as[m2 SW].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L1 SW)as L2.
 destruct(Mem.valid_access_store m2 Mfloat32 sd 0(Vsingle dt)(local_access original e m2 ds QS._dt sd ty3 Mfloat32 L2 LD eq_refl))as[m SD].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L2 SD)as LM.
 assert(F1:Frame original m1)by(eapply frame_fresh_store;[exact F|eapply FRESH;exact LQ|exact SQ]).
 assert(F2:Frame original m2)by(eapply frame_fresh_store;[exact F1|eapply FRESH;exact LW|exact SW]).
 assert(FM:Frame original m)by(eapply frame_fresh_store;[exact F2|eapply FRESH;exact LD|exact SD]).
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_rmat_integrate_fi)[Vptr qb qp;Vptr wb wp;Vsingle dt]=Some m).
 { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LQ|eapply assign_zero;[reflexivity|reflexivity|exact SQ]|].
   eapply bind_parameters_cons;[exact LW|eapply assign_zero;[reflexivity|reflexivity|exact SW]|].
   eapply bind_parameters_cons;[exact LD|eapply assign_zero;[reflexivity|reflexivity|exact SD]|constructor]. }

 exists e,ma,m,sq,sw,sd;split;[exact AL|];split;[exact BIND|].
 split;[exact LM|];split;[exact FM|];split;[exact ALL|].
 split;[exact LQ|];split;[exact LW|];split;[exact LD|];split.
 - erewrite Mem.load_store_other;[|exact SD|left;exact QD].
   erewrite Mem.load_store_other;[|exact SW|left;exact QW].
   erewrite Mem.load_store_same by exact SQ;reflexivity.
 - split.
   + erewrite Mem.load_store_other;[|exact SD|left;exact WD].
     erewrite Mem.load_store_same by exact SW;reflexivity.
   + erewrite Mem.load_store_same by exact SD;reflexivity.
Qed.

End Main.

Module Copy.
Definition ty1:=(tptr tvoid).
Definition ty2:=(tptr tvoid).
Definition ty3:=tulong.
Definition ds:=fn_params QS.f_five_memcpy36++fn_vars QS.f_five_memcpy36.
Theorem initialize:forall original qb qp wb wp dt,
 exists e ma m sq sw sd,
 Cexec.do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_five_memcpy36)
 [Vptr qb qp;Vptr wb wp;Vlong dt]=Some m /\
 Locals original e m ds/\Frame original m/\
 (forall id ty,In(id,ty)ds->exists b,e!id=Some(b,ty))/\
 e!QS._dst=Some(sq,ty1)/\e!QS._src=Some(sw,ty2)/\e!QS._size=Some(sd,ty3)/\
 Mem.load Mint64 m sq 0=Some(Vptr qb qp)/\
 Mem.load Mint64 m sw 0=Some(Vptr wb wp)/\
 Mem.load Mint64 m sd 0=Some(Vlong dt).
Proof.
 intros original qb qp wb wp dt.
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 destruct(ALL QS._dst ty1 ltac:(left;reflexivity))as[sq LQ].
 destruct(ALL QS._src ty2 ltac:(right;left;reflexivity))as[sw LW].
 destruct(ALL QS._size ty3 ltac:(right;right;left;reflexivity))as[sd LD].
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block original b).
 { intros id b ty LOOK VB;exact(loc_fresh _ _ _ _ L b VB id ty LOOK). }
 assert(QW:sq<>sw).
 { intro EQ;subst sw;pose proof(loc_sep _ _ _ _ L QS._dst QS._src sq ty1 ty2 LQ LW)as EQ;vm_compute in EQ;discriminate. }
 assert(QD:sq<>sd).
 { intro EQ;subst sd;pose proof(loc_sep _ _ _ _ L QS._dst QS._size sq ty1 ty3 LQ LD)as EQ;vm_compute in EQ;discriminate. }
 assert(WD:sw<>sd).
 { intro EQ;subst sd;pose proof(loc_sep _ _ _ _ L QS._src QS._size sw ty2 ty3 LW LD)as EQ;vm_compute in EQ;discriminate. }
 destruct(Mem.valid_access_store ma Mint64 sq 0(Vptr qb qp)(local_access original e ma ds QS._dst sq ty1 Mint64 L LQ eq_refl))as[m1 SQ].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L SQ)as L1.
 destruct(Mem.valid_access_store m1 Mint64 sw 0(Vptr wb wp)(local_access original e m1 ds QS._src sw ty2 Mint64 L1 LW eq_refl))as[m2 SW].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L1 SW)as L2.
 destruct(Mem.valid_access_store m2 Mint64 sd 0(Vlong dt)(local_access original e m2 ds QS._size sd ty3 Mint64 L2 LD eq_refl))as[m SD].
 pose proof(locals_store _ _ _ _ _ _ _ _ _ L2 SD)as LM.
 assert(F1:Frame original m1)by(eapply frame_fresh_store;[exact F|eapply FRESH;exact LQ|exact SQ]).
 assert(F2:Frame original m2)by(eapply frame_fresh_store;[exact F1|eapply FRESH;exact LW|exact SW]).
 assert(FM:Frame original m)by(eapply frame_fresh_store;[exact F2|eapply FRESH;exact LD|exact SD]).
 assert(BIND:Cexec.sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_five_memcpy36)[Vptr qb qp;Vptr wb wp;Vlong dt]=Some m).
 { apply Cexec.sem_bind_parameters_complete.
   eapply bind_parameters_cons;[exact LQ|eapply assign_zero;[reflexivity|reflexivity|exact SQ]|].
   eapply bind_parameters_cons;[exact LW|eapply assign_zero;[reflexivity|reflexivity|exact SW]|].
   eapply bind_parameters_cons;[exact LD|eapply assign_zero;[reflexivity|reflexivity|exact SD]|constructor]. }

 exists e,ma,m,sq,sw,sd;split;[exact AL|];split;[exact BIND|].
 split;[exact LM|];split;[exact FM|];split;[exact ALL|].
 split;[exact LQ|];split;[exact LW|];split;[exact LD|];split.
 - erewrite Mem.load_store_other;[|exact SD|left;exact QD].
   erewrite Mem.load_store_other;[|exact SW|left;exact QW].
   erewrite Mem.load_store_same by exact SQ;reflexivity.
 - split.
   + erewrite Mem.load_store_other;[|exact SD|left;exact WD].
     erewrite Mem.load_store_same by exact SW;reflexivity.
   + erewrite Mem.load_store_same by exact SD;reflexivity.
Qed.

End Copy.
