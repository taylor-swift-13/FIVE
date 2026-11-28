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

Lemma local_not_object:forall original e m loc b p s sample cutoff id ty,
 Context original e m loc b p s sample cutoff->In(id,ty)filter_vars->loc id<>b.
Proof. intros original e m loc b p s sample cutoff id ty C IN EQ;apply(stack_fresh _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ C)b(fr_origin _ _ _ _ _ _ _ _ _ C)id ty);rewrite<-EQ;apply(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ C));exact IN. Qed.
Theorem store_flag:forall original e m loc b p s sample cutoff,Context original e m loc b p s sample cutoff->exists mf,
 Mem.store Mbool m b(Contract.base p+92)(Vint Int.one)=Some mf/\Context original e mf loc b p s sample cutoff/\FC.PidMemory mf b p s.
Proof.
 intros original e m loc b p s sample cutoff CTX.
 destruct(Mem.valid_access_store m Mbool b(Contract.base p+92)(Vint Int.one)(flag_access _ _ _ _ (fr_object _ _ _ _ _ _ _ _ _ CTX)))as[mf STORE].
 exists mf;split;[exact STORE|];split;[|eapply flagged_memory;[exact(fr_object _ _ _ _ _ _ _ _ _ CTX)|exact STORE]];constructor.
 - eapply stack_after_access;[exact(fr_stack _ _ _ _ _ _ _ _ _ CTX)|intros;eapply Mem.store_valid_access_1;eauto].
 - erewrite Mem.load_store_other by(exact STORE||(left;eapply local_not_object;[exact CTX|left;reflexivity]));exact(fr_pointer _ _ _ _ _ _ _ _ _ CTX).
 - erewrite Mem.load_store_other by(exact STORE||(left;eapply local_not_object;[exact CTX|right;left;reflexivity]));exact(fr_sample _ _ _ _ _ _ _ _ _ CTX).
 - erewrite Mem.load_store_other by(exact STORE||(left;eapply local_not_object;[exact CTX|right;right;left;reflexivity]));exact(fr_cutoff _ _ _ _ _ _ _ _ _ CTX).
 - erewrite Mem.load_store_other by(exact STORE||(left;eapply local_not_object;[exact CTX|right;right;right;left;reflexivity]));exact(fr_enable _ _ _ _ _ _ _ _ _ CTX).
 - eapply object_after_flag;[exact(fr_object _ _ _ _ _ _ _ _ _ CTX)|exact STORE].
 - exact(fr_origin _ _ _ _ _ _ _ _ _ CTX).
 - exact(fr_init _ _ _ _ _ _ _ _ _ CTX).
Qed.
Definition flag_assignment:=Eassign enable_field enabled_param tbool.
Lemma parameter_enabled:forall original e m loc b p s sample cutoff,Context original e m loc b p s sample cutoff->
 PureDenotation.pure_rval FE.ge e m enabled_param=Some(Vint Int.one).
Proof.
 intros original e m loc b p s sample cutoff CTX;unfold enabled_param;eapply pure_read;[reflexivity|eapply pure_var;apply(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ CTX));right;right;right;left;reflexivity|].
 cbv[Cexec.do_deref_loc tbool noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv];rewrite Ptrofs.unsigned_zero,zle_true by(change(1<=18446744073709551616);lia);rewrite(fr_enable _ _ _ _ _ _ _ _ _ CTX);reflexivity.
Qed.
Lemma flag_evaluates:forall original e m mf loc b p s sample cutoff,Context original e m loc b p s sample cutoff->
 Mem.store Mbool m b(Contract.base p+92)(Vint Int.one)=Some mf->atomic_eval FE.ge e m flag_assignment=Some(Vint Int.one,mf).
Proof.
 intros original e m mf loc b p s sample cutoff CTX STORE.
 pose proof(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ CTX)FS._pid pid_ptr(or_introl eq_refl))as PL.
 unfold flag_assignment;cbn[atomic_eval typeof];rewrite dec_eq_true,(enable_lvalue e m(loc FS._pid)b p PL(fr_pointer _ _ _ _ _ _ _ _ _ CTX)),(parameter_enabled _ _ _ _ _ _ _ _ _ CTX).
 cbn[enable_field enabled_param typeof];unfold commit;cbv[sem_cast classify_cast tbool noattr Cexec.do_assign_loc access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite(object_position _ _ _ 92(object_memory _ _ _ _ (fr_object _ _ _ _ _ _ _ _ _ CTX))ltac:(lia));rewrite zle_true.
 - change(Int.eq Int.one Int.zero)with false;cbn beta iota zeta;rewrite STORE;reflexivity.
 - change(Contract.base p+92+1<=18446744073709551616);destruct(RC.reset_offset _ _ _ (object_memory _ _ _ _ (fr_object _ _ _ _ _ _ _ _ _ CTX)));change(Contract.base p+96<=18446744073709551615)in H0;lia.
Qed.
Lemma enabled_value:forall original e m loc b p s sample cutoff,Context original e m loc b p s sample cutoff->FC.PidMemory m b p s->
 PureDenotation.pure_rval FE.ge e m(Evalof enable_field tbool)=Some(Vint Int.one).
Proof.
 intros original e m loc b p s sample cutoff CTX MEM.
 pose proof(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ CTX)FS._pid pid_ptr(or_introl eq_refl))as PL.
 eapply pure_read;[reflexivity|eapply enable_lvalue;[exact PL|exact(fr_pointer _ _ _ _ _ _ _ _ _ CTX)]|].
 cbv[Cexec.do_deref_loc tbool noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.loadv].
 rewrite(object_position _ _ _ 92(object_memory _ _ _ _ (fr_object _ _ _ _ _ _ _ _ _ CTX))ltac:(lia));rewrite zle_true.
 - rewrite(FC.pid_enable _ _ _ _ MEM);reflexivity.
 - change(Contract.base p+92+1<=18446744073709551616);destruct(FC.pid_offset _ _ _ _ MEM);change(Contract.base p+96<=18446744073709551615)in H0;lia.
Qed.
Definition init_type:=Tfunction[Initializer.lp_pointer_type;tfloat;tfloat]tvoid cc_default.
Definition init_block:block:=match Genv.find_symbol FE.ge FS._lpf2pInit with Some b=>b|None=>1%positive end.
Lemma init_symbol:Genv.find_symbol FE.ge FS._lpf2pInit=Some init_block.
Proof. vm_compute;reflexivity. Qed.
Lemma init_function:Genv.find_funct FE.ge(Vptr init_block Ptrofs.zero)=Some(Internal FS.f_lpf2pInit).
Proof. vm_compute;reflexivity. Qed.
Definition init_call:expr:=match fn_body FS.f_filterReset with Ssequence _ (Sifthenelse _ (Sdo call) _)=>call|_=>Eval Vundef tvoid end.
Lemma init_pure_call:forall original e m loc b p s sample cutoff,Context original e m loc b p s sample cutoff->
 CallPrefix.pure_call FE.ge e m init_call(Internal FS.f_lpf2pInit)[Vptr b(filter_position p);Vsingle sample;Vsingle cutoff]tvoid.
Proof.
 intros original e m loc b p s sample cutoff CTX.
 pose proof(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ CTX)FS._pid pid_ptr(or_introl eq_refl))as PL.
 pose proof(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ CTX)FS._samplingRate tfloat(or_intror(or_introl eq_refl)))as SL.
 pose proof(stack_lookup _ _ _ _ _ (fr_stack _ _ _ _ _ _ _ _ _ CTX)FS._cutoffFreq tfloat(or_intror(or_intror(or_introl eq_refl))))as CL.
 assert(PV:PureDenotation.pure_rval FE.ge e m filter_address=Some(Vptr b(filter_position p)))by(eapply address_value;[exact PL|exact(fr_pointer _ _ _ _ _ _ _ _ _ CTX)]).
 pose proof(InitializerMath.local_value e m FS._samplingRate(loc FS._samplingRate)sample SL(fr_sample _ _ _ _ _ _ _ _ _ CTX))as SV.
 pose proof(InitializerMath.local_value e m FS._cutoffFreq(loc FS._cutoffFreq)cutoff CL(fr_cutoff _ _ _ _ _ _ _ _ _ CTX))as CV.
 assert(FV:PureDenotation.pure_rval FE.ge e m(Evalof(Evar FS._lpf2pInit init_type)init_type)=Some(Vptr init_block Ptrofs.zero)).
 { eapply pure_read;[reflexivity| |reflexivity];cbn[PureDenotation.pure_lval];rewrite(fr_init _ _ _ _ _ _ _ _ _ CTX),init_symbol;reflexivity. }
 exists(Evalof(Evar FS._lpf2pInit init_type)init_type),(Econs filter_address(Econs(local_float FS._samplingRate)(Econs(local_float FS._cutoffFreq)Enil))),(Vptr init_block Ptrofs.zero),(Econs(Eval(Vptr b(filter_position p))Initializer.lp_pointer_type)(Econs(Eval(Vsingle sample)tfloat)(Econs(Eval(Vsingle cutoff)tfloat)Enil))).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split;[exact FV|];split.
 - eapply InitWrapper.pure_args_cons;[exact PV|];eapply InitWrapper.pure_args_cons;[exact SV|];eapply InitWrapper.pure_args_cons;[exact CV|reflexivity].
 - eapply red_call with(tyargs:=[Initializer.lp_pointer_type;tfloat;tfloat])(tyres:=tvoid)(cconv:=cc_default);[exact init_function|repeat constructor;reflexivity|reflexivity|reflexivity].
Qed.
Definition filter_updated(s:Snapshot)(sample cutoff:float32)(T C:float32->float32)(j:nat):float32:=match j with
 |16%nat=>a1 T C sample cutoff|17%nat=>a2 T C sample cutoff|18%nat=>b0 T C sample cutoff
 |19%nat=>Float32.mul two32(b0 T C sample cutoff)|20%nat=>b0 T C sample cutoff|21%nat=>Float32.zero|22%nat=>Float32.zero|_=>s j end.
Theorem memory_after_init:forall m mf b p s sample cutoff T C v,Object m b p s->FC.PidMemory m b p s->
 InitPost m b(filter_position p)(fun j=>s(16+j)%nat)sample cutoff T C v mf->FC.PidMemory mf b p(filter_updated s sample cutoff T C).
Proof.
 intros m mf b p s sample cutoff T C v OBJ PID POST.
 pose proof(object_position m b p 64(object_memory _ _ _ _ OBJ)ltac:(lia))as POS;change(Contract.base(filter_position p)=Contract.base p+64)in POS.
 pose proof(FivePIDResetSupport.Memory.reset_valid _ _ _ (object_memory _ _ _ _ OBJ))as VB.
 constructor.
 - exact(FC.pid_offset _ _ _ _ PID).
 - intros j J;destruct(Nat.lt_ge_cases j 16)as[LOW|HIGH].
   + assert(VAL:filter_updated s sample cutoff T C j=s j)by(do 16(destruct j as[|j];[reflexivity|]);lia).
     rewrite VAL,(init_other _ _ _ _ _ _ _ _ _ _ POST Mfloat32 b(Contract.base p+float_offset j)VB).
     * exact(FC.pid_load _ _ _ _ PID j J).
     * unfold OutsideFilter;rewrite POS;right;left;cbn[size_chunk];unfold float_offset;lia.
   + assert(exists k,j=(16+k)%nat /\ (k<7)%nat)by(exists(j-16)%nat;split;lia);destruct H as[k[EQ K]];subst j.
     pose proof(lp_load _ _ _ _ (init_object _ _ _ _ _ _ _ _ _ _ POST)k K)as LOAD;rewrite POS in LOAD.
     replace(Contract.base p+float_offset(16+k)%nat)with(Contract.base p+64+float_offset k)by(unfold float_offset;rewrite Nat2Z.inj_add;change(Z.of_nat 16%nat)with 16;ring).
     assert(VAL:filter_updated s sample cutoff T C(16+k)%nat=filter_initialized(fun j=>s(16+j)%nat)sample cutoff T C k)by(do 7(destruct k as[|k];[reflexivity|]);lia).
     rewrite VAL;exact LOAD.
 - intros j J;apply(init_access _ _ _ _ _ _ _ _ _ _ POST);exact(FC.pid_write _ _ _ _ PID j J).
 - rewrite(init_other _ _ _ _ _ _ _ _ _ _ POST Mbool b(Contract.base p+92)VB).
   + exact(FC.pid_enable _ _ _ _ PID).
   + unfold OutsideFilter;rewrite POS;right;right;lia.
 - apply(init_access _ _ _ _ _ _ _ _ _ _ POST);exact(FC.pid_enable_write _ _ _ _ PID).
Qed.
Print Assumptions memory_after_init.

Record FilterPost(original:mem)(b:block)(p:ptrofs)(s:Snapshot)(sample cutoff:float32)(T C:float32->float32)(v:val)(mf:mem):Prop:={
 filter_void:v=Vundef;
 filter_object:FC.PidMemory mf b p(filter_updated s sample cutoff T C);
 filter_access:forall ch bb z perm,Mem.valid_access original ch bb z perm->Mem.valid_access mf ch bb z perm;
 filter_valid:forall bb,Mem.valid_block original bb->Mem.valid_block mf bb
}.
Theorem filter_call_total:forall original b p s sample cutoff T C base Q,
 Object original b p s->MathInterface sample cutoff T C->Positive cutoff->is_call_cont base->
 (forall v mf,FilterPost original b p s sample cutoff T C v mf->Total.total FE.ge Q(Returnstate v base mf))->
 Total.total FE.ge Q(Callstate(Internal FS.f_filterReset)[Vptr b p;Vsingle sample;Vsingle cutoff;Vint Int.one]base original).
Proof.
 intros original b p s sample cutoff T C base Q OBJECT MI POS BASE END.
 destruct(allocate original b p s sample cutoff OBJECT)as[e[ma[m[loc[ALLOC[BIND[CTX OLD]]]]]]].
 destruct(store_flag _ _ _ _ _ _ _ _ _ CTX)as[mflag[STORE[CFLAG PID]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - cbn[FS.f_filterReset fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - exact ALLOC.
 - exact BIND.
 - change(Total.total FE.ge Q(State FS.f_filterReset(Ssequence(Sdo flag_assignment)(Sifthenelse(Evalof enable_field tbool)(Sdo init_call)Sskip))base e m)).
   apply Control.sequence_total;apply Control.do_total.
   eapply atomic_do_prefix_total;[reflexivity|eapply flag_evaluates;[exact CTX|exact STORE]|].
   apply Control.do_value_total;apply Control.skip_sequence_total.
   eapply Control.if_pure_total with(v:=Vint Int.one)(choice:=true).
   + reflexivity.
   + eapply enabled_value;[exact CFLAG|exact PID].
   + reflexivity.
   + apply Control.do_total.
     eapply CallPrefix.pure_call_prefix_total;[eapply init_pure_call;exact CFLAG|].
     eapply init_call_total;[eapply filter_memory;exact(fr_object _ _ _ _ _ _ _ _ _ CFLAG)|exact MI|exact POS|exact I|].
     intros v mf POST;pose proof(init_void _ _ _ _ _ _ _ _ _ _ POST)as V;subst v.
     apply Control.return_to_caller_total;apply Control.do_value_total.
     pose proof(memory_after_init _ _ _ _ _ _ _ _ _ _ (fr_object _ _ _ _ _ _ _ _ _ CFLAG)PID POST)as AFTER.
     assert(STACK:Stack original e mf loc filter_vars)by(eapply stack_after_access;[exact(fr_stack _ _ _ _ _ _ _ _ _ CFLAG)|exact(init_access _ _ _ _ _ _ _ _ _ _ POST)]).
     destruct(free_stack _ _ _ _ _ STACK)as[final[FREE[LOAD ACCESS]]].
     eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;constructor].
     * reflexivity.
     * constructor.
       -- exact(FC.pid_offset _ _ _ _ AFTER).
       -- intros j J;rewrite LOAD by exact(fr_origin _ _ _ _ _ _ _ _ _ CTX);exact(FC.pid_load _ _ _ _ AFTER j J).
       -- intros j J;apply ACCESS;[exact(fr_origin _ _ _ _ _ _ _ _ _ CTX)|exact(FC.pid_write _ _ _ _ AFTER j J)].
       -- rewrite LOAD by exact(fr_origin _ _ _ _ _ _ _ _ _ CTX);exact(FC.pid_enable _ _ _ _ AFTER).
       -- apply ACCESS;[exact(fr_origin _ _ _ _ _ _ _ _ _ CTX)|exact(FC.pid_enable_write _ _ _ _ AFTER)].
     * intros ch bb z perm VA;apply ACCESS.
       -- eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor].
       -- apply(init_access _ _ _ _ _ _ _ _ _ _ POST);eapply Mem.store_valid_access_1;[exact STORE|apply(old_access _ _ OLD);exact VA].
     * intros bb VB;apply(free_valid _ _ _ FREE);apply(init_valid _ _ _ _ _ _ _ _ _ _ POST);eapply Mem.store_valid_block_1;[exact STORE|apply(old_valid _ _ OLD);exact VB].
Qed.
Print Assumptions filter_call_total.
