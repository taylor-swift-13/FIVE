From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePIDSupport Require Import Contract Bits Memory CallMemory.
From FivePIDCompleteResetBound Require Import Spec.
From FivePIDCompleteResetBoundSupport Require Import InitializerLocals.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FE.ge.
Record Stack(original:mem)(e:env)(m:mem)(loc:ident->block)(vars:list(ident*type)):Prop:={
 stack_lookup:forall id ty,In(id,ty)vars->e!id=Some(loc id,ty);
 stack_free:LocalFreeable FE.ge e m;
 stack_sep:env_separated e;
 stack_fresh:FreshFrom e original
}.
Theorem allocate_stack:forall original vars,NoDup(map fst vars)->exists e ma loc,
 Cexec.do_alloc_variables FE.ge empty_env original vars=(e,ma)/\Stack original e ma loc vars/\OldFrame original ma.
Proof.
 intros original vars ND;destruct(Cexec.do_alloc_variables FE.ge empty_env original vars)as[e ma]eqn:AL.
 set(loc:=fun id=>match e!id with Some(bb,_)=>bb|None=>1%positive end).
 assert(ALL:forall id ty,In(id,ty)vars->e!id=Some(loc id,ty)/\~Mem.valid_block original(loc id)/\Mem.range_perm ma(loc id)0(sizeof FE.ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable FE.ge vars empty_env original id ty ND IN)as[bb[LOOK[FRESH[VB PERM]]]].
   rewrite AL in LOOK,PERM;cbn[fst snd]in LOOK,PERM;assert(LOC:loc id=bb)by(unfold loc;rewrite LOOK;reflexivity);rewrite LOC;auto. }
 exists e,ma,loc;split;[reflexivity|];split.
 - constructor.
   + intros;apply(proj1(ALL id ty H)).
   + intros id bb ty LOOK;pose proof(Cexec.do_alloc_variables_sound FE.ge vars empty_env original)as SOUND;rewrite AL in SOUND;cbn[fst snd]in SOUND.
     pose proof(allocated_environment_origin FE.ge vars original e ma SOUND id bb ty LOOK)as IN.
     destruct(ALL id ty IN)as[SAME[FRESH PERM]];rewrite LOOK in SAME;injection SAME as EQ;subst bb;exact PERM.
   + pose proof(allocation_env_separated FE.ge vars empty_env original ltac:(intros id q ty E;rewrite PTree.gempty in E;discriminate)ltac:(intros id1 id2 q ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as SP;rewrite AL in SP;exact SP.
   + intros bb VB id ty LOOK;pose proof(Cexec.do_alloc_variables_sound FE.ge vars empty_env original)as SOUND;rewrite AL in SOUND;cbn[fst snd]in SOUND.
     pose proof(allocated_environment_origin FE.ge vars original e ma SOUND id bb ty LOOK)as IN.
     destruct(ALL id ty IN)as[SAME[NEW PERM]];rewrite LOOK in SAME;injection SAME as EQ;subst bb;apply NEW;exact VB.
 - constructor.
   + intros ch bb z VB;pose proof(allocation_load_frame FE.ge vars empty_env original ch bb z VB)as K;rewrite AL in K;exact K.
   + intros bb z n VB;pose proof(allocation_bytes_frame FE.ge vars empty_env original bb z n VB)as K;rewrite AL in K;exact K.
   + intros ch bb z perm VA;pose proof(allocation_access FE.ge vars empty_env original ch bb z perm VA)as K;rewrite AL in K;exact K.
   + intros bb VB;pose proof(allocation_valid_block FE.ge vars empty_env original bb VB)as K;rewrite AL in K;exact K.
Qed.
Inductive Scalar:type->val->memory_chunk->Prop:=
 |scalar_float:forall x,Scalar tfloat(Vsingle x)Mfloat32
 |scalar_pointer:forall ty b p,Scalar(tptr ty)(Vptr b p)Mptr
 |scalar_bool:forall(enabled:bool),Scalar tbool(Vint(if enabled then Int.one else Int.zero))Mbool.
Theorem parameter_store:forall original e m loc vars id ty v ch,
 Stack original e m loc vars->In(id,ty)vars->Scalar ty v ch->exists mf,
 Mem.store ch m(loc id)0 v=Some mf/\
 Cexec.do_assign_loc FE.ge PureDenotation.quiet_world ty m(loc id)Ptrofs.zero Full v=Some(PureDenotation.quiet_world,E0,mf,v)/\
 Stack original e mf loc vars.
Proof.
 intros original e m loc vars id ty v ch ST IN KIND.
 pose proof(stack_lookup _ _ _ _ _ ST id ty IN)as LOOK.
 assert(ACCESS:Mem.valid_access m ch(loc id)0 Writable).
 { destruct KIND;split.
 - intros z R;eapply Mem.perm_implies;[apply(stack_free _ _ _ _ _ ST id _ tfloat LOOK);change(0<=z<4);cbn[size_chunk]in R;lia|constructor].
 - change(4|0);exists 0;lia.
 - intros z R;eapply Mem.perm_implies;[apply(stack_free _ _ _ _ _ ST id _ (tptr ty)LOOK);change(0<=z<8);change(0<=z<8)in R;exact R|constructor].
 - change(8|0);exists 0;lia.
 - intros z R;eapply Mem.perm_implies;[apply(stack_free _ _ _ _ _ ST id _ tbool LOOK);change(0<=z<1);cbn[size_chunk]in R;lia|constructor].
 - change(1|0);exists 0;lia. }
 destruct(Mem.valid_access_store m ch(loc id)0 v ACCESS)as[mf STORE].
 exists mf;split;[exact STORE|];split.
 - destruct KIND;cbv[Cexec.do_assign_loc tfloat tbool tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite Ptrofs.unsigned_zero,zle_true by(change(8<=18446744073709551616);lia);rewrite STORE;reflexivity.
 - constructor;[exact(stack_lookup _ _ _ _ _ ST)| |exact(stack_sep _ _ _ _ _ ST)|exact(stack_fresh _ _ _ _ _ ST)].
   intros k bb tk LOOK' z R;eapply Mem.perm_store_1;[exact STORE|apply(stack_free _ _ _ _ _ ST k bb tk LOOK');exact R].
Qed.
Lemma stack_distinct:forall original e m loc vars id ty k tk,Stack original e m loc vars->In(id,ty)vars->In(k,tk)vars->id<>k->loc id<>loc k.
Proof. intros original e m loc vars id ty k tk S ID K NE EQ;apply NE;eapply(stack_sep _ _ _ _ _ S);[apply(stack_lookup _ _ _ _ _ S);exact ID|rewrite EQ;apply(stack_lookup _ _ _ _ _ S);exact K]. Qed.
Lemma stack_missing:forall original e m loc vars id,Stack original e m loc vars->Cexec.do_alloc_variables FE.ge empty_env original vars=(e,m)->~In id(map fst vars)->e!id=None.
Proof. intros original e m loc vars id S AL NI;pose proof(allocation_keeps_binding FE.ge vars empty_env original id NI)as K;rewrite AL in K;cbn[fst]in K;rewrite PTree.gempty in K;exact K. Qed.
Print Assumptions allocate_stack.
Print Assumptions parameter_store.

Lemma stack_after_access:forall original e m mf loc vars,Stack original e m loc vars->
 (forall ch bb z perm,Mem.valid_access m ch bb z perm->Mem.valid_access mf ch bb z perm)->Stack original e mf loc vars.
Proof. intros original e m mf loc vars S ACCESS;constructor;[exact(stack_lookup _ _ _ _ _ S)| |exact(stack_sep _ _ _ _ _ S)|exact(stack_fresh _ _ _ _ _ S)].
 intros id bb ty LOOK;eapply range_perm_access_preserved;[exact ACCESS|apply(stack_free _ _ _ _ _ S id bb ty LOOK)]. Qed.
Lemma stack_store_frame:forall original e m mf loc vars id ty ch v,Stack original e m loc vars->In(id,ty)vars->OldFrame original m->Mem.store ch m(loc id)0 v=Some mf->OldFrame original mf.
Proof. intros original e m mf loc vars id ty ch v S IN OLD STORE;eapply fresh_store_frame;[exact OLD| |exact STORE];intro VB;eapply(stack_fresh _ _ _ _ _ S);[exact VB|apply(stack_lookup _ _ _ _ _ S);exact IN]. Qed.
Lemma free_stack:forall original e m loc vars,Stack original e m loc vars->exists mf,
 Mem.free_list m(blocks_of_env FE.ge e)=Some mf/\
 (forall ch bb z,Mem.valid_block original bb->Mem.load ch mf bb z=Mem.load ch m bb z)/\
 (forall ch bb z perm,Mem.valid_block original bb->Mem.valid_access m ch bb z perm->Mem.valid_access mf ch bb z perm).
Proof.
 intros original e m loc vars S;destruct(free_environment FE.ge e m(stack_sep _ _ _ _ _ S)(stack_free _ _ _ _ _ S))as[mf[FREE[LOAD ACCESS]]].
 exists mf;split;[exact FREE|];split.
 - intros ch bb z VB;apply LOAD;intros id ty LOOK;exact(stack_fresh _ _ _ _ _ S bb VB id ty LOOK).
 - intros ch bb z perm VB VA;apply ACCESS;[intros id ty LOOK;exact(stack_fresh _ _ _ _ _ S bb VB id ty LOOK)|exact VA].
Qed.
