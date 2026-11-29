From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveGuidanceAllOrder Require Import AtomicDenotation.
From FiveGuidanceSoftwareProof Require Import LocalMemory.
From FiveQuatCompInvProof Require Import QuatMemory Locals Norm Atomic CallAssign Frame.
Import ListNotations.
Local Open Scope Z_scope.
Module QS:=FiveQuatCompInv.Source.
Module QE:=FiveQuatCompInv.Execution.
Local Transparent QE.ge.
Definition norm_ty:=Tfunction[qptr]tfloat cc_default.
Definition norm_rf:=Evalof(Evar QS._float_quat_norm norm_ty)norm_ty.
Definition norm_call:=Ecall norm_rf(Econs qread Enil)tfloat.
Definition nr:=Evalof(Evar QS._qnorm tfloat)tfloat.
Definition update i:=Eassign(field i)(Ebinop Odiv(Evalof(field i)tfloat)nr tfloat)tfloat.
Definition updates:=Ssequence(Sdo(update 0))(Ssequence(Sdo(update 1))(Ssequence(Sdo(update 2))(Sdo(update 3)))).
Definition test:=Ebinop Ogt nr(Eval(Vsingle(Float32.of_bits(Int.repr 8388608)))tfloat)tint.
Definition tail:=Sifthenelse test updates Sskip.
Lemma body_shape:fn_body QS.f_float_quat_normalize=
 Ssequence(Sdo(Eassign(Evar QS._qnorm tfloat)norm_call tfloat))tail.
Proof. reflexivity. Qed.
Record Live(original:mem)(e:env)(m:mem)(bp bn b:block)(p:ptrofs)(r:float32):Prop:={
 live_locals:Locals original e m(decls true);
 live_q:QMemory m b p;
 live_qlook:e!QS._q=Some(bp,qptr);
 live_nlook:e!QS._qnorm=Some(bn,tfloat);
 live_ptr:Mem.load Mint64 m bp 0=Some(Vptr b p);
 live_norm:Mem.load Mfloat32 m bn 0=Some(Vsingle r);
 live_original:Mem.valid_block original b;
 live_frame:Except original b m
}.
Lemma live_store:forall original e m bp bn b p r i x mf,
 Live original e m bp bn b p r->(i<4)%nat->
 Mem.store Mfloat32 m b(offset p i)(Vsingle x)=Some mf->
 Live original e mf bp bn b p r.
Proof.
 intros original e m bp bn b p r i x mf L I ST.
 assert(BP:b<>bp).
 { intro E;subst bp;exact(loc_fresh _ _ _ _ (live_locals _ _ _ _ _ _ _ _ L) b(live_original _ _ _ _ _ _ _ _ L) QS._q qptr(live_qlook _ _ _ _ _ _ _ _ L)). }
 assert(BN:b<>bn).
 { intro E;subst bn;exact(loc_fresh _ _ _ _ (live_locals _ _ _ _ _ _ _ _ L) b(live_original _ _ _ _ _ _ _ _ L) QS._qnorm tfloat(live_nlook _ _ _ _ _ _ _ _ L)). }
 constructor;eauto using live_qlook,live_nlook,live_original.
 - eapply locals_store;eauto using live_locals.
 - eapply q_after_store;eauto using live_q.
 - erewrite Mem.load_store_other;[eapply live_ptr;eauto|exact ST|left;congruence].
 - erewrite Mem.load_store_other;[eapply live_norm;eauto|exact ST|left;congruence].
 - eapply except_store_trans;[eapply live_frame;eauto|eapply q_write;[eapply live_q;eauto|exact I]|exact ST].
Qed.
Lemma update_eval:forall original e m bp bn b p r i,
 Live original e m bp bn b p r->(i<4)%nat->
 exists mf v,atomic_eval QE.ge e m(update i)=Some(v,mf)/\Live original e mf bp bn b p r.
Proof.
 intros original e m bp bn b p r i L I.
 pose proof(live_q _ _ _ _ _ _ _ _ L)as QM.
 destruct(q_read _ _ _ QM i I)as[x RD].
 assert(PL:pure_lval QE.ge e m(field i)=Some(b,Ptrofs.add p(Ptrofs.repr(4*Z.of_nat i)),Full)).
 { eapply field_location;eauto using live_qlook,live_ptr. }
 assert(R:pure_rval QE.ge e m(Ebinop Odiv(Evalof(field i)tfloat)nr tfloat)=Some(Vsingle(Float32.div x r))).
 { rewrite Norm.float_bin with(x:=x)(y:=r);try reflexivity.
   - eapply field_read;eauto using live_qlook,live_ptr,q_bound.
   - unfold nr;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto using live_nlook,live_norm. }
 destruct(Mem.valid_access_store m Mfloat32 b(offset p i)(Vsingle(Float32.div x r))(q_write _ _ _ QM i I))as[mf ST].
 exists mf,(Vsingle(Float32.div x r));split;[|eapply live_store;eauto].
 unfold update;cbn[atomic_eval typeof];rewrite dec_eq_true.
 change(PureEval.pure_lval QE.ge e m(field i))with(PureDenotation.pure_lval QE.ge e m(field i))in PL.
 rewrite PL.
 change(PureDenotation.pure_rval QE.ge e m(Ebinop Odiv(Evalof(field i)tfloat)nr tfloat)=Some(Vsingle(Float32.div x r)))in R.
 rewrite R;cbn[commit typeof field].
 cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite address_unsigned by(eauto using q_bound).
 rewrite CallAssign.same_float_cast.
 rewrite zle_true;[rewrite ST;reflexivity|].
 cbn[size_chunk];unfold offset;pose proof(q_bound _ _ _ QM);lia.
Qed.
Lemma update_total:forall original e m bp bn b p r i Q k,
 Live original e m bp bn b p r->(i<4)%nat->
 (forall mf,Live original e mf bp bn b p r->Total.total QE.ge Q(State QS.f_float_quat_normalize Sskip k e mf))->
 Total.total QE.ge Q(State QS.f_float_quat_normalize(Sdo(update i))k e m).
Proof.
 intros;destruct(update_eval _ _ _ _ _ _ _ _ _ H H0)as[mf[v[EV L]]].
 apply Control.do_total;eapply Atomic.atomic_do_prefix_total;[|exact EV|apply H1;exact L].
 unfold update,field,nr,qread;reflexivity.
Qed.
Theorem tail_total:forall original e m bp bn b p r Q base,
 Live original e m bp bn b p r->is_call_cont base->
 (forall mf,Except original b mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(State QS.f_float_quat_normalize tail base e m).
Proof.
 intros original e m bp bn b p r Q base L BASE END.
 assert(FIN:forall mf,Live original e mf bp bn b p r->
 Total.total QE.ge Q(State QS.f_float_quat_normalize Sskip base e mf)).
 { intros mf LF;destruct(free_except original b e mf(decls true)(live_locals _ _ _ _ _ _ _ _ LF)(live_frame _ _ _ _ _ _ _ _ LF))as[fin[FREE FR]].
   eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;exact FR]. }
 assert(TEST:pure_rval QE.ge e m test=
 Some(Val.of_bool(Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608))))).
 { unfold test;rewrite Norm.float_bin with(x:=r)(y:=Float32.of_bits(Int.repr 8388608));try reflexivity.
   unfold nr;eapply LocalMemory.read_scalar_local with(ch:=Mfloat32);try reflexivity;eauto using live_nlook,live_norm. }
 unfold tail;eapply Control.if_pure_total with(v:=Val.of_bool(Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608))))
 (choice:=Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608))).
 - reflexivity.
 - exact TEST.
 - destruct(Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608)));reflexivity.
 - destruct(Float32.cmp Cgt r(Float32.of_bits(Int.repr 8388608))).
   + unfold updates;apply Control.sequence_total.
     eapply update_total;[exact L|lia|];intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total.
     eapply update_total;[exact L1|lia|];intros m2 L2;apply Control.skip_sequence_total;apply Control.sequence_total.
     eapply update_total;[exact L2|lia|];intros m3 L3;apply Control.skip_sequence_total.
     eapply update_total;[exact L3|lia|];exact FIN.
   + apply FIN;exact L.
Qed.
Definition local_slot(id:ident)(bb:block)(a:expr):Prop:=a=Evar id tfloat\/a=Eloc bb Ptrofs.zero Full tfloat.
Lemma local_slot_data:forall e m id bb,e!id=Some(bb,tfloat)->forall lhs,local_slot id bb lhs->
 simple lhs=true/\typeof lhs=tfloat/\forall mf,Frame m mf->pure_lval QE.ge e mf lhs=Some(bb,Ptrofs.zero,Full).
Proof.
 intros e m id bb LOOK lhs[EQ|EQ];subst lhs;repeat split;try reflexivity;intros.
 cbn[pure_lval];rewrite LOOK,dec_eq_true;reflexivity.
Qed.
Lemma local_slot_lred:forall e m id bb lhs from C a a' mf,
 e!id=Some(bb,tfloat)->local_slot id bb lhs->context from LV C->from=LV->lhs=C a->lred QE.ge e a m a' mf->mf=m/\local_slot id bb(C a').
Proof.
 intros e m id bb lhs from C a a' mf LOOK SLOT CT KIND EQ LR;subst from.
 destruct SLOT as[SL|SL];subst lhs;inversion CT;subst;cbn in EQ;try discriminate;subst a;inversion LR;subst;try congruence;
 match goal with H:e!id=Some _|-_=>rewrite LOOK in H;inversion H;subst;split;[reflexivity|right;reflexivity]end.
Qed.
Lemma local_slot_rred:forall(e:env)m id bb lhs C a a' t mf,
 local_slot id bb lhs->context RV LV C->lhs=C a->rred QE.ge a m t a' mf->mf=m/\local_slot id bb(C a').
Proof. intros e m id bb lhs C a a' t mf[SL|SL]CT EQ RR;subst lhs;inversion CT;subst;cbn in EQ;discriminate. Qed.
Lemma norm_pure_call:forall original e m bp b p,
 Locals original e m(decls true)->e!QS._q=Some(bp,qptr)->
 Mem.load Mint64 m bp 0=Some(Vptr b p)->
 CallPrefix.pure_call QE.ge e m norm_call(Internal QS.f_float_quat_norm)[Vptr b p]tfloat.
Proof.
 intros original e m bp b p L LOOK PTR.
 unfold CallPrefix.pure_call,norm_call.
 exists norm_rf,(Econs qread Enil),(Vptr 58%positive Ptrofs.zero),(Econs(Eval(Vptr b p)qptr)Enil).
 repeat split;try reflexivity.
 - unfold norm_rf;cbn[pure_rval pure_lval].
   rewrite(loc_none _ _ _ _ L QS._float_quat_norm ltac:(vm_compute;intuition discriminate)).
   vm_compute;reflexivity.
 - cbn[CallPrefix.pure_args];rewrite(pointer_read _ _ _ _ _ LOOK PTR);reflexivity.
 - eapply red_call with(tyargs:=[qptr])(tyres:=tfloat)(cconv:=cc_default);try reflexivity.
   constructor;[reflexivity|constructor].
Qed.
Theorem normalize_total:forall original b p,QMemory original b p->
 forall Q base,is_call_cont base->
 (forall mf,Except original b mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_normalize)[Vptr b p]base original).
Proof.
 intros original b p QM Q base BASE END.
 destruct(allocate_locals true original b p)as[e[ma[m[bp[AL[BIND[LOOK[PTR[L FRAME]]]]]]]]].
 assert(QM':QMemory m b p)by(eapply q_after_frame;eauto).
 assert(NLOOK:exists bn,e!QS._qnorm=Some(bn,tfloat)).
 { destruct(FiveGuidanceAllocation.StackAllocation.allocated_variable QE.ge(decls true)empty_env original QS._qnorm tfloat(decls_nodup true)ltac:(right;left;reflexivity))as[bn[NL REST]].
   rewrite AL in NL;exists bn;exact NL. }
 destruct NLOOK as[bn NLOOK].
 destruct(Norm.norm_total m b p QM')as[res CALL].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;apply Control.sequence_total;apply Control.do_total.
   eapply CallAssign.assignment_call_prefix_total with(Slot:=local_slot QS._qnorm bn)(b:=bn)(p:=Ptrofs.zero)
   (fd:=Internal QS.f_float_quat_norm)(args:=[Vptr b p])(res:=res).
   + eapply local_slot_data;eauto.
   + intros;eapply local_slot_lred;eauto.
   + intros;eapply local_slot_rred;eauto.
   + exists(Evar QS._qnorm tfloat),norm_call;split;[reflexivity|split;[left;reflexivity|eapply norm_pure_call;eauto]].
   + rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia.
   + exact(CALL Q).
   + intros mf FR.
     assert(LF:Locals original e mf(decls true))by(eapply locals_frame;eauto).
     assert(QF:QMemory mf b p)by(eapply q_after_frame;eauto).
     assert(WR:Mem.valid_access mf Mfloat32 bn 0 Writable).
     { constructor;[|exists 0;lia].
       intros z B;eapply Mem.perm_implies;[eapply(loc_free _ _ _ _ LF QS._qnorm bn tfloat NLOOK);change(0<=z<4);cbn[size_chunk]in B;lia|constructor]. }
     destruct(Mem.valid_access_store mf Mfloat32 bn 0(Vsingle res)WR)as[ms ST].
     exists ms;split;[rewrite Ptrofs.unsigned_zero;exact ST|].
     apply Control.skip_sequence_total;eapply tail_total with(original:=original)(bp:=bp)(bn:=bn)(b:=b)(p:=p)(r:=res);[|exact BASE|exact END].
     assert(BN:b<>bn).
     { intro EQ;subst bn;exact(loc_fresh _ _ _ _ L b(q_valid _ _ _ QM) QS._qnorm tfloat NLOOK). }
     assert(BP:bp<>bn).
     { intro EQ;subst bn;pose proof(loc_sep _ _ _ _ L QS._q QS._qnorm bp qptr tfloat LOOK NLOOK);vm_compute in H;discriminate. }
     constructor;eauto using q_valid.
     * eapply locals_store;eauto.
     * constructor;[exact(q_bound _ _ _ QF)| |].
       -- intros;eapply Mem.store_valid_access_1;[exact ST|eapply q_write;eauto].
       -- intros i I;destruct(q_read _ _ _ QF i I)as[x LD];exists x.
          erewrite Mem.load_store_other;[exact LD|exact ST|left;congruence].
     * erewrite Mem.load_store_other;[|exact ST|left;congruence].
       rewrite(frame_load _ _ FR);[exact PTR|eapply Mem.load_valid_access;exact PTR].
     * erewrite Mem.load_store_same by exact ST;reflexivity.
     * apply except_of_frame;eapply frame_fresh_store.
       -- eapply frame_trans;[exact FRAME|exact FR].
       -- intro VB;exact(loc_fresh _ _ _ _ L bn VB QS._qnorm tfloat NLOOK).
       -- exact ST.
Qed.
Print Assumptions normalize_total.
