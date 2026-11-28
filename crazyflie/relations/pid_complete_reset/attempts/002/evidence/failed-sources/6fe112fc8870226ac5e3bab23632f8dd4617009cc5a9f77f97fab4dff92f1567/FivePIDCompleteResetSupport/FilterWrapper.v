From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePIDSupport Require Import Contract Bits Memory Atomic CallMemory.
From FiveLPSupport Require Import Contract Memory.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Initializer InitializerMath InitializerLocals InitializerExecution WrapperStack InitWrapper.
Require FivePIDResetSupport.Memory.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition pid_type:=Tstruct FS.__95 noattr.
Definition pid_ptr:=tptr pid_type.
Definition pid_pointer:=Evalof(Evar FS._pid pid_ptr)pid_ptr.
Definition pid_object:=Evalof(Ederef pid_pointer pid_type)pid_type.
Definition enable_field:=Efield pid_object FS._enableDFilter tbool.
Definition enabled_param:=Evalof(Evar FS._enableDFilter tbool)tbool.
Definition filter_position(p:ptrofs):ptrofs:=Ptrofs.add p(Ptrofs.repr 64).
Definition filter_address:=Eaddrof(Efield pid_object FS._dFilter Initializer.lp_type)Initializer.lp_pointer_type.
Lemma object_position:forall m b p off,RC.ResetMemory m b p->0<=off<=92->Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr off))=Contract.base p+off.
Proof.
 intros m b p off MEM RANGE;destruct(RC.reset_offset _ _ _ MEM)as[LO HI];rewrite Ptrofs.add_unsigned.
 rewrite(Ptrofs.unsigned_repr off ltac:(change(0<=off<=18446744073709551615);lia));apply Ptrofs.unsigned_repr;unfold Contract.base in *;lia.
Qed.
Lemma pid_pointer_value:forall e m bp b p,e!FS._pid=Some(bp,pid_ptr)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval FE.ge e m pid_pointer=Some(Vptr b p).
Proof. intros e m bp b p LOOK LOAD;unfold pid_pointer;eapply pure_read;[reflexivity|eapply pure_var;exact LOOK|].
 cbv[Cexec.do_deref_loc pid_ptr tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);rewrite LOAD;reflexivity. Qed.
Lemma pid_object_value:forall e m bp b p,e!FS._pid=Some(bp,pid_ptr)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval FE.ge e m pid_object=Some(Vptr b p).
Proof. intros;unfold pid_object;eapply pure_read;[reflexivity| |reflexivity];apply pure_deref;eapply pid_pointer_value;eauto. Qed.
Lemma pid_geometry:exists co,(genv_cenv FE.ge)!FS.__95=Some co/\field_offset FE.ge FS._enableDFilter(co_members co)=OK(92,Full)/\field_offset FE.ge FS._dFilter(co_members co)=OK(64,Full).
Proof. eexists;repeat split;vm_compute;reflexivity. Qed.
Lemma enable_lvalue:forall e m bp b p,e!FS._pid=Some(bp,pid_ptr)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_lval FE.ge e m enable_field=Some(b,Ptrofs.add p(Ptrofs.repr 92),Full).
Proof. intros;destruct pid_geometry as[co[CO[FLAG FILTER]]];unfold enable_field;eapply pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|exact FLAG]. Qed.
Lemma address_value:forall e m bp b p,e!FS._pid=Some(bp,pid_ptr)->Mem.load Mptr m bp 0=Some(Vptr b p)->
 PureDenotation.pure_rval FE.ge e m filter_address=Some(Vptr b(filter_position p)).
Proof.
 intros;destruct pid_geometry as[co[CO[FLAG FILTER]]].
 assert(L:PureDenotation.pure_lval FE.ge e m(Efield pid_object FS._dFilter Initializer.lp_type)=Some(b,filter_position p,Full))by(eapply pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|exact FILTER]).
 unfold filter_address;change(match PureDenotation.pure_lval FE.ge e m(Efield pid_object FS._dFilter Initializer.lp_type)with Some(b,p,Full)=>Some(Vptr b p)|_=>None end=Some(Vptr b(filter_position p)));rewrite L;reflexivity.
Qed.
Lemma object_after_old:forall m mf b p s,Object m b p s->OldFrame m mf->Object mf b p s.
Proof. intros m mf b p s O F;constructor.
 - eapply FivePIDResetSupport.Memory.reset_after_old;[exact(object_memory _ _ _ _ O)|exact F].
 - intros j J;rewrite(old_load _ _ F Mfloat32 b(Contract.base p+float_offset j)(FivePIDResetSupport.Memory.reset_valid _ _ _ (object_memory _ _ _ _ O)));exact(object_fields _ _ _ _ O j J).
Qed.
Lemma object_after_flag:forall m mf b p s,Object m b p s->Mem.store Mbool m b(Contract.base p+92)(Vint Int.one)=Some mf->Object mf b p s.
Proof. intros m mf b p s O STORE;constructor.
 - eapply FivePIDResetSupport.Memory.reset_after_store;[exact(object_memory _ _ _ _ O)|exact STORE].
 - intros j J;erewrite Mem.load_store_other by(exact STORE||(right;unfold float_offset;cbn[size_chunk];lia));exact(object_fields _ _ _ _ O j J).
Qed.
Lemma flag_access:forall m b p s,Object m b p s->Mem.valid_access m Mbool b(Contract.base p+92)Writable.
Proof. intros m b p s O;split.
 - intros z Z;apply(RC.reset_range _ _ _ (object_memory _ _ _ _ O));cbn[size_chunk]in Z;lia.
 - change(1|Contract.base p+92);apply Z.divide_1_l.
Qed.
Lemma flagged_memory:forall m mf b p s,Object m b p s->Mem.store Mbool m b(Contract.base p+92)(Vint Int.one)=Some mf->FC.PidMemory mf b p s.
Proof. intros m mf b p s O STORE;pose proof(object_after_flag _ _ _ _ _ O STORE)as NEW;constructor.
 - exact(RC.reset_offset _ _ _ (object_memory _ _ _ _ NEW)).
 - exact(object_fields _ _ _ _ NEW).
 - intros j J;exact(FivePIDResetSupport.Memory.reset_access _ _ _ j(object_memory _ _ _ _ NEW)J).
 - erewrite Mem.load_store_same by exact STORE;reflexivity.
 - eapply Mem.store_valid_access_1;[exact STORE|apply flag_access with(s:=s);exact O].
Qed.
Lemma filter_memory:forall m b p s,Object m b p s->LPMemory m b(filter_position p)(fun j=>s(16+j)%nat).
Proof.
 intros m b p s O;pose proof(object_position m b p 64(object_memory _ _ _ _ O)ltac:(lia))as POS;change(Contract.base(filter_position p)=Contract.base p+64)in POS;constructor.
 - rewrite POS;destruct(RC.reset_offset _ _ _ (object_memory _ _ _ _ O));lia.
 - intros j J;rewrite POS;replace(Contract.base p+64+float_offset j)with(Contract.base p+float_offset(16+j)%nat)by(unfold float_offset;rewrite Nat2Z.inj_add;change(Z.of_nat 16%nat)with 16;ring);exact(object_fields _ _ _ _ O(16+j)%nat ltac:(lia)).
 - intros j J;rewrite POS;replace(Contract.base p+64+float_offset j)with(Contract.base p+float_offset(16+j)%nat)by(unfold float_offset;rewrite Nat2Z.inj_add;change(Z.of_nat 16%nat)with 16;ring);exact(FivePIDResetSupport.Memory.reset_access _ _ _(16+j)%nat(object_memory _ _ _ _ O)ltac:(lia)).
Qed.
Definition filter_vars:=fn_params FS.f_filterReset.
Lemma filter_vars_nodup:NoDup(map fst filter_vars).
Proof. unfold filter_vars;cbn[FS.f_filterReset fn_params];repeat constructor;simpl;intuition discriminate. Qed.
Record Context(original:mem)(e:env)(m:mem)(loc:ident->block)(b:block)(p:ptrofs)(s:Snapshot)(sample cutoff:float32):Prop:={
 fr_stack:Stack original e m loc filter_vars;
 fr_pointer:Mem.load Mptr m(loc FS._pid)0=Some(Vptr b p);
 fr_sample:Mem.load Mfloat32 m(loc FS._samplingRate)0=Some(Vsingle sample);
 fr_cutoff:Mem.load Mfloat32 m(loc FS._cutoffFreq)0=Some(Vsingle cutoff);
 fr_enable:Mem.load Mbool m(loc FS._enableDFilter)0=Some(Vint Int.one);
 fr_object:Object m b p s;
 fr_origin:Mem.valid_block original b;
 fr_init:e!FS._lpf2pInit=None
}.
Theorem allocate:forall original b p s sample cutoff,Object original b p s->exists e ma m loc,
 Cexec.do_alloc_variables FE.ge empty_env original(filter_vars++fn_vars FS.f_filterReset)=(e,ma)/\
 Cexec.sem_bind_parameters FE.ge PureDenotation.quiet_world e ma filter_vars[Vptr b p;Vsingle sample;Vsingle cutoff;Vint Int.one]=Some m/\
 Context original e m loc b p s sample cutoff/\OldFrame original m.
Proof.
 intros original b p s sample cutoff O;destruct(allocate_stack original filter_vars filter_vars_nodup)as[e[ma[loc[AL[S0 OLD]]]]].
 assert(PIN:In(FS._pid,pid_ptr)filter_vars)by(left;reflexivity).
 assert(SIN:In(FS._samplingRate,tfloat)filter_vars)by(right;left;reflexivity).
 assert(CIN:In(FS._cutoffFreq,tfloat)filter_vars)by(right;right;left;reflexivity).
 assert(EIN:In(FS._enableDFilter,tbool)filter_vars)by(right;right;right;left;reflexivity).
 destruct(parameter_store original e ma loc filter_vars FS._pid pid_ptr(Vptr b p)Mptr S0 PIN(scalar_pointer _ _ _))as[mp[SP[DP S1]]].
 destruct(parameter_store original e mp loc filter_vars FS._samplingRate tfloat(Vsingle sample)Mfloat32 S1 SIN(scalar_float _))as[ms[SS[DS S2]]].
 destruct(parameter_store original e ms loc filter_vars FS._cutoffFreq tfloat(Vsingle cutoff)Mfloat32 S2 CIN(scalar_float _))as[mc[SC[DC S3]]].
 destruct(parameter_store original e mc loc filter_vars FS._enableDFilter tbool(Vint Int.one)Mbool S3 EIN(scalar_bool true))as[m[SE[DE S4]]].
 pose proof(stack_lookup _ _ _ _ _ S0 _ _ PIN)as PL;pose proof(stack_lookup _ _ _ _ _ S0 _ _ SIN)as SL;pose proof(stack_lookup _ _ _ _ _ S0 _ _ CIN)as CL;pose proof(stack_lookup _ _ _ _ _ S0 _ _ EIN)as EL.
 assert(DPS:loc FS._pid<>loc FS._samplingRate)by(eapply stack_distinct;[exact S0|exact PIN|exact SIN|vm_compute;discriminate]).
 assert(DPC:loc FS._pid<>loc FS._cutoffFreq)by(eapply stack_distinct;[exact S0|exact PIN|exact CIN|vm_compute;discriminate]).
 assert(DPE:loc FS._pid<>loc FS._enableDFilter)by(eapply stack_distinct;[exact S0|exact PIN|exact EIN|vm_compute;discriminate]).
 assert(DSC:loc FS._samplingRate<>loc FS._cutoffFreq)by(eapply stack_distinct;[exact S0|exact SIN|exact CIN|vm_compute;discriminate]).
 assert(DSE:loc FS._samplingRate<>loc FS._enableDFilter)by(eapply stack_distinct;[exact S0|exact SIN|exact EIN|vm_compute;discriminate]).
 assert(DCE:loc FS._cutoffFreq<>loc FS._enableDFilter)by(eapply stack_distinct;[exact S0|exact CIN|exact EIN|vm_compute;discriminate]).
 assert(FRAME:OldFrame original m).
 { eapply stack_store_frame;[exact S3|exact EIN| |exact SE];eapply stack_store_frame;[exact S2|exact CIN| |exact SC];eapply stack_store_frame;[exact S1|exact SIN| |exact SS];eapply stack_store_frame;[exact S0|exact PIN|exact OLD|exact SP]. }
 assert(BIND:Cexec.sem_bind_parameters FE.ge PureDenotation.quiet_world e ma filter_vars[Vptr b p;Vsingle sample;Vsingle cutoff;Vint Int.one]=Some m).
 { unfold filter_vars;cbn[FS.f_filterReset fn_params Cexec.sem_bind_parameters];rewrite PL,dec_eq_true;unfold pid_ptr,pid_type in DP;rewrite DP,SL,dec_eq_true,DS,CL,dec_eq_true,DC,EL,dec_eq_true,DE;reflexivity. }
 exists e,ma,m,loc;split;[change(Cexec.do_alloc_variables FE.ge empty_env original filter_vars=(e,ma));exact AL|];split;[exact BIND|];split;[|exact FRAME];constructor.
 - exact S4.
 - erewrite Mem.load_store_other by(exact SE||(left;exact DPE));erewrite Mem.load_store_other by(exact SC||(left;exact DPC));erewrite Mem.load_store_other by(exact SS||(left;exact DPS));erewrite Mem.load_store_same by exact SP;reflexivity.
 - erewrite Mem.load_store_other by(exact SE||(left;exact DSE));erewrite Mem.load_store_other by(exact SC||(left;exact DSC));erewrite Mem.load_store_same by exact SS;reflexivity.
 - erewrite Mem.load_store_other by(exact SE||(left;exact DCE));erewrite Mem.load_store_same by exact SC;reflexivity.
 - erewrite Mem.load_store_same by exact SE;reflexivity.
 - eapply object_after_old;[exact O|exact FRAME].
 - exact(FivePIDResetSupport.Memory.reset_valid _ _ _ (object_memory _ _ _ _ O)).
 - pose proof(allocation_keeps_binding FE.ge filter_vars empty_env original FS._lpf2pInit ltac:(unfold filter_vars;vm_compute;intuition discriminate))as K;rewrite AL in K;cbn[fst]in K;rewrite PTree.gempty in K;exact K.
Qed.
Print Assumptions allocate.
