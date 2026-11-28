From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FivePIDSupport Require Import Contract Bits CallMemory Memory Locals Atomic Selectors.
From FiveLPSupport Require Import Contract.
From FivePIDFilteredSupport Require Import LPGeometry LPLocals LPFinite.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FiveCrazyfliePID.Execution.ge.
Local Arguments lc_p {original e m bp bx bd bo b p x} _.
Local Arguments lc_x {original e m bp bx bd bo b p x} _.
Local Arguments lc_d {original e m bp bx bd bo b p x} _.
Local Arguments lc_o {original e m bp bx bd bo b p x} _.
Local Arguments lc_load_p {original e m bp bx bd bo b p x} _.
Local Arguments lc_load_x {original e m bp bx bd bo b p x} _.
Local Arguments lc_separated {original e m bp bx bd bo b p x} _.
Local Arguments lc_free {original e m bp bx bd bo b p x} _.
Local Arguments lc_fresh {original e m bp bx bd bo b p x} _.
Local Arguments lc_write_d {original e m bp bx bd bo b p x} _.
Local Arguments lc_write_o {original e m bp bx bd bo b p x} _.
Local Arguments lc_bits {original e m bp bx bd bo b p x} _.
Definition field_read(j:nat):expr:=Evalof(lp_field j)tfloat.
Definition local_float(id:ident):expr:=Evalof(Evar id tfloat)tfloat.
Lemma float_deref_at:forall m b p v,Mem.load Mfloat32 m b(Ptrofs.unsigned p)=Some(Vsingle v)->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Cexec.do_deref_loc FiveCrazyfliePID.Execution.ge PureDenotation.quiet_world tfloat m b p Full=Some(PureDenotation.quiet_world,E0,Vsingle v).
Proof. intros;cbv[Cexec.do_deref_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite zle_true by exact H0;rewrite H;reflexivity. Qed.
Lemma lp_field_end:forall m b p s j,LPMemory m b p s->(j<7)%nat->Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))+4<=Ptrofs.modulus.
Proof. intros m b p s j MEM J;rewrite(lp_field_pointer _ _ _ _ j MEM J);destruct(lp_offset _ _ _ _ MEM)as[LO HI];unfold float_offset;change Ptrofs.modulus with 18446744073709551616;change Ptrofs.max_unsigned with 18446744073709551615 in HI;lia. Qed.
Lemma field_read_value:forall e m bp b p s j,e!FiveCrazyfliePID.Source._lpfData=Some(bp,lp_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->LPMemory m b p s->(j<7)%nat->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(field_read j)=Some(Vsingle(s j)).
Proof. intros e m bp b p s j LOOK LOAD MEM J;unfold field_read;eapply pure_read;[reflexivity|eapply lp_field_lvalue;eauto|apply float_deref_at;[rewrite(lp_field_pointer _ _ _ _ j MEM J);exact(lp_load _ _ _ _ MEM j J)|eapply lp_field_end;eauto]]. Qed.
Lemma local_float_value:forall e m id bb v,e!id=Some(bb,tfloat)->Mem.load Mfloat32 m bb 0=Some(Vsingle v)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float id)=Some(Vsingle v).
Proof. intros;unfold local_float;eapply pure_read;[reflexivity|eapply pure_var;exact H|apply float_deref_at;[rewrite Ptrofs.unsigned_zero;exact H0|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia]]. Qed.
Lemma pure_float_binop:forall e m op a c x y z,typeof a=tfloat->typeof c=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a=Some(Vsingle x)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m c=Some(Vsingle y)->
 sem_binary_operation FiveCrazyfliePID.Execution.ge op(Vsingle x)tfloat(Vsingle y)tfloat m=Some(Vsingle z)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(Ebinop op a c tfloat)=Some(Vsingle z).
Proof. intros;change(match PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m a,PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m c with Some v,Some w=>sem_binary_operation FiveCrazyfliePID.Execution.ge op v(typeof a)w(typeof c)m|_,_=>None end=Some(Vsingle z));rewrite H,H0,H1,H2;exact H3. Qed.
Lemma float_store_exec:forall m b p v mf,Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle v)=Some mf->Ptrofs.unsigned p+4<=Ptrofs.modulus->
 Cexec.do_assign_loc FiveCrazyfliePID.Execution.ge PureDenotation.quiet_world tfloat m b p Full(Vsingle v)=Some(PureDenotation.quiet_world,E0,mf,Vsingle v).
Proof. intros;cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite zle_true by exact H0;rewrite H;reflexivity. Qed.
Lemma assign_float_eval:forall e m lhs rhs b p v mf,typeof lhs=tfloat->typeof rhs=tfloat->PureDenotation.pure_lval FiveCrazyfliePID.Execution.ge e m lhs=Some(b,p,Full)->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p)(Vsingle v)=Some mf->Ptrofs.unsigned p+4<=Ptrofs.modulus->atomic_eval FiveCrazyfliePID.Execution.ge e m(Eassign lhs rhs tfloat)=Some(Vsingle v,mf).
Proof. intros e m lhs rhs b p v mf TL TR LV RV ST BOUND;unfold atomic_eval;rewrite TL,dec_eq_true,LV,RV;unfold commit;rewrite TR,same_float_cast,(float_store_exec _ _ _ _ _ ST BOUND);reflexivity. Qed.
Definition MaybeLoad(m:mem)(b:block)(v:option float32):Prop:=match v with None=>True|Some f=>Mem.load Mfloat32 m b 0=Some(Vsingle f)end.
Definition LPKeep(original current:mem)(b:block)(p:ptrofs):Prop:=
 forall ch bb z,Mem.valid_block original bb->(bb<>b\/z+size_chunk ch<=base p+20\/base p+28<=z)->
 Mem.load ch current bb z=Mem.load ch original bb z.
Definition KeepAccess(original current:mem):Prop:=forall ch bb z perm,Mem.valid_access original ch bb z perm->Mem.valid_access current ch bb z perm.
Set Implicit Arguments.
Record LPLive(original:mem)(e:env)(m:mem)(bp bx bd bo b:block)(p:ptrofs)(x:float32)(s:Snapshot)(d o:option float32):Prop:={
 lv_locals:LPLocals original e m bp bx bd bo b p x;
 lv_object:LPMemory m b p s;
 lv_frame:Frame original m b p lp_dirty;
 lv_valid:forall bb,Mem.valid_block original bb->Mem.valid_block m bb;
 lv_origin:Mem.valid_block original b;
 lv_d:MaybeLoad m bd d;lv_o:MaybeLoad m bo o;lv_access:KeepAccess original m;lv_keep:LPKeep original m b p
}.
Unset Implicit Arguments.
Lemma live_after_old:forall original e m mf bp bx bd bo b p x s d o,LPLive original e m bp bx bd bo b p x s d o->OldFrame m mf->LPLive original e mf bp bx bd bo b p x s d o.
Proof.
 intros original e m mf bp bx bd bo b p x s d o C F;destruct C as[LOC MEM FRAME VALID ORIGIN D O ACC KEEP];constructor.
 - eapply lp_locals_after_old;eauto.
 - eapply lp_after_old;eauto.
 - eapply frame_after_old;eauto.
 - intros bb VB;eapply old_valid;eauto.
 - exact ORIGIN.
 - destruct d;cbn[MaybeLoad]in *;auto;rewrite(old_load _ _ F Mfloat32 bd 0(from_load_valid _ _ _ _ _ D));exact D.
 - destruct o;cbn[MaybeLoad]in *;auto;rewrite(old_load _ _ F Mfloat32 bo 0(from_load_valid _ _ _ _ _ O));exact O. - intros ch bb z perm VA;eapply old_access;[exact F|apply ACC;exact VA].
 - intros ch bb z VB OUT;rewrite(old_load _ _ F ch bb z(VALID bb VB));apply KEEP;assumption.
Qed.
Theorem live_object_store:forall original e m bp bx bd bo b p x s d o j v,LPLive original e m bp bx bd bo b p x s d o->(j<7)%nat->In(float_offset j)lp_dirty->
 exists mf,Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf/\LPLive original e mf bp bx bd bo b p x(put s j v)d o.
Proof.
 intros original e m bp bx bd bo b p x s d o j v C J DIRTY;destruct C as[LOC MEM FRAME VALID ORIGIN D O ACC KEEP].
 destruct(lp_store _ _ _ _ j v J MEM)as[mf[ST NEW]];destruct(lp_fresh_distinct _ _ _ _ _ _ _ _ _ _ _ LOC ORIGIN)as[NP[NX[ND NO]]].
 exists mf;split;[exact ST|constructor].
 - eapply lp_locals_after_store;eauto.
 - exact NEW.
 - eapply frame_store;eauto.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply VALID;exact VB].
 - exact ORIGIN.
 - destruct d;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact D.
 - destruct o;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact O. - intros ch bb z perm VA;eapply Mem.store_valid_access_1;[exact ST|apply ACC;exact VA].
 - intros ch bb z VB OUT;erewrite Mem.load_store_other.
   + apply KEEP;assumption.
   + exact ST.
   + destruct OUT as[NE|[BEFORE|AFTER]];[left;exact NE|right;left|right;right];
     cbn[lp_dirty In]in DIRTY;unfold float_offset in *;cbn[size_chunk];intuition lia.
Qed.
Inductive LocalTarget:=RawTarget|OutputTarget.
Definition target_block(t:LocalTarget)(bd bo:block):block:=match t with RawTarget=>bd|OutputTarget=>bo end.
Definition target_id(t:LocalTarget):ident:=match t with RawTarget=>FiveCrazyfliePID.Source._delay_element_0|OutputTarget=>FiveCrazyfliePID.Source._output end.
Definition write_raw(t:LocalTarget)(v:float32)(d:option float32):option float32:=match t with RawTarget=>Some v|OutputTarget=>d end.
Definition write_out(t:LocalTarget)(v:float32)(o:option float32):option float32:=match t with RawTarget=>o|OutputTarget=>Some v end.
Lemma target_separated:forall original e m bp bx bd bo b p x t,LPLocals original e m bp bx bd bo b p x->target_block t bd bo<>bp/\target_block t bd bo<>bx/\bd<>bo.
Proof. intros original e m bp bx bd bo b p x t C;destruct C as[P X D O LP LX SEP FREE FRESH WD WO BITS];destruct t;cbn[target_block];repeat split;eapply env_blocks_distinct;eauto;vm_compute;discriminate. Qed.
Lemma target_lookup:forall original e m bp bx bd bo b p x t,LPLocals original e m bp bx bd bo b p x->e!(target_id t)=Some(target_block t bd bo,tfloat).
Proof. intros;destruct t;[exact(lc_d H)|exact(lc_o H)]. Qed.
Theorem live_local_store:forall original e m bp bx bd bo b p x s d o t v,LPLive original e m bp bx bd bo b p x s d o->exists mf,
 Mem.store Mfloat32 m(target_block t bd bo)0(Vsingle v)=Some mf/\LPLive original e mf bp bx bd bo b p x s(write_raw t v d)(write_out t v o).
Proof.
 intros original e m bp bx bd bo b p x s d o t v C;destruct C as[LOC MEM FRAME VALID ORIGIN D O ACC KEEP].
 assert(ACCESS:Mem.valid_access m Mfloat32(target_block t bd bo)0 Writable)by(destruct t;cbn[target_block];[exact(lc_write_d LOC)|exact(lc_write_o LOC)]).
 destruct(Mem.valid_access_store _ _ _ _ (Vsingle v) ACCESS)as[mf ST];destruct(target_separated _ _ _ _ _ _ _ _ _ _ t LOC)as[NP[NX DO]].
 assert(FRESH:~Mem.valid_block original(target_block t bd bo)).
 { intro VB;destruct t;cbn[target_block]in VB;eapply(lc_fresh LOC);[exact VB| |exact VB|];[exact(lc_d LOC)|exact(lc_o LOC)]. }
 exists mf;split;[exact ST|constructor].
 - eapply lp_locals_after_store;eauto.
 - eapply lp_after_other_store with(q:=target_block t bd bo);[exact MEM|intro EQ;apply FRESH;rewrite EQ;exact ORIGIN|exact ST].
 - eapply frame_fresh_store;eauto.
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply VALID;exact VB].
 - exact ORIGIN.
 - destruct t;cbn[write_raw target_block MaybeLoad]in *.
   + erewrite Mem.load_store_same by exact ST;reflexivity.
   + destruct d;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;exact DO));exact D.
 - destruct t;cbn[write_out target_block MaybeLoad]in *.
   + destruct o;cbn[MaybeLoad]in *;auto;erewrite Mem.load_store_other by(exact ST||(left;congruence));exact O.
   + erewrite Mem.load_store_same by exact ST;reflexivity.
 - intros ch bb z perm VA;eapply Mem.store_valid_access_1;[exact ST|apply ACC;exact VA].
 - intros ch bb z VB OUT;erewrite Mem.load_store_other by(exact ST||(left;intro EQ;subst bb;apply FRESH;exact VB));apply KEEP;assumption.
Qed.
Theorem object_assignment_total:forall original e m bp bx bd bo b p x s d o j v rhs Q k,
 LPLive original e m bp bx bd bo b p x s d o->(j<7)%nat->In(float_offset j)lp_dirty->simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 (forall mf,LPLive original e mf bp bx bd bo b p x(put s j v)d o->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sdo(Eassign(lp_field j)rhs tfloat))k e m).
Proof.
 intros original e m bp bx bd bo b p x s d o j v rhs Q k C J DIRTY SIMPLE TYPE VALUE END.
 destruct(live_object_store _ _ _ _ _ _ _ _ _ _ _ _ _ j v C J DIRTY)as[mf[STORE NEW]].
 pose proof(lv_locals C)as LOC;pose proof(lv_object C)as MEM.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply lp_field_lvalue;eauto using lc_p,lc_load_p|exact VALUE| |eapply lp_field_end;eauto].
   rewrite(lp_field_pointer _ _ _ _ j MEM J);exact STORE.
 - apply END;exact NEW.
Qed.
Theorem local_assignment_total:forall original e m bp bx bd bo b p x s d o target v rhs Q k,
 LPLive original e m bp bx bd bo b p x s d o->simple rhs=true->typeof rhs=tfloat->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m rhs=Some(Vsingle v)->
 (forall mf,LPLive original e mf bp bx bd bo b p x s(write_raw target v d)(write_out target v o)->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply Sskip k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sdo(Eassign(Evar(target_id target)tfloat)rhs tfloat))k e m).
Proof.
 intros original e m bp bx bd bo b p x s d o target v rhs Q k C SIMPLE TYPE VALUE END.
 destruct(live_local_store _ _ _ _ _ _ _ _ _ _ _ _ _ target v C)as[mf[STORE NEW]].
 pose proof(lv_locals C)as LOC.
 apply Control.do_total;eapply atomic_do_prefix_total with(v:=Vsingle v)(mf:=mf).
 - cbn[atomic_expr];rewrite SIMPLE;reflexivity.
 - eapply assign_float_eval;[reflexivity|exact TYPE|eapply pure_var;eapply target_lookup;exact LOC|exact VALUE|rewrite Ptrofs.unsigned_zero;exact STORE|rewrite Ptrofs.unsigned_zero;change(4<=18446744073709551616);lia].
 - apply END;exact NEW.
Qed.
Theorem finite_guard_total:forall original e m bp bx bd bo b p x s v o yes no k Q,
 LPLive original e m bp bx bd bo b p x s(Some v)o->finite32 v->
 (forall mf,LPLive original e mf bp bx bd bo b p x s(Some v)o->Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply no k e mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sifthenelse(finite_test FiveCrazyfliePID.Source._delay_element_0)yes no)k e m).
Proof.
 intros original e m bp bx bd bo b p x s v o yes no k Q C F END;pose proof(lv_locals C)as LOC.
 apply Control.if_start_total;eapply finite_test_total;[exact F|exact(lc_d LOC)|exact(lc_bits LOC)|exact(lv_d C)|].
 intros mf FRAME;eapply Control.if_value_total with(choice:=false);[reflexivity|apply END;eapply live_after_old;eauto].
Qed.
Theorem live_finish:forall original e m bp bx bd bo b p x s d o,LPLive original e m bp bx bd bo b p x s d o->exists mf,
 Mem.free_list m(blocks_of_env FiveCrazyfliePID.Execution.ge e)=Some mf/\LPMemory mf b p s/\Frame original mf b p lp_dirty/\(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)/\KeepAccess original mf/\LPKeep original mf b p.
Proof.
 intros original e m bp bx bd bo b p x s d o C;destruct C as[LOC MEM FRAME VALID ORIGIN D O ACC KEEP].
 pose proof(lc_fresh LOC)as FRESH;destruct(free_environment FiveCrazyfliePID.Execution.ge e m(lc_separated LOC)(lc_free LOC))as[mf[FM[LOAD ACCESS]]].
 exists mf;split;[exact FM|split;[constructor|split]].
 - exact(lp_offset _ _ _ _ MEM).
 - intros j J;rewrite(LOAD Mfloat32 b(base p+float_offset j)(FRESH b ORIGIN));exact(lp_load _ _ _ _ MEM j J).
 - intros j J;apply ACCESS;[exact(FRESH b ORIGIN)|exact(lp_write _ _ _ _ MEM j J)].
 - intros bb z VB OUT;erewrite free_environment_bytes_frame by(exact FM||exact(FRESH bb VB));apply FRAME;assumption.
 - split.
   + intros bb VB;eapply free_list_valid;[exact FM|apply VALID;exact VB].
   + split.
     * intros ch bb z perm VA;apply ACCESS;[apply FRESH;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor]|apply ACC;exact VA].
     * intros ch bb z VB OUT;rewrite(LOAD ch bb z(FRESH bb VB));apply KEEP;assumption.
Qed.
Theorem live_return_total:forall original e m bp bx bd bo b p x s d v Q,
 LPLive original e m bp bx bd bo b p x s d(Some v)->
 (forall mf,LPMemory mf b p s->Frame original mf b p lp_dirty->(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)->KeepAccess original mf->LPKeep original mf b p->Total.total FiveCrazyfliePID.Execution.ge Q(Returnstate(Vsingle v)Kstop mf))->
 Total.total FiveCrazyfliePID.Execution.ge Q(State FiveCrazyfliePID.Source.f_lpf2pApply(Sreturn(Some(local_float FiveCrazyfliePID.Source._output)))Kstop e m).
Proof.
 intros original e m bp bx bd bo b p x s d v Q C END;destruct(live_finish _ _ _ _ _ _ _ _ _ _ _ _ _ C)as[mf[FREE[MEM[FRAME[VALID[ACCESS KEEP]]]]]].
 eapply Control.return_pure_total with(v:=Vsingle v)(res:=Vsingle v)(mf:=mf).
 - reflexivity.
 - change(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(local_float FiveCrazyfliePID.Source._output)=Some(Vsingle v));eapply local_float_value;[exact(lc_o(lv_locals C))|exact(lv_o C)].
 - reflexivity.
 - exact FREE.
 - apply END;assumption.
Qed.
