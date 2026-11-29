From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigInitSupport Require Import Control.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Cells.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Definition vtype:=Tstruct QS._FloatVect3 noattr.
Definition locals_ids:=[QS._z;QS._z_rot;QS._qinv;QS._axis].
Definition sty id:=if Pos.eqb id QS._qinv then qtype else vtype.
Definition width id:=if Pos.eqb id QS._qinv then 4%nat else 3%nat.
Definition ds:=fn_params QS.f_float_quat_tilt_twist++fn_vars QS.f_float_quat_tilt_twist.
Definition inputs bt pt bw pw bq pq:Inputs:=[(QS._tilt,(bt,pt));(QS._twist,(bw,pw));(QS._quat,(bq,pq))].
Definition Ready(e:env)(m:mem)(done:list(ident*nat)):Prop:=forall id i,In(id,i)done->
 exists b,e!id=Some(b,sty id)/\Single m b(4*Z.of_nat i).
Record Live(original:mem)(e:env)(xs:Inputs)(m:mem)(done:list(ident*nat)):Prop:={
 ml_locals:Locals original e m ds;
 ml_rep:Rep e m xs;
 ml_objects:Objects m xs;
 ml_old:Objects original xs;
 ml_all:forall id,In id locals_ids->exists b,e!id=Some(b,sty id);
 ml_ready:Ready e m done
}.
Lemma local_size:forall id,sizeof QE.ge(sty id)=4*Z.of_nat(width id).
Proof. intros;unfold sty,width;destruct(Pos.eqb id QS._qinv);reflexivity. Qed.
Lemma local_param_distinct:forall original e m id b ip bp,
 Locals original e m ds->In id locals_ids->
 e!id=Some(b,sty id)->e!ip=Some(bp,qptr)->b<>bp.
Proof.
 intros original e m id b ip bp L ID LOOK PTR EQ;subst bp.
 pose proof(loc_sep _ _ _ _ L id ip b(sty id)qptr LOOK PTR)as E;subst ip;rewrite LOOK in PTR;injection PTR as T;unfold sty in T;destruct(Pos.eqb id QS._qinv);discriminate.
Qed.
Lemma after_store:forall original e xs m done b z x mf,
 Live original e xs m done->
 (forall id bp pp,In(id,(bp,pp))xs->forall slot,e!id=Some(slot,qptr)->slot<>b)->
 Mem.valid_access m Mfloat32 b z Writable->
 Mem.store Mfloat32 m b z(Vsingle x)=Some mf->
 Live original e xs mf done.
Proof.
 intros original e xs m done b z x mf L SEP VA ST;constructor.
 - eapply locals_store;[exact(ml_locals _ _ _ _ _ L)|exact ST].
 - intros id bp pp IN;destruct(ml_rep _ _ _ _ _ L id bp pp IN)as[slot[LOOK LOAD]].
   exists slot;split;[exact LOOK|];erewrite Mem.load_store_other;[exact LOAD|exact ST|left;eapply SEP;eauto].
 - intros id bp pp IN;eapply q_any_single_store;[apply(ml_objects _ _ _ _ _ L id bp pp IN)|exact VA|exact ST].
 - exact(ml_old _ _ _ _ _ L).
 - exact(ml_all _ _ _ _ _ L).
 - intros id i IN;destruct(ml_ready _ _ _ _ _ L id i IN)as[bb[LOOK CELL]].
   exists bb;split;[exact LOOK|];eapply single_store;eauto.
Qed.
Lemma add_ready:forall original e xs m done id i b,
 Live original e xs m done->e!id=Some(b,sty id)->Single m b(4*Z.of_nat i)->
 Live original e xs m((id,i)::done).
Proof.
 intros original e xs m done id i b L LOOK CELL;constructor;try solve[destruct L;assumption].
 intros id' j[EQ|IN];[inversion EQ;subst;eauto|eapply ml_ready;eauto].
Qed.
Lemma after_external:forall original e xs m done target mf,
 Live original e xs m done->Mem.valid_block original target->Except m target mf->
 Live original e xs mf done.
Proof.
 intros original e xs m done target mf L OLD F;constructor.
 - eapply locals_access;[exact(ml_locals _ _ _ _ _ L)|exact(ex_access _ _ _ F)].
 - intros id b p IN;destruct(ml_rep _ _ _ _ _ L id b p IN)as[slot[LOOK LD]].
   exists slot;split;[exact LOOK|];rewrite(ex_load _ _ _ F Mint64 slot 0);[exact LD| |eapply Mem.load_valid_access;exact LD].
   intro EQ;subst slot;exact(loc_fresh _ _ _ _ (ml_locals _ _ _ _ _ L)target OLD id qptr LOOK).
 - intros id b p IN;eapply ex_quat;[exact F|eapply ml_objects;eauto].
 - exact(ml_old _ _ _ _ _ L).
 - exact(ml_all _ _ _ _ _ L).
 - intros id i IN;destruct(ml_ready _ _ _ _ _ L id i IN)as[b[LOOK C]].
   exists b;split;[exact LOOK|];eapply single_except;[exact F| |exact C].
   intro EQ;subst b;exact(loc_fresh _ _ _ _ (ml_locals _ _ _ _ _ L)target OLD id(sty id)LOOK).
Qed.
Record Outside(m:mem)(target:block)(mf:mem):Prop:={
 out_access:forall ch b z p,Mem.valid_access m ch b z p->Mem.valid_access mf ch b z p;
 out_load:forall ch b z,b<>target->Mem.valid_access m ch b z Readable->Mem.load ch mf b z=Mem.load ch m b z
}.
Lemma outside_except:forall m b mf,Except m b mf->Outside m b mf.
Proof. intros;constructor;intros;eauto using ex_access,ex_load. Qed.
Lemma after_local:forall original e xs m done id target mf,
 Live original e xs m done->In id locals_ids->e!id=Some(target,sty id)->
 (forall id' i,In(id',i)done->id'<>id)->
 Outside m target mf->Live original e xs mf done.
Proof.
 intros original e xs m done id target mf L ID LOOK NOT F;constructor.
 - eapply locals_access;[exact(ml_locals _ _ _ _ _ L)|exact(out_access _ _ _ F)].
 - intros ip b p IN;destruct(ml_rep _ _ _ _ _ L ip b p IN)as[slot[LP LD]].
   exists slot;split;[exact LP|];rewrite(out_load _ _ _ F Mint64 slot 0);[exact LD| |eapply Mem.load_valid_access;exact LD].
   intro EQ;subst slot;exact(local_param_distinct _ _ _ _ _ _ _ (ml_locals _ _ _ _ _ L)ID LOOK LP eq_refl).
 - intros ip b p IN;pose proof(ml_objects _ _ _ _ _ L ip b p IN)as QM;constructor;[exact(q_bound _ _ _ QM)| |].
   + intros;eapply out_access;[exact F|eapply q_write;eauto].
   + intros i I;destruct(q_read _ _ _ QM i I)as[x LD];exists x;rewrite(out_load _ _ _ F Mfloat32 b(offset p i));[exact LD| |eapply Mem.load_valid_access;exact LD].
     intro EQ;subst b;exact(loc_fresh _ _ _ _ (ml_locals _ _ _ _ _ L)target(q_valid _ _ _ (ml_old _ _ _ _ _ L ip target p IN))id(sty id)LOOK).
 - exact(ml_old _ _ _ _ _ L).
 - exact(ml_all _ _ _ _ _ L).
 - intros id' i IN;destruct(ml_ready _ _ _ _ _ L id' i IN)as[b[LP[W[x LD]]]].
   exists b;split;[exact LP|];split;[eapply out_access;eauto|].
   exists x;rewrite(out_load _ _ _ F Mfloat32 b(4*Z.of_nat i));[exact LD| |eapply Mem.load_valid_access;exact LD].
   eapply local_distinct;[exact(ml_locals _ _ _ _ _ L)|eapply NOT;exact IN|exact LP|exact LOOK].
Qed.
Theorem initialize:forall original bt pt bw pw bq pq,
 Objects original(inputs bt pt bw pw bq pq)->
 exists e ma m,
 do_alloc_variables QE.ge empty_env original ds=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(fn_params QS.f_float_quat_tilt_twist)[Vptr bt pt;Vptr bw pw;Vptr bq pq]=Some m/\
 Live original e(inputs bt pt bw pw bq pq)m [].
Proof.
 intros original bt pt bw pw bq pq OB;set(xs:=inputs bt pt bw pw bq pq).
 destruct(allocate_vars ds original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[AL[L[F ALL]]]]].
 assert(LP:forall id,In id(map fst xs)->exists b,e!id=Some(b,qptr)).
 { intros id IN;apply ALL;unfold xs,inputs in IN;cbn in IN;destruct IN as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst id;vm_compute;auto 10. }
 destruct(bind_ptrs xs original e ma ds ltac:(vm_compute;repeat constructor;simpl;intuition discriminate)L LP)as[m[BIND[LM[A[REP LOAD]]]]].
 assert(FM:Frame original m).
 { constructor.
   - intros;eapply A;eapply frame_access;eauto.
   - intros ch b z VA;rewrite LOAD;[eapply frame_load;eauto|].
     intros id IN LOOK;exact(loc_fresh _ _ _ _ L b(access_valid _ _ _ _ _ VA)id qptr LOOK). }
 exists e,ma,m;split;[exact AL|];split;[apply sem_bind_parameters_complete;exact BIND|].
 constructor;auto.
 - intros id b p IN;eapply q_after_frame;[exact FM|eapply OB;eauto].
 - intros id IN;apply ALL;unfold locals_ids in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|BAD]]]];try contradiction;subst id;vm_compute;auto 10.
 - intros id i BAD;contradiction.
Qed.

Definition fields(id:ident)(n:nat):list(ident*nat):=map(fun i=>(id,i))(seq 0 n).
Lemma fields_in:forall id n i,(i<n)%nat->In(id,i)(fields id n).
Proof. intros;apply in_map;apply in_seq;lia. Qed.
Lemma extend_ready:forall original e xs m done added,
 Live original e xs m done->Ready e m added->Live original e xs m(added++done).
Proof.
 intros original e xs m done added L R;constructor;try solve[destruct L;assumption].
 intros id i IN;apply in_app_iff in IN;destruct IN;[apply R;assumption|eapply ml_ready;eauto].
Qed.
Lemma ready_value:forall original e xs m done id i b,
 Live original e xs m done->In(id,i)done->e!id=Some(b,sty id)->
 exists x,Mem.load Mfloat32 m b(4*Z.of_nat i)=Some(Vsingle x).
Proof.
 intros original e xs m done id i b L IN LOOK;destruct(ml_ready _ _ _ _ _ L id i IN)as[b'[LP[W[x LD]]]].
 rewrite LOOK in LP;injection LP as E;subst b';eauto.
Qed.
