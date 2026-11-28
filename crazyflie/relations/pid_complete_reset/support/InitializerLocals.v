From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePIDSupport Require Import Contract Bits Memory CallMemory.
From FiveLPSupport Require Import Contract Memory.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Initializer InitializerMath.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition float_ids:list ident:=[FS._sample_freq;FS._cutoff_freq;FS._fr;FS._ohm;FS._c].
Definition vars:=fn_params FS.f_lpf2pSetCutoffFreq++fn_vars FS.f_lpf2pSetCutoffFreq.
Definition Known:=ident->option float32.
Definition put_known(v:Known)(id:ident)(x:float32):Known:=fun k=>if peq k id then Some x else v k.
Record InitContext(original:mem)(e:env)(m:mem)(loc:ident->block)(b:block)(p:ptrofs)(s:Snapshot)(known:Known):Prop:={
 ctx_pointer:e!FS._lpfData=Some(loc FS._lpfData,Initializer.lp_pointer_type);
 ctx_floats:forall id,In id float_ids->e!id=Some(loc id,tfloat);
 ctx_pointer_load:Mem.load Mptr m(loc FS._lpfData)0=Some(Vptr b p);
 ctx_float_load:forall id x,In id float_ids->known id=Some x->Mem.load Mfloat32 m(loc id)0=Some(Vsingle x);
 ctx_sep:env_separated e;
 ctx_free:LocalFreeable FE.ge e m;
 ctx_fresh:FreshFrom e original;
 ctx_object:LPMemory m b p s;
 ctx_origin:Mem.valid_block original b;
 ctx_other:forall ch bb z,Mem.valid_block original bb->(bb<>b\/z+size_chunk ch<=base p\/base p+28<=z)->Mem.load ch m bb z=Mem.load ch original bb z;
 ctx_access:forall ch bb z perm,Mem.valid_access original ch bb z perm->Mem.valid_access m ch bb z perm;
 ctx_valid:forall bb,Mem.valid_block original bb->Mem.valid_block m bb;
 ctx_tan:e!FS._tanf=None;
 ctx_cos:e!FS._cosf=None
}.
Lemma float_access:forall e m id bb,e!id=Some(bb,tfloat)->LocalFreeable FE.ge e m->Mem.valid_access m Mfloat32 bb 0 Writable.
Proof.
 intros e m id bb LOOK FREE;split.
 - intros z R;eapply Mem.perm_implies;[apply(FREE id bb tfloat LOOK);change(0<=z<4);cbn[size_chunk]in R;lia|constructor].
 - change(4|0);exists 0;lia.
Qed.
Lemma float_not_pointer:forall id,In id float_ids->id<>FS._lpfData.
Proof. intros id IN;cbv[float_ids]in IN;destruct IN as[<-|[<-|[<-|[<-|[<-|[]]]]]];vm_compute;discriminate. Qed.
Lemma local_distinct:forall original e m loc b p s known id k,
 InitContext original e m loc b p s known->In id float_ids->In k float_ids->id<>k->loc id<>loc k.
Proof. intros original e m loc b p s known id k C ID K NE EQ;apply NE;eapply(ctx_sep _ _ _ _ _ _ _ _ C);[apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID|rewrite EQ;apply(ctx_floats _ _ _ _ _ _ _ _ C);exact K]. Qed.
Lemma local_pointer_distinct:forall original e m loc b p s known id,
 InitContext original e m loc b p s known->In id float_ids->loc id<>loc FS._lpfData.
Proof. intros original e m loc b p s known id C ID EQ;apply(float_not_pointer id ID);eapply(ctx_sep _ _ _ _ _ _ _ _ C);[apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID|rewrite EQ;exact(ctx_pointer _ _ _ _ _ _ _ _ C)]. Qed.
Lemma local_object_distinct:forall original e m loc b p s known id,
 InitContext original e m loc b p s known->In id float_ids->loc id<>b.
Proof. intros original e m loc b p s known id C ID EQ;apply(ctx_fresh _ _ _ _ _ _ _ _ C b(ctx_origin _ _ _ _ _ _ _ _ C)id tfloat);rewrite<-EQ;apply(ctx_floats _ _ _ _ _ _ _ _ C);exact ID. Qed.
Theorem local_store:forall original e m loc b p s known id x,
 InitContext original e m loc b p s known->In id float_ids->exists mf,
 Mem.store Mfloat32 m(loc id)0(Vsingle x)=Some mf/\InitContext original e mf loc b p s(put_known known id x).
Proof.
 intros original e m loc b p s known id x C ID.
 pose proof(ctx_floats _ _ _ _ _ _ _ _ C id ID)as LOOK.
 destruct(Mem.valid_access_store m Mfloat32(loc id)0(Vsingle x)(float_access e m id(loc id)LOOK(ctx_free _ _ _ _ _ _ _ _ C)))as[mf ST].
 exists mf;split;[exact ST|];constructor.
 - exact(ctx_pointer _ _ _ _ _ _ _ _ C).
 - exact(ctx_floats _ _ _ _ _ _ _ _ C).
 - erewrite Mem.load_store_other by(exact ST||(left;intro EQ;apply(local_pointer_distinct _ _ _ _ _ _ _ _ id C ID);congruence));exact(ctx_pointer_load _ _ _ _ _ _ _ _ C).
 - intros k v K VALUE;unfold put_known in VALUE;destruct(peq k id)as[EQ|NE].
   + subst k;inversion VALUE;subst v;erewrite Mem.load_store_same by exact ST;reflexivity.
   + erewrite Mem.load_store_other by(exact ST||(left;apply(local_distinct _ _ _ _ _ _ _ _ k id C K ID NE)));eapply ctx_float_load;[exact C|exact K|exact VALUE].
 - exact(ctx_sep _ _ _ _ _ _ _ _ C).
 - intros k bb ty LOOK' z R;eapply Mem.perm_store_1;[exact ST|apply(ctx_free _ _ _ _ _ _ _ _ C k bb ty LOOK');exact R].
 - exact(ctx_fresh _ _ _ _ _ _ _ _ C).
 - eapply lp_after_other_store;[exact(ctx_object _ _ _ _ _ _ _ _ C)|apply(local_object_distinct _ _ _ _ _ _ _ _ id C ID)|exact ST].
 - exact(ctx_origin _ _ _ _ _ _ _ _ C).
 - intros ch bb z VB NE;erewrite Mem.load_store_other by(exact ST||(left;intro EQ;apply(ctx_fresh _ _ _ _ _ _ _ _ C bb VB id tfloat);rewrite EQ;exact LOOK));apply(ctx_other _ _ _ _ _ _ _ _ C);assumption.
 - intros ch bb z perm VA;eapply Mem.store_valid_access_1;[exact ST|apply(ctx_access _ _ _ _ _ _ _ _ C);exact VA].
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply(ctx_valid _ _ _ _ _ _ _ _ C);exact VB].
 - exact(ctx_tan _ _ _ _ _ _ _ _ C).
 - exact(ctx_cos _ _ _ _ _ _ _ _ C).
Qed.
Theorem object_store_context:forall original e m mf loc b p s sn known ch z v,
 InitContext original e m loc b p s known->Mem.store ch m b z v=Some mf->LPMemory mf b p sn->base p<=z/\z+size_chunk ch<=base p+28->InitContext original e mf loc b p sn known.
Proof.
 intros original e m mf loc b p s sn known ch z v C ST OBJECT BOUNDS;constructor.
 - exact(ctx_pointer _ _ _ _ _ _ _ _ C).
 - exact(ctx_floats _ _ _ _ _ _ _ _ C).
 - erewrite Mem.load_store_other by(exact ST||(left;intro EQ;apply(ctx_fresh _ _ _ _ _ _ _ _ C b(ctx_origin _ _ _ _ _ _ _ _ C)FS._lpfData Initializer.lp_pointer_type);rewrite<-EQ;exact(ctx_pointer _ _ _ _ _ _ _ _ C)));exact(ctx_pointer_load _ _ _ _ _ _ _ _ C).
 - intros id x ID VALUE;erewrite Mem.load_store_other by(exact ST||(left;apply(local_object_distinct _ _ _ _ _ _ _ _ id C ID)));apply(ctx_float_load _ _ _ _ _ _ _ _ C id x ID VALUE).
 - exact(ctx_sep _ _ _ _ _ _ _ _ C).
 - intros id bb ty LOOK q R;eapply Mem.perm_store_1;[exact ST|apply(ctx_free _ _ _ _ _ _ _ _ C id bb ty LOOK);exact R].
 - exact(ctx_fresh _ _ _ _ _ _ _ _ C).
 - exact OBJECT.
 - exact(ctx_origin _ _ _ _ _ _ _ _ C).
 - intros chunk bb ofs VB OUT;erewrite Mem.load_store_other by(exact ST||(destruct OUT as[NE|[LO|HI]];[left;exact NE|right;lia|right;lia]));apply(ctx_other _ _ _ _ _ _ _ _ C);assumption.
 - intros chunk bb ofs perm VA;eapply Mem.store_valid_access_1;[exact ST|apply(ctx_access _ _ _ _ _ _ _ _ C);exact VA].
 - intros bb VB;eapply Mem.store_valid_block_1;[exact ST|apply(ctx_valid _ _ _ _ _ _ _ _ C);exact VB].
 - exact(ctx_tan _ _ _ _ _ _ _ _ C).
 - exact(ctx_cos _ _ _ _ _ _ _ _ C).
Qed.
Print Assumptions local_store.
Print Assumptions object_store_context.

Lemma vars_nodup:NoDup(map fst vars).
Proof. unfold vars;cbn[FS.f_lpf2pSetCutoffFreq fn_params fn_vars];repeat constructor;simpl;intuition discriminate. Qed.
Lemma fresh_store_frame:forall original m mf ch bb z v,OldFrame original m->~Mem.valid_block original bb->Mem.store ch m bb z v=Some mf->OldFrame original mf.
Proof.
 intros original m mf ch bb z v F NEW ST;constructor.
 - intros chunk q ofs VB;erewrite Mem.load_store_other by(exact ST||(left;intro EQ;subst q;apply NEW;exact VB));apply(old_load _ _ F);exact VB.
 - intros q ofs n VB;erewrite Mem.loadbytes_store_other by(exact ST||(left;intro EQ;subst q;apply NEW;exact VB));apply(old_bytes _ _ F);exact VB.
 - intros chunk q ofs perm VA;eapply Mem.store_valid_access_1;[exact ST|apply(old_access _ _ F);exact VA].
 - intros q VB;eapply Mem.store_valid_block_1;[exact ST|apply(old_valid _ _ F);exact VB].
Qed.
Lemma free_after_store:forall e m mf ch bb z v,LocalFreeable FE.ge e m->Mem.store ch m bb z v=Some mf->LocalFreeable FE.ge e mf.
Proof. intros e m mf ch bb z v F ST id q ty LOOK ofs R;eapply Mem.perm_store_1;[exact ST|apply(F id q ty LOOK);exact R]. Qed.
Definition initial_known(sample cutoff:float32):Known:=fun id=>if peq id FS._sample_freq then Some sample else if peq id FS._cutoff_freq then Some cutoff else None.
Theorem allocate:forall original b p s sample cutoff,LPMemory original b p s->exists e ma m loc,
 Cexec.do_alloc_variables FE.ge empty_env original vars=(e,ma)/\
 Cexec.sem_bind_parameters FE.ge PureDenotation.quiet_world e ma(fn_params FS.f_lpf2pSetCutoffFreq)[Vptr b p;Vsingle sample;Vsingle cutoff]=Some m/\
 InitContext original e m loc b p s(initial_known sample cutoff).
Proof.
 intros original b p s sample cutoff OBJECT;destruct(Cexec.do_alloc_variables FE.ge empty_env original vars)as[e ma]eqn:AL.
 set(loc:=fun id=>match e!id with Some(bb,_)=>bb|None=>1%positive end).
 assert(ALL:forall id ty,In(id,ty)vars->e!id=Some(loc id,ty)/\~Mem.valid_block original(loc id)/\Mem.range_perm ma(loc id)0(sizeof FE.ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable FE.ge vars empty_env original id ty vars_nodup IN)as[bb[LOOK[FRESH[VB PERM]]]].
   rewrite AL in LOOK,PERM;cbn[fst snd]in LOOK,PERM;assert(LOC:loc id=bb)by(unfold loc;rewrite LOOK;reflexivity);rewrite LOC;auto. }
 assert(PLOOK:e!FS._lpfData=Some(loc FS._lpfData,Initializer.lp_pointer_type))by(apply(proj1(ALL FS._lpfData Initializer.lp_pointer_type ltac:(unfold vars;cbn;auto)))).
 assert(FLOOK:forall id,In id float_ids->e!id=Some(loc id,tfloat)).
 { intros id IN;apply(proj1(ALL id tfloat ltac:(unfold vars;cbn;unfold float_ids in IN;cbn in IN;intuition subst;auto))). }
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated FE.ge vars empty_env original ltac:(intros id q ty E;rewrite PTree.gempty in E;discriminate)ltac:(intros id1 id2 q ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as SP;rewrite AL in SP;exact SP. }
 assert(FREE:LocalFreeable FE.ge e ma).
 { intros id bb ty LOOK;pose proof(Cexec.do_alloc_variables_sound FE.ge vars empty_env original)as SOUND;rewrite AL in SOUND;cbn[fst snd]in SOUND.
   pose proof(allocated_environment_origin FE.ge vars original e ma SOUND id bb ty LOOK)as IN.
   destruct(ALL id ty IN)as[SAME[FRESH PERM]];rewrite LOOK in SAME;injection SAME as EQ;subst bb;exact PERM. }
 assert(FRESH:FreshFrom e original).
 { intros bb VB id ty LOOK;pose proof(Cexec.do_alloc_variables_sound FE.ge vars empty_env original)as SOUND;rewrite AL in SOUND;cbn[fst snd]in SOUND.
   pose proof(allocated_environment_origin FE.ge vars original e ma SOUND id bb ty LOOK)as IN.
   destruct(ALL id ty IN)as[SAME[NEW PERM]];rewrite LOOK in SAME;injection SAME as EQ;subst bb;apply NEW;exact VB. }
 assert(OLD:OldFrame original ma).
 { constructor.
 - intros ch bb z VB;pose proof(allocation_load_frame FE.ge vars empty_env original ch bb z VB)as K;rewrite AL in K;exact K.
 - intros bb z n VB;pose proof(allocation_bytes_frame FE.ge vars empty_env original bb z n VB)as K;rewrite AL in K;exact K.
 - intros ch bb z perm VA;pose proof(allocation_access FE.ge vars empty_env original ch bb z perm VA)as K;rewrite AL in K;exact K.
 - intros bb VB;pose proof(allocation_valid_block FE.ge vars empty_env original bb VB)as K;rewrite AL in K;exact K. }
 assert(PPERM:Mem.valid_access ma Mptr(loc FS._lpfData)0 Writable).
 { split.
 - intros z Z;eapply Mem.perm_implies;[apply(FREE FS._lpfData _ Initializer.lp_pointer_type PLOOK);change(0<=z<8);change(0<=z<8)in Z;exact Z|constructor].
 - change(8|0);exists 0;lia. }
 destruct(Mem.valid_access_store ma Mptr(loc FS._lpfData)0(Vptr b p)PPERM)as[mp SP].
 assert(FP:LocalFreeable FE.ge e mp)by(eapply free_after_store;eauto).
 destruct(Mem.valid_access_store mp Mfloat32(loc FS._sample_freq)0(Vsingle sample)(float_access e mp FS._sample_freq _ (FLOOK FS._sample_freq (or_introl eq_refl))FP))as[ms SS].
 assert(FS':LocalFreeable FE.ge e ms)by(eapply free_after_store;eauto).
 destruct(Mem.valid_access_store ms Mfloat32(loc FS._cutoff_freq)0(Vsingle cutoff)(float_access e ms FS._cutoff_freq _ (FLOOK FS._cutoff_freq (or_intror(or_introl eq_refl)))FS'))as[m SC].
 assert(FINALFREE:LocalFreeable FE.ge e m)by(eapply free_after_store;eauto).
 pose proof(FLOOK FS._sample_freq(or_introl eq_refl))as SLOOK.
 pose proof(FLOOK FS._cutoff_freq(or_intror(or_introl eq_refl)))as CLOOK.
 assert(DPS:loc FS._lpfData<>loc FS._sample_freq).
 { intro EQ;assert(ID:FS._lpfData=FS._sample_freq)by(eapply SEP;[exact PLOOK|rewrite EQ;exact SLOOK]);vm_compute in ID;discriminate. }
 assert(DPC:loc FS._lpfData<>loc FS._cutoff_freq).
 { intro EQ;assert(ID:FS._lpfData=FS._cutoff_freq)by(eapply SEP;[exact PLOOK|rewrite EQ;exact CLOOK]);vm_compute in ID;discriminate. }
 assert(DSC:loc FS._sample_freq<>loc FS._cutoff_freq).
 { intro EQ;assert(ID:FS._sample_freq=FS._cutoff_freq)by(eapply SEP;[exact SLOOK|rewrite EQ;exact CLOOK]);vm_compute in ID;discriminate. }
 assert(FRAME:OldFrame original m).
 { eapply fresh_store_frame;[| |exact SC].
 - eapply fresh_store_frame;[| |exact SS].
   + eapply fresh_store_frame;[exact OLD| |exact SP];intro VB;eapply FRESH;[exact VB|exact PLOOK].
   + intro VB;eapply FRESH;[exact VB|exact SLOOK].
 - intro VB;eapply FRESH;[exact VB|exact CLOOK]. }
 assert(BIND:Cexec.sem_bind_parameters FE.ge PureDenotation.quiet_world e ma(fn_params FS.f_lpf2pSetCutoffFreq)[Vptr b p;Vsingle sample;Vsingle cutoff]=Some m).
 { cbn[FS.f_lpf2pSetCutoffFreq fn_params Cexec.sem_bind_parameters];rewrite PLOOK,dec_eq_true.
   cbv[Cexec.do_assign_loc Initializer.lp_pointer_type Initializer.lp_type tptr tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite ?Ptrofs.unsigned_zero,?zle_true by(change(8<=18446744073709551616);lia);rewrite SP.
   rewrite(FLOOK FS._sample_freq (or_introl eq_refl)),dec_eq_true.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite ?Ptrofs.unsigned_zero,?zle_true by(change(4<=18446744073709551616);lia);rewrite SS.
   rewrite(FLOOK FS._cutoff_freq (or_intror(or_introl eq_refl))),dec_eq_true.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite ?Ptrofs.unsigned_zero,?zle_true by(change(4<=18446744073709551616);lia);rewrite SC;reflexivity. }
 exists e,ma,m,loc;split;[reflexivity|];split;[exact BIND|];constructor.
 - exact PLOOK.
 - exact FLOOK.
 - erewrite Mem.load_store_other by(exact SC||(left;exact DPC));erewrite Mem.load_store_other by(exact SS||(left;exact DPS));erewrite Mem.load_store_same by exact SP;reflexivity.
 - intros id x IN K;unfold initial_known in K;destruct(peq id FS._sample_freq)as[EQ|NE].
   + subst id;inversion K;subst x;erewrite Mem.load_store_other by(exact SC||(left;exact DSC));erewrite Mem.load_store_same by exact SS;reflexivity.
   + destruct(peq id FS._cutoff_freq)as[EQ|N];[subst id;inversion K;subst x;erewrite Mem.load_store_same by exact SC;reflexivity|discriminate].
 - exact SEP.
 - exact FINALFREE.
 - exact FRESH.
 - apply lp_after_old with(m:=original);[exact OBJECT|exact FRAME].
 - apply lp_valid with(p:=p)(s:=s);exact OBJECT.
 - intros ch bb z VB NE;exact(old_load _ _ FRAME ch bb z VB).
 - exact(old_access _ _ FRAME).
 - exact(old_valid _ _ FRAME).
 - pose proof(allocation_keeps_binding FE.ge vars empty_env original FS._tanf ltac:(unfold vars;vm_compute;intuition discriminate))as K;rewrite AL in K;cbn[fst]in K;rewrite PTree.gempty in K;exact K.
 - pose proof(allocation_keeps_binding FE.ge vars empty_env original FS._cosf ltac:(unfold vars;vm_compute;intuition discriminate))as K;rewrite AL in K;cbn[fst]in K;rewrite PTree.gempty in K;exact K.
Qed.
Print Assumptions allocate.
