From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePIDSupport Require Import Contract Bits Memory CallMemory.
From FiveLPSupport Require Import Contract Memory.
From FivePIDCompleteResetBound Require Import Spec.
From FivePIDCompleteResetBoundSupport Require Import Initializer InitializerMath InitializerLocals InitializerExecution WrapperStack InitGuard.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Definition init_vars:=fn_params FS.f_lpf2pInit.
Lemma init_vars_nodup:NoDup(map fst init_vars).
Proof. unfold init_vars;cbn[FS.f_lpf2pInit fn_params];repeat constructor;simpl;intuition discriminate. Qed.
Record Context(original:mem)(e:env)(m:mem)(loc:ident->block)(b:block)(p:ptrofs)(s:Snapshot)(sample cutoff:float32):Prop:={
 iw_stack:Stack original e m loc init_vars;
 iw_pointer:Mem.load Mptr m(loc FS._lpfData)0=Some(Vptr b p);
 iw_sample:Mem.load Mfloat32 m(loc FS._sample_freq)0=Some(Vsingle sample);
 iw_cutoff:Mem.load Mfloat32 m(loc FS._cutoff_freq)0=Some(Vsingle cutoff);
 iw_object:LPMemory m b p s;
 iw_old:OldFrame original m;
 iw_set:e!FS._lpf2pSetCutoffFreq=None
}.
Theorem allocate:forall original b p s sample cutoff,LPMemory original b p s->exists e ma m loc,
 Cexec.do_alloc_variables FE.ge empty_env original(init_vars++fn_vars FS.f_lpf2pInit)=(e,ma)/\
 Cexec.sem_bind_parameters FE.ge PureDenotation.quiet_world e ma init_vars[Vptr b p;Vsingle sample;Vsingle cutoff]=Some m/\Context original e m loc b p s sample cutoff.
Proof.
 intros original b p s sample cutoff OBJECT;destruct(allocate_stack original init_vars init_vars_nodup)as[e[ma[loc[AL[S0 OLD]]]]].
 assert(PIN:In(FS._lpfData,Initializer.lp_pointer_type)init_vars)by(left;reflexivity).
 assert(SIN:In(FS._sample_freq,tfloat)init_vars)by(right;left;reflexivity).
 assert(CIN:In(FS._cutoff_freq,tfloat)init_vars)by(right;right;left;reflexivity).
 destruct(parameter_store original e ma loc init_vars FS._lpfData Initializer.lp_pointer_type(Vptr b p)Mptr S0 PIN(scalar_pointer _ _ _))as[mp[SP[DP S1]]].
 destruct(parameter_store original e mp loc init_vars FS._sample_freq tfloat(Vsingle sample)Mfloat32 S1 SIN(scalar_float _))as[ms[SS[DS S2]]].
 destruct(parameter_store original e ms loc init_vars FS._cutoff_freq tfloat(Vsingle cutoff)Mfloat32 S2 CIN(scalar_float _))as[m[SC[DC S3]]].
 pose proof(stack_lookup _ _ _ _ _ S0 _ _ PIN)as PL;pose proof(stack_lookup _ _ _ _ _ S0 _ _ SIN)as SL;pose proof(stack_lookup _ _ _ _ _ S0 _ _ CIN)as CL.
 assert(DPS:loc FS._lpfData<>loc FS._sample_freq)by(eapply stack_distinct;[exact S0|exact PIN|exact SIN|vm_compute;discriminate]).
 assert(DPC:loc FS._lpfData<>loc FS._cutoff_freq)by(eapply stack_distinct;[exact S0|exact PIN|exact CIN|vm_compute;discriminate]).
 assert(DSC:loc FS._sample_freq<>loc FS._cutoff_freq)by(eapply stack_distinct;[exact S0|exact SIN|exact CIN|vm_compute;discriminate]).
 assert(FRAME:OldFrame original m).
 { eapply stack_store_frame;[exact S2|exact CIN| |exact SC];eapply stack_store_frame;[exact S1|exact SIN| |exact SS];eapply stack_store_frame;[exact S0|exact PIN|exact OLD|exact SP]. }
 assert(BIND:Cexec.sem_bind_parameters FE.ge PureDenotation.quiet_world e ma init_vars[Vptr b p;Vsingle sample;Vsingle cutoff]=Some m).
 { unfold init_vars;cbn[FS.f_lpf2pInit fn_params Cexec.sem_bind_parameters];rewrite PL,dec_eq_true;unfold Initializer.lp_pointer_type,Initializer.lp_type in DP;rewrite DP,SL,dec_eq_true,DS,CL,dec_eq_true,DC;reflexivity. }
 exists e,ma,m,loc;split;[change(Cexec.do_alloc_variables FE.ge empty_env original init_vars=(e,ma));exact AL|];split;[exact BIND|];constructor.
 - exact S3.
 - erewrite Mem.load_store_other by(exact SC||(left;exact DPC));erewrite Mem.load_store_other by(exact SS||(left;exact DPS));erewrite Mem.load_store_same by exact SP;reflexivity.
 - erewrite Mem.load_store_other by(exact SC||(left;exact DSC));erewrite Mem.load_store_same by exact SS;reflexivity.
 - erewrite Mem.load_store_same by exact SC;reflexivity.
 - eapply lp_after_old;[exact OBJECT|exact FRAME].
 - exact FRAME.
 - pose proof(allocation_keeps_binding FE.ge init_vars empty_env original FS._lpf2pSetCutoffFreq ltac:(unfold init_vars;vm_compute;intuition discriminate))as K;rewrite AL in K;cbn[fst]in K;rewrite PTree.gempty in K;exact K.
Qed.
Definition set_type:=Tfunction[Initializer.lp_pointer_type;tfloat;tfloat]tvoid cc_default.
Definition set_block:block:=match Genv.find_symbol FE.ge FS._lpf2pSetCutoffFreq with Some b=>b|None=>1%positive end.
Lemma set_symbol:Genv.find_symbol FE.ge FS._lpf2pSetCutoffFreq=Some set_block.
Proof. vm_compute;reflexivity. Qed.
Lemma set_function:Genv.find_funct FE.ge(Vptr set_block Ptrofs.zero)=Some(Internal FS.f_lpf2pSetCutoffFreq).
Proof. vm_compute;reflexivity. Qed.
Definition set_call:expr:=match fn_body FS.f_lpf2pInit with Ssequence _ (Sdo call)=>call|_=>Eval Vundef tvoid end.
Lemma pure_args_cons:forall ge e m a args v values,
 PureDenotation.pure_rval ge e m a=Some v->CallPrefix.pure_args ge e m args=Some values->
 CallPrefix.pure_args ge e m(Econs a args)=Some(Econs(Eval v(typeof a))values).
Proof. intros;change(match PureDenotation.pure_rval ge e m a,CallPrefix.pure_args ge e m args with Some value,Some tail=>Some(Econs(Eval value(typeof a))tail)|_,_=>None end=Some(Econs(Eval v(typeof a))values));rewrite H,H0;reflexivity. Qed.
Lemma set_pure_call:forall original e m loc b p s sample cutoff,Context original e m loc b p s sample cutoff->
 CallPrefix.pure_call FE.ge e m set_call(Internal FS.f_lpf2pSetCutoffFreq)[Vptr b p;Vsingle sample;Vsingle cutoff]tvoid.
Proof.
 intros original e m loc b p s sample cutoff CTX.
 pose proof(stack_lookup _ _ _ _ _ (iw_stack _ _ _ _ _ _ _ _ _ CTX)FS._lpfData Initializer.lp_pointer_type(or_introl eq_refl))as PL.
 pose proof(stack_lookup _ _ _ _ _ (iw_stack _ _ _ _ _ _ _ _ _ CTX)FS._sample_freq tfloat(or_intror(or_introl eq_refl)))as SL.
 pose proof(stack_lookup _ _ _ _ _ (iw_stack _ _ _ _ _ _ _ _ _ CTX)FS._cutoff_freq tfloat(or_intror(or_intror(or_introl eq_refl))))as CL.
 assert(PV:PureDenotation.pure_rval FE.ge e m Initializer.lp_pointer=Some(Vptr b p))by(eapply Initializer.pointer_value;[exact PL|exact(iw_pointer _ _ _ _ _ _ _ _ _ CTX)]).
 pose proof(InitializerMath.local_value e m FS._sample_freq(loc FS._sample_freq)sample SL(iw_sample _ _ _ _ _ _ _ _ _ CTX))as SV.
 pose proof(InitializerMath.local_value e m FS._cutoff_freq(loc FS._cutoff_freq)cutoff CL(iw_cutoff _ _ _ _ _ _ _ _ _ CTX))as CV.
 assert(FV:PureDenotation.pure_rval FE.ge e m(Evalof(Evar FS._lpf2pSetCutoffFreq set_type)set_type)=Some(Vptr set_block Ptrofs.zero)).
 { eapply pure_read;[reflexivity| |reflexivity];cbn[PureDenotation.pure_lval];rewrite(iw_set _ _ _ _ _ _ _ _ _ CTX),set_symbol;reflexivity. }
 exists(Evalof(Evar FS._lpf2pSetCutoffFreq set_type)set_type),(Econs Initializer.lp_pointer(Econs(local_float FS._sample_freq)(Econs(local_float FS._cutoff_freq)Enil))),(Vptr set_block Ptrofs.zero),(Econs(Eval(Vptr b p)Initializer.lp_pointer_type)(Econs(Eval(Vsingle sample)tfloat)(Econs(Eval(Vsingle cutoff)tfloat)Enil))).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split;[exact FV|];split.
 - eapply pure_args_cons;[exact PV|];eapply pure_args_cons;[exact SV|];eapply pure_args_cons;[exact CV|reflexivity].
 - eapply red_call with(tyargs:=[Initializer.lp_pointer_type;tfloat;tfloat])(tyres:=tvoid)(cconv:=cc_default);[exact set_function|repeat constructor;reflexivity|reflexivity|reflexivity].
Qed.
Print Assumptions allocate.
Print Assumptions set_pure_call.

Lemma cleanup_post:forall original e m loc vars b p s sample cutoff T C,
 Stack original e m loc vars->Mem.valid_block original b->InitPost original b p s sample cutoff T C Vundef m->exists mf,
 Mem.free_list m(blocks_of_env FE.ge e)=Some mf/\InitPost original b p s sample cutoff T C Vundef mf.
Proof.
 intros original e m loc vars b p s sample cutoff T C STACK VB POST.
 destruct(free_stack _ _ _ _ _ STACK)as[mf[FREE[LOAD ACCESS]]].
 exists mf;split;[exact FREE|];constructor.
 - reflexivity.
 - constructor.
   + exact(lp_offset _ _ _ _ (init_object _ _ _ _ _ _ _ _ _ _ POST)).
   + intros j J;rewrite LOAD by exact VB;exact(lp_load _ _ _ _ (init_object _ _ _ _ _ _ _ _ _ _ POST)j J).
   + intros j J;apply ACCESS;[exact VB|exact(lp_write _ _ _ _ (init_object _ _ _ _ _ _ _ _ _ _ POST)j J)].
 - intros ch bb z VALID OUT;rewrite LOAD by exact VALID;apply(init_other _ _ _ _ _ _ _ _ _ _ POST);assumption.
 - intros ch bb z perm VA;apply ACCESS.
   + eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor].
   + apply(init_access _ _ _ _ _ _ _ _ _ _ POST);exact VA.
 - intros bb VALID;apply(free_valid _ _ _ FREE);apply(init_valid _ _ _ _ _ _ _ _ _ _ POST);exact VALID.
Qed.
Theorem init_call_total:forall original b p s sample cutoff T C base Q,
 LPMemory original b p s->NumericalBinding sample cutoff T C->Positive cutoff->is_call_cont base->
 (forall v mf,InitPost original b p s sample cutoff T C v mf->Total.total FE.ge Q(Returnstate v base mf))->
 Total.total FE.ge Q(Callstate(Internal FS.f_lpf2pInit)[Vptr b p;Vsingle sample;Vsingle cutoff]base original).
Proof.
 intros original b p s sample cutoff T C base Q OBJECT MI POS BASE END.
 destruct(allocate original b p s sample cutoff OBJECT)as[e[ma[m[loc[ALLOC[BIND CTX]]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - cbn[FS.f_lpf2pInit fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - exact ALLOC.
 - exact BIND.
 - change(Total.total FE.ge Q(State FS.f_lpf2pInit(Ssequence(Sifthenelse init_guard(Sreturn None)Sskip)(Sdo set_call))base e m)).
   apply Control.sequence_total;apply Control.if_start_total.
   eapply InitGuard.guard_total with(bp:=loc FS._lpfData)(bc:=loc FS._cutoff_freq)(b:=b)(p:=p)(s:=s)(cutoff:=cutoff).
   + apply(stack_lookup _ _ _ _ _ (iw_stack _ _ _ _ _ _ _ _ _ CTX));left;reflexivity.
   + apply(stack_lookup _ _ _ _ _ (iw_stack _ _ _ _ _ _ _ _ _ CTX));right;right;left;reflexivity.
   + exact(iw_pointer _ _ _ _ _ _ _ _ _ CTX).
   + exact(iw_cutoff _ _ _ _ _ _ _ _ _ CTX).
   + exact(iw_object _ _ _ _ _ _ _ _ _ CTX).
   + exact(proj2 POS).
   + eapply Control.if_value_total with(choice:=false);[reflexivity|].
     apply Control.skip_sequence_total;apply Control.do_total.
     eapply CallPrefix.pure_call_prefix_total;[eapply set_pure_call;exact CTX|].
     eapply initializer_call_total;[exact(iw_object _ _ _ _ _ _ _ _ _ CTX)|exact MI|exact I|].
     intros v mf POST;pose proof(init_void _ _ _ _ _ _ _ _ _ _ POST)as V;subst v.
     apply Control.return_to_caller_total;apply Control.do_value_total.
     assert(STACK:Stack original e mf loc init_vars)by(eapply stack_after_access;[exact(iw_stack _ _ _ _ _ _ _ _ _ CTX)|exact(init_access _ _ _ _ _ _ _ _ _ _ POST)]).
     assert(P:InitPost original b p s sample cutoff T C Vundef mf).
     { constructor.
     - reflexivity.
     - exact(init_object _ _ _ _ _ _ _ _ _ _ POST).
     - intros ch bb z VALID OUT;rewrite(init_other _ _ _ _ _ _ _ _ _ _ POST ch bb z(old_valid _ _ (iw_old _ _ _ _ _ _ _ _ _ CTX)bb VALID)OUT);exact(old_load _ _ (iw_old _ _ _ _ _ _ _ _ _ CTX)ch bb z VALID).
     - intros ch bb z perm VA;apply(init_access _ _ _ _ _ _ _ _ _ _ POST);apply(old_access _ _ (iw_old _ _ _ _ _ _ _ _ _ CTX));exact VA.
     - intros bb VALID;apply(init_valid _ _ _ _ _ _ _ _ _ _ POST);apply(old_valid _ _ (iw_old _ _ _ _ _ _ _ _ _ CTX));exact VALID. }
     destruct(cleanup_post _ _ _ _ _ _ _ _ _ _ _ _ STACK(lp_valid _ _ _ _ OBJECT)P)as[final[FREE FINAL]].
     eapply Control.skip_call_total;[exact BASE|exact FREE|apply END;exact FINAL].
Qed.
Print Assumptions init_call_total.
