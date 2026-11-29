From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Fields Cells Algebra.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Definition inputs bo po bi pi:Inputs:=[(QS._qo,(bo,po));(QS._qi,(bi,pi))].
Definition rhs i:=if Nat.eqb i 0 then Evalof(at_field QS._qi i)tfloat else Eunop Oneg(Evalof(at_field QS._qi i)tfloat)tfloat.
Record Live(original:mem)(e:env)(m:mem)(bo:block)(po:ptrofs)(bi:block)(pi:ptrofs)(done:list nat):Prop:={
 il_locals:Locals original e m(vars(inputs bo po bi pi));
 il_rep:Rep e m(inputs bo po bi pi);
 il_input:QMemory m bi pi;
 il_bound:base po+16<=Ptrofs.modulus;
 il_write:forall i,(i<4)%nat->Mem.valid_access m Mfloat32 bo(offset po i)Writable;
 il_frame:Except original bo m;
 il_old:Mem.valid_block original bo;
 il_ready:forall i,In i done->Single m bo(offset po i)
}.
Lemma after_store:forall original e m bo po bi pi done i x mf,
 Live original e m bo po bi pi done->(i<4)%nat->
 Mem.store Mfloat32 m bo(offset po i)(Vsingle x)=Some mf->
 Live original e mf bo po bi pi(i::done).
Proof.
 intros original e m bo po bi pi done i x mf L I ST;constructor.
 - eapply locals_store;[exact(il_locals _ _ _ _ _ _ _ _ L)|exact ST].
 - intros id b p IN;destruct(il_rep _ _ _ _ _ _ _ _ L id b p IN)as[bp[LOOK LOAD]].
   exists bp;split;[exact LOOK|];erewrite Mem.load_store_other;[exact LOAD|exact ST|left].
   intro EQ;subst bp;exact(loc_fresh _ _ _ _ (il_locals _ _ _ _ _ _ _ _ L)bo(il_old _ _ _ _ _ _ _ _ L)id qptr LOOK).
 - eapply q_any_single_store;[exact(il_input _ _ _ _ _ _ _ _ L)|apply(il_write _ _ _ _ _ _ _ _ L i I)|exact ST].
 - exact(il_bound _ _ _ _ _ _ _ _ L).
 - intros;eapply Mem.store_valid_access_1;[exact ST|eapply il_write;eauto].
 - eapply except_store_trans;[exact(il_frame _ _ _ _ _ _ _ _ L)|apply(il_write _ _ _ _ _ _ _ _ L i I)|exact ST].
 - exact(il_old _ _ _ _ _ _ _ _ L).
 - intros j[EQ|IN];[subst j;eapply single_written;[apply(il_write _ _ _ _ _ _ _ _ L i I)|exact ST]|].
   eapply single_store;[apply(il_ready _ _ _ _ _ _ _ _ L j IN)|apply(il_write _ _ _ _ _ _ _ _ L i I)|exact ST].
Qed.
Lemma step_total:forall original e m bo po bi pi done i Q f k,
 Live original e m bo po bi pi done->(i<4)%nat->
 (forall mf,Live original e mf bo po bi pi(i::done)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo(Eassign(at_field QS._qo i)(rhs i)tfloat))k e m).
Proof.
 intros original e m bo po bi pi done i Q f k L I END.
 destruct(il_rep _ _ _ _ _ _ _ _ L QS._qo bo po ltac:(left;reflexivity))as[bout[LO PO]].
 destruct(il_rep _ _ _ _ _ _ _ _ L QS._qi bi pi ltac:(right;left;reflexivity))as[bin[LI PI]].
 pose proof(il_input _ _ _ _ _ _ _ _ L)as IN.
 destruct(q_read _ _ _ IN i I)as[x LD].
 assert(RV:pure_rval QE.ge e m(Evalof(at_field QS._qi i)tfloat)=Some(Vsingle x)).
 { eapply Fields.read;eauto using q_bound. }
 assert(RHS:exists y,pure_rval QE.ge e m(rhs i)=Some(Vsingle y)).
 { unfold rhs;destruct(Nat.eqb i 0);[eauto|].
   exists(Float32.neg x);change((match pure_rval QE.ge e m(Evalof(at_field QS._qi i)tfloat)with Some v=>sem_unary_operation Oneg v tfloat m|None=>None end)=Some(Vsingle(Float32.neg x)));rewrite RV;reflexivity. }
 destruct RHS as[y RY].
 destruct(Mem.valid_access_store m Mfloat32 bo(offset po i)(Vsingle y)(il_write _ _ _ _ _ _ _ _ L i I))as[mf ST].
 eapply atomic_single with(b:=bo)(p:=Ptrofs.add po(Ptrofs.repr(4*Z.of_nat i)))(x:=y)(mf:=mf).
 - reflexivity.
 - unfold rhs;destruct(Nat.eqb i 0);reflexivity.
 - reflexivity.
 - eapply Fields.location;eauto.
 - exact RY.
 - unfold rhs;destruct(Nat.eqb i 0);reflexivity.
 - rewrite address_unsigned by(eauto using il_bound);unfold offset;pose proof(il_bound _ _ _ _ _ _ _ _ L);lia.
 - rewrite address_unsigned by(eauto using il_bound);exact ST.
 - apply END;eapply after_store;eauto.
Qed.
Lemma body_shape:fn_body QS.f_float_quat_invert=sequence4(fun i=>Eassign(at_field QS._qo i)(rhs i)tfloat).
Proof. reflexivity. Qed.
Theorem invert_total:forall original bo po bi pi,
 base po+16<=Ptrofs.modulus->
 (forall i,(i<4)%nat->Mem.valid_access original Mfloat32 bo(offset po i)Writable)->
 QMemory original bi pi->
 forall Q base,is_call_cont base->
 (forall mf,Except original bo mf->QMemory mf bo po->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_invert)[Vptr bo po;Vptr bi pi]base original).
Proof.
 intros original bo po bi pi B W IN Q base BASE END.
 assert(OLD:Mem.valid_block original bo)by(eapply access_valid;apply(W 0%nat);lia).
 destruct(allocate_ptrs(inputs bo po bi pi)original ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[m[AL[BIND[L[REP F]]]]]]].
 assert(LIVE:Live original e m bo po bi pi []).
 { constructor;auto.
   - eapply q_after_frame;eauto.
   - intros;eapply frame_access;[exact F|apply W;assumption].
   - apply except_of_frame;exact F.
   - intros i BAD;contradiction. }
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;unfold sequence4;apply Control.sequence_total.
   eapply step_total;[exact LIVE|lia|];intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply step_total;[exact L1|lia|];intros m2 L2;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply step_total;[exact L2|lia|];intros m3 L3;apply Control.skip_sequence_total.
   eapply step_total;[exact L3|lia|];intros m4 L4.
   destruct(free_except original bo e m4(vars(inputs bo po bi pi))(il_locals _ _ _ _ _ _ _ _ L4)(il_frame _ _ _ _ _ _ _ _ L4))as[mf[FREE FR]].
   assert(KEEP:forall ch b z,(forall id ty,e!id=Some(b,ty)->False)->Mem.load ch mf b z=Mem.load ch m4 b z).
   { destruct(free_environment QE.ge e m4(loc_sep _ _ _ _ (il_locals _ _ _ _ _ _ _ _ L4))(loc_free _ _ _ _ (il_locals _ _ _ _ _ _ _ _ L4)))as[other[F2[K A]]];rewrite FREE in F2;injection F2 as EQ;subst other;exact K. }
   eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;[exact FR|]].
   constructor;[exact B| |].
   + intros i I;eapply ex_access;[exact FR|apply W;exact I].
   + intros i I;destruct(il_ready _ _ _ _ _ _ _ _ L4 i ltac:(destruct i as[|[|[|[|i]]]];simpl;auto;lia))as[VA[x LD]].
     exists x;rewrite KEEP;[exact LD|].
     apply(loc_fresh _ _ _ _ (il_locals _ _ _ _ _ _ _ _ L4)bo OLD).
Qed.
Print Assumptions invert_total.
