From Stdlib Require Import List ZArith.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePIDSupport Require Import Bits.
From FiveCrazyfliePID Require Import Source Execution.
From PprzTrigInitSupport Require Import Control.
Import ListNotations.
Definition LocalFreeable(ge:Csem.genv)(e:env)(m:mem):Prop:=
 forall id b ty,e!id=Some(b,ty)->Mem.range_perm m b 0(sizeof ge ty)Cur Freeable.
Definition FreshFrom(e:env)(m:mem):Prop:=
 forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False.
Lemma freeable_after_frame:forall ge e m mf,LocalFreeable ge e m->OldFrame m mf->LocalFreeable ge e mf.
Proof.
 intros ge e m mf F KEEP id b ty LOOK.
 eapply range_perm_access_preserved;[exact(old_access _ _ KEEP)|eapply F;exact LOOK].
Qed.
Lemma free_preserves_original:forall ge e original m,
 env_separated e->LocalFreeable ge e m->FreshFrom e original->OldFrame original m->
 exists mf,Mem.free_list m(blocks_of_env ge e)=Some mf /\OldFrame original mf.
Proof.
 intros ge e original m SEP FREE FRESH FRAME.
 destruct(free_environment ge e m SEP FREE)as[mf[FM[LOAD ACCESS]]].
 exists mf;split;[exact FM|constructor].
 - intros ch b ofs VB;rewrite(LOAD ch b ofs(FRESH b VB));apply old_load;assumption.
 - intros b ofs n VB;erewrite free_environment_bytes_frame by(exact FM||exact(FRESH b VB));apply old_bytes;assumption.
 - intros ch b ofs perm VA;apply ACCESS.
   + apply FRESH;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor].
   + eapply old_access;eauto.
 - intros b VB;apply(free_list_valid _ _ _ FM);eapply old_valid;eauto.
Qed.
Print Assumptions free_preserves_original.

Record XYContext(original:mem)(e:env)(m:mem)(bx bY:block)(x y:float32):Prop:={
 xy_x:e!Source._x=Some(bx,tfloat);
 xy_y:e!Source._y=Some(bY,tfloat);
 xy_load_x:Mem.load Mfloat32 m bx 0=Some(Vsingle x);
 xy_load_y:Mem.load Mfloat32 m bY 0=Some(Vsingle y);
 xy_separated:env_separated e;
 xy_free:LocalFreeable Execution.ge e m;
 xy_fresh:FreshFrom e original;
 xy_frame:OldFrame original m;
 xy_function:e!Source.___FLOAT_BITS=None
}.
Lemma from_load_valid:forall ch m b ofs v,Mem.load ch m b ofs=Some v->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact H|constructor]. Qed.
Lemma xy_after:forall original e m mf bx bY x y,
 XYContext original e m bx bY x y->OldFrame m mf->XYContext original e mf bx bY x y.
Proof.
 intros original e m mf bx bY x y C FRAME;destruct C as[X Y LX LY SEP FREE FRESH OLD FUN];constructor;auto.
 - rewrite(old_load _ _ FRAME Mfloat32 bx 0(from_load_valid _ _ _ _ _ LX));assumption.
 - rewrite(old_load _ _ FRAME Mfloat32 bY 0(from_load_valid _ _ _ _ _ LY));assumption.
 - eapply freeable_after_frame;eauto.
 - eapply old_frame_trans;eauto.
Qed.
Definition xy_vars:list(ident*type):=[(Source._x,tfloat);(Source._y,tfloat)].
Lemma xy_vars_nodup:NoDup(map fst xy_vars).
Proof. unfold xy_vars;cbn;constructor.
 - simpl;intros[EQ|BAD];[vm_compute in EQ;discriminate|contradiction].
 - constructor;[simpl;tauto|constructor].
Qed.
Theorem xy_allocate:forall original x y,exists e ma m bx bY,
 Cexec.do_alloc_variables Execution.ge empty_env original xy_vars=(e,ma) /\
 Cexec.sem_bind_parameters Execution.ge Control.quiet e ma xy_vars[Vsingle x;Vsingle y]=Some m /\
 XYContext original e m bx bY x y.
Proof.
 intros original x y.
 destruct(Cexec.do_alloc_variables Execution.ge empty_env original xy_vars)as[e ma]eqn:AL.
 destruct(allocated_variable Execution.ge xy_vars empty_env original Source._x tfloat xy_vars_nodup(or_introl eq_refl))as[bx[X[FX[VX PX]]]].
 destruct(allocated_variable Execution.ge xy_vars empty_env original Source._y tfloat xy_vars_nodup(or_intror(or_introl eq_refl)))as[bY[Y[FY[VY PY]]]].
 rewrite AL in X,Y,PX,PY;cbn[fst snd]in X,Y,PX,PY.
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated Execution.ge xy_vars empty_env original
  ltac:(intros id b ty E;rewrite PTree.gempty in E;discriminate)
  ltac:(intros id1 id2 b ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as S.
  rewrite AL in S;exact S. }
 assert(DIFF:bx<>bY).
 { intro EQ;subst bY;assert(ID:Source._x=Source._y)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(FREE:LocalFreeable Execution.ge e ma).
 { intros id b ty E;pose proof(Cexec.do_alloc_variables_sound Execution.ge xy_vars empty_env original)as A.
   rewrite AL in A;cbn[fst snd]in A.
   destruct(allocated_environment_origin Execution.ge xy_vars original e ma A id b ty E)as[EQ|[EQ|BAD]];[| |contradiction].
   - injection EQ as EI ET;subst id ty;rewrite X in E;injection E as EB;subst b;exact PX.
   - injection EQ as EI ET;subst id ty;rewrite Y in E;injection E as EB;subst b;exact PY. }
 assert(FRESH:FreshFrom e original).
 { intros b VB id ty E;pose proof(Cexec.do_alloc_variables_sound Execution.ge xy_vars empty_env original)as A.
   rewrite AL in A;cbn[fst snd]in A.
   destruct(allocated_environment_origin Execution.ge xy_vars original e ma A id b ty E)as[EQ|[EQ|BAD]];[| |contradiction].
   - injection EQ as EI ET;subst id ty;rewrite X in E;injection E as EB;subst b;exact(FX VB).
   - injection EQ as EI ET;subst id ty;rewrite Y in E;injection E as EB;subst b;exact(FY VB). }
 assert(AX:Mem.valid_access ma Mfloat32 bx 0 Writable)by(apply access32;exact PX).
 destruct(Mem.valid_access_store ma Mfloat32 bx 0(Vsingle x)AX)as[mx SX].
 assert(AY:Mem.valid_access mx Mfloat32 bY 0 Writable).
 { eapply Mem.store_valid_access_1;[exact SX|apply access32;exact PY]. }
 destruct(Mem.valid_access_store mx Mfloat32 bY 0(Vsingle y)AY)as[m SY].
 assert(LX:Mem.load Mfloat32 m bx 0=Some(Vsingle x)).
 { erewrite Mem.load_store_other by(exact SY||(left;exact DIFF));erewrite Mem.load_store_same by exact SX;reflexivity. }
 assert(LY:Mem.load Mfloat32 m bY 0=Some(Vsingle y)).
 { erewrite Mem.load_store_same by exact SY;reflexivity. }
 assert(FINALFREE:LocalFreeable Execution.ge e m).
 { intros id b ty LOOK z RANGE;eapply Mem.perm_store_1;[exact SY|];eapply Mem.perm_store_1;[exact SX|];apply(FREE id b ty LOOK);exact RANGE. }
 assert(FRAME:OldFrame original m).
 { constructor.
   - intros ch b ofs VB.
     erewrite Mem.load_store_other by(exact SY||(left;intro EQ;subst b;exact(FY VB))).
     erewrite Mem.load_store_other by(exact SX||(left;intro EQ;subst b;exact(FX VB))).
     pose proof(allocation_load_frame Execution.ge xy_vars empty_env original ch b ofs VB)as KEEP;rewrite AL in KEEP;exact KEEP.
   - intros b ofs n VB.
     erewrite Mem.loadbytes_store_other by(exact SY||(left;intro EQ;subst b;exact(FY VB))).
     erewrite Mem.loadbytes_store_other by(exact SX||(left;intro EQ;subst b;exact(FX VB))).
     pose proof(allocation_bytes_frame Execution.ge xy_vars empty_env original b ofs n VB)as KEEP;rewrite AL in KEEP;exact KEEP.
   - intros ch b ofs perm VA;eapply Mem.store_valid_access_1;[exact SY|];eapply Mem.store_valid_access_1;[exact SX|].
     pose proof(allocation_access Execution.ge xy_vars empty_env original ch b ofs perm VA)as KEEP;rewrite AL in KEEP;exact KEEP.
   - intros b VB;eapply Mem.store_valid_block_1;[exact SY|];eapply Mem.store_valid_block_1;[exact SX|].
     pose proof(allocation_valid_block Execution.ge xy_vars empty_env original b VB)as KEEP;rewrite AL in KEEP;exact KEEP. }
 assert(FUN:e!Source.___FLOAT_BITS=None).
 { pose proof(allocation_keeps_binding Execution.ge xy_vars empty_env original Source.___FLOAT_BITS)as KEEP.
   assert(NOT:~In Source.___FLOAT_BITS(map fst xy_vars)).
   { vm_compute;intros[EQ|[EQ|BAD]];try discriminate;contradiction. }
   specialize(KEEP NOT);rewrite AL in KEEP;cbn[fst]in KEEP;rewrite PTree.gempty in KEEP;exact KEEP. }
 assert(BIND:Cexec.sem_bind_parameters Execution.ge Control.quiet e ma xy_vars[Vsingle x;Vsingle y]=Some m).
 { unfold xy_vars;cbn[Cexec.sem_bind_parameters];rewrite X,dec_eq_true.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SX.
   rewrite Y,dec_eq_true.
   cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
   rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SY;reflexivity. }
 exists e,ma,m,bx,bY;split;[reflexivity|split;[exact BIND|constructor;assumption]].
Qed.
Print Assumptions xy_allocate.
