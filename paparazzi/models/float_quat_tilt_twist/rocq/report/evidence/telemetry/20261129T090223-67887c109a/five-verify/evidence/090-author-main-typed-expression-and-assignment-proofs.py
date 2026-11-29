from pathlib import Path
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'MainState.v';s=p.read_text().replace('- intros;eapply ex_quat;[exact F|eapply ml_objects;eauto].','- intros id b p IN;eapply ex_quat;[exact F|eapply ml_objects;eauto].').replace('- intros;eapply q_after_frame;[exact FM|eapply OB;eauto].','- intros id b p IN;eapply q_after_frame;[exact FM|eapply OB;eauto].')
p.write_text(s)
p=d/'Straight.v';p.write_text(p.read_text().replace('eapply straight_normal;[eassumption|exact A]','eapply straight_normal;[exact H|exact A]'))
(d/'MainExpr.v').write_text(r'''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From PprzTrigRelationSupport Require Import Total PureEval.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Fields Cells MainState Norm.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Definition vec_ids:=[QS._z;QS._z_rot;QS._axis].
Definition vf_id(i:nat):=match i with 0%nat=>QS._x|1%nat=>QS._y|_=>QS._z end.
Definition vf id i:=Efield(Evalof(Evar id vtype)vtype)(vf_id i)tfloat.
Definition vr id i:=Evalof(vf id i)tfloat.
Lemma vec_type:forall id,In id vec_ids->sty id=vtype.
Proof. intros id[EQ|[EQ|[EQ|BAD]]];try contradiction;subst id;reflexivity. Qed.
Lemma vec_local:forall id,In id vec_ids->In id locals_ids.
Proof. intros id[EQ|[EQ|[EQ|BAD]]];try contradiction;subst id;cbn;auto 10. Qed.
Lemma vf_location:forall e m id b i,
 e!id=Some(b,vtype)->(i<3)%nat->
 pure_lval QE.ge e m(vf id i)=Some(b,Ptrofs.repr(4*Z.of_nat i),Full).
Proof.
 intros;unfold vf;cbn[pure_lval pure_rval];rewrite H.
 destruct i as[|[|[|i]]];try lia;reflexivity.
Qed.
Lemma vf_read:forall e m id b i x,
 e!id=Some(b,vtype)->(i<3)%nat->
 Mem.load Mfloat32 m b(4*Z.of_nat i)=Some(Vsingle x)->
 pure_rval QE.ge e m(vr id i)=Some(Vsingle x).
Proof.
 intros e m id b i x LOOK I LD.
 eapply LocalMemory.read_location_rvalue with(ch:=Mfloat32)(b:=b)(ofs:=Ptrofs.repr(4*Z.of_nat i));try reflexivity.
 - apply vf_location;assumption.
 - unfold Mem.loadv;rewrite Ptrofs.unsigned_repr by(change(0<=4*Z.of_nat i<=18446744073709551615);lia).
   rewrite zle_true;[exact LD|change(4*Z.of_nat i+4<=18446744073709551616);lia].
Qed.
Inductive FloatForm(done:list(ident*nat)):expr->Prop:=
| ff_local:forall id i,In id vec_ids->(i<3)%nat->In(id,i)done->FloatForm done(vr id i)
| ff_bin:forall op a b,In op[Oadd;Osub;Omul]->FloatForm done a->FloatForm done b->FloatForm done(Ebinop op a b tfloat)
| ff_one:forall a,FloatForm done a->FloatForm done(Ebinop Oadd(Eval(Vint(Int.repr 1))tint)a tfloat).
Lemma ff_type:forall done a,FloatForm done a->typeof a=tfloat.
Proof. intros done a H;destruct H;reflexivity. Qed.
Lemma ff_simple:forall done a,FloatForm done a->simple a=true.
Proof. intros done a H;induction H;cbn[simple];try rewrite IHFloatForm1,IHFloatForm2;try rewrite IHFloatForm;reflexivity. Qed.
Lemma ff_eval:forall original e xs m done a,
 Live original e xs m done->FloatForm done a->exists x,pure_rval QE.ge e m a=Some(Vsingle x).
Proof.
 intros original e xs m done a L F;induction F.
 - destruct(ml_ready _ _ _ _ _ L id i H1)as[b[LOOK[W[x LD]]]].
   rewrite(vec_type _ H)in LOOK;exists x;eapply vf_read;eauto.
 - destruct IHF1 as[x X];destruct IHF2 as[y Y].
   destruct H as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst op.
   all:eexists;rewrite Norm.float_bin with(x:=x)(y:=y);try solve[eapply ff_type;eassumption];try eassumption;reflexivity.
 - destruct IHF as[x X].
   change(exists y,(match pure_rval QE.ge e m a with Some v=>sem_binary_operation QE.ge Oadd(Vint(Int.repr 1))tint v(typeof a)m|None=>None end)=Some(Vsingle y)).
   rewrite X,(ff_type _ _ F);eexists;reflexivity.
Qed.
Inductive Rhs(done:list(ident*nat)):expr->Prop:=
| rhs_float:forall a,FloatForm done a->Rhs done a
| rhs_double:forall x,Rhs done(Eval(Vfloat x)tdouble).
Lemma rhs_simple:forall done a,Rhs done a->simple a=true.
Proof. intros done a H;destruct H;[eapply ff_simple;eauto|reflexivity]. Qed.
Lemma rhs_eval:forall original e xs m done a,
 Live original e xs m done->Rhs done a->
 exists v x,pure_rval QE.ge e m a=Some v/\sem_cast v(typeof a)tfloat m=Some(Vsingle x).
Proof.
 intros original e xs m done a L F;destruct F.
 - destruct(ff_eval _ _ _ _ _ _ L H)as[x X];exists(Vsingle x),x;split;[exact X|rewrite(ff_type _ _ H);reflexivity].
 - exists(Vfloat x),(Float.to_single x);split;reflexivity.
Qed.
Theorem local_assignment:forall original e xs m done id i rhs Q f k,
 Live original e xs m done->In id vec_ids->(i<3)%nat->Rhs done rhs->
 (forall mf,Live original e xs mf((id,i)::done)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo(Eassign(vf id i)rhs tfloat))k e m).
Proof.
 intros original e xs m done id i rhs Q f k L ID I FORM END.
 destruct(ml_all _ _ _ _ _ L id(vec_local _ ID))as[b LOOK].
 pose proof(vec_type _ ID)as TY;rewrite TY in LOOK.
 assert(W:Mem.valid_access m Mfloat32 b(4*Z.of_nat i)Writable).
 { eapply local_float_access with(ty:=vtype)(n:=3%nat);[exact(ml_locals _ _ _ _ _ L)|exact LOOK|reflexivity|exact I]. }
 destruct(rhs_eval _ _ _ _ _ _ L FORM)as[v[x[RV CAST]]].
 destruct(Mem.valid_access_store m Mfloat32 b(4*Z.of_nat i)(Vsingle x)W)as[mf ST].
 eapply atomic_cast with(b:=b)(p:=Ptrofs.repr(4*Z.of_nat i))(v:=v)(x:=x)(mf:=mf).
 - reflexivity.
 - eapply rhs_simple;exact FORM.
 - reflexivity.
 - apply vf_location;assumption.
 - exact RV.
 - exact CAST.
 - rewrite Ptrofs.unsigned_repr by(change(0<=4*Z.of_nat i<=18446744073709551615);lia);change(4*Z.of_nat i+4<=18446744073709551616);lia.
 - rewrite Ptrofs.unsigned_repr by(change(0<=4*Z.of_nat i<=18446744073709551615);lia);exact ST.
 - apply END;eapply add_ready with(b:=b).
   + eapply MainState.after_store;[exact L| |exact W|exact ST].
     intros ip bp pp IN slot LP;intro EQ;subst slot.
     apply(local_param_distinct _ _ _ _ _ _ _ (ml_locals _ _ _ _ _ L)(vec_local _ ID));[rewrite TY;exact LOOK|exact LP|reflexivity].
   + rewrite TY;exact LOOK.
   + eapply single_written;eauto.
Qed.
Theorem external_assignment:forall original e xs m done id target p i rhs Q f k,
 Live original e xs m done->In(id,(target,p))xs->(i<4)%nat->FloatForm done rhs->
 (forall mf,Live original e xs mf done->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo(Eassign(at_field id i)rhs tfloat))k e m).
Proof.
 intros original e xs m done id target p i rhs Q f k L IN I FORM END.
 pose proof(ml_objects _ _ _ _ _ L id target p IN)as QM.
 destruct(ml_rep _ _ _ _ _ L id target p IN)as[slot[LOOK PTR]].
 destruct(ff_eval _ _ _ _ _ _ L FORM)as[x RV].
 destruct(Mem.valid_access_store m Mfloat32 target(offset p i)(Vsingle x)(q_write _ _ _ QM i I))as[mf ST].
 eapply atomic_single with(b:=target)(p:=Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)))(x:=x)(mf:=mf).
 - reflexivity.
 - eapply ff_simple;exact FORM.
 - reflexivity.
 - eapply Fields.location;eauto.
 - exact RV.
 - eapply ff_type;exact FORM.
 - rewrite address_unsigned by(eauto using q_bound);unfold offset;pose proof(q_bound _ _ _ QM);lia.
 - rewrite address_unsigned by(eauto using q_bound);exact ST.
 - apply END;eapply MainState.after_store;[exact L| |eapply q_write;eauto|exact ST].
   intros ip b pp IX bp LP;intro EQ;subst bp.
   exact(loc_fresh _ _ _ _ (ml_locals _ _ _ _ _ L)target(q_valid _ _ _ (ml_old _ _ _ _ _ L id target p IN))ip qptr LP).
Qed.
''')
print('main formulas and original local/external assignments authored')
