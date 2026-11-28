From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From PprzTrigInitSupport Require Import Control.
From FivePIDSupport Require Import Contract Bits CallMemory Locals.
From FivePIDResetSupport Require Import Contract Memory.
Import ListNotations.
Local Open Scope Z_scope.
Record ResetLocals(original:mem)(e:env)(m:mem)(bp bx b:block)(p:ptrofs)(x:float32):Prop:={
 local_p:e!RS._pid=Some(bp,pid_pointer_type);local_x:e!RS._actual=Some(bx,tfloat);
 local_load_p:Mem.load Mptr m bp 0=Some(Vptr b p);local_load_x:Mem.load Mfloat32 m bx 0=Some(Vsingle x);
 local_sep:env_separated e;local_free:LocalFreeable RE.ge e m;local_fresh:FreshFrom e original
}.
Definition vars:list(ident*type):=[(RS._pid,pid_pointer_type);(RS._actual,tfloat)].
Lemma vars_nodup:NoDup(map fst vars).
Proof. unfold vars;cbn;repeat constructor;simpl;intuition discriminate. Qed.
Theorem locals_allocate:forall original b p x,exists e ma m bp bx,
 Cexec.do_alloc_variables RE.ge empty_env original vars=(e,ma)/\
 Cexec.sem_bind_parameters RE.ge PureDenotation.quiet_world e ma vars[Vptr b p;Vsingle x]=Some m/\
 ResetLocals original e m bp bx b p x/\OldFrame original m.
Proof.
 intros original b p x;destruct(Cexec.do_alloc_variables RE.ge empty_env original vars)as[e ma]eqn:AL.
 destruct(allocated_variable RE.ge vars empty_env original RS._pid pid_pointer_type vars_nodup ltac:(unfold vars;simpl;auto))as[bp[P[FP[VP PP]]]].
 destruct(allocated_variable RE.ge vars empty_env original RS._actual tfloat vars_nodup ltac:(unfold vars;simpl;auto))as[bx[X[FX[VX PX]]]].
 rewrite AL in P,X,PP,PX;cbn[fst snd]in P,X,PP,PX.
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated RE.ge vars empty_env original
 ltac:(intros id q ty E;rewrite PTree.gempty in E;discriminate)
 ltac:(intros id1 id2 q ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as S;rewrite AL in S;exact S. }
 assert(NPX:bp<>bx).
 { intro EQ;subst bx;assert(ID:RS._pid=RS._actual)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(FREE:LocalFreeable RE.ge e ma).
 { intros id q ty E;pose proof(Cexec.do_alloc_variables_sound RE.ge vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin RE.ge vars original e ma A id q ty E)as[EQ|[EQ|BAD]];[| |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite P in E;injection E as EB;subst q;exact PP.
 - injection EQ as EI ET;subst id ty;rewrite X in E;injection E as EB;subst q;exact PX. }
 assert(FRESH:FreshFrom e original).
 { intros q VB id ty E;pose proof(Cexec.do_alloc_variables_sound RE.ge vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin RE.ge vars original e ma A id q ty E)as[EQ|[EQ|BAD]];[| |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite P in E;injection E as EB;subst q;exact(FP VB).
 - injection EQ as EI ET;subst id ty;rewrite X in E;injection E as EB;subst q;exact(FX VB). }
 assert(AP:Mem.valid_access ma Mptr bp 0 Writable)by(apply pointer_access;exact PP).
 destruct(Mem.valid_access_store ma Mptr bp 0(Vptr b p)AP)as[mp SP].
 assert(AX:Mem.valid_access mp Mfloat32 bx 0 Writable)by(eapply Mem.store_valid_access_1;[exact SP|apply access32;exact PX]).
 destruct(Mem.valid_access_store mp Mfloat32 bx 0(Vsingle x)AX)as[m SX].
 assert(LP:Mem.load Mptr m bp 0=Some(Vptr b p)).
 { erewrite Mem.load_store_other by(exact SX||(left;exact NPX));erewrite Mem.load_store_same by exact SP;reflexivity. }
 assert(LX:Mem.load Mfloat32 m bx 0=Some(Vsingle x))by(erewrite Mem.load_store_same by exact SX;reflexivity).
 assert(FINALFREE:LocalFreeable RE.ge e m).
 { intros id q ty LOOK z RANGE;eapply Mem.perm_store_1;[exact SX|];eapply Mem.perm_store_1;[exact SP|];apply(FREE id q ty LOOK);exact RANGE. }
 assert(FRAME:OldFrame original m).
 { constructor.
 - intros ch q ofs VB;erewrite Mem.load_store_other by(exact SX||(left;intro EQ;subst q;exact(FX VB)));erewrite Mem.load_store_other by(exact SP||(left;intro EQ;subst q;exact(FP VB))).
   pose proof(allocation_load_frame RE.ge vars empty_env original ch q ofs VB)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros q ofs n VB;erewrite Mem.loadbytes_store_other by(exact SX||(left;intro EQ;subst q;exact(FX VB)));erewrite Mem.loadbytes_store_other by(exact SP||(left;intro EQ;subst q;exact(FP VB))).
   pose proof(allocation_bytes_frame RE.ge vars empty_env original q ofs n VB)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros ch q ofs perm VA;eapply Mem.store_valid_access_1;[exact SX|];eapply Mem.store_valid_access_1;[exact SP|];pose proof(allocation_access RE.ge vars empty_env original ch q ofs perm VA)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros q VB;eapply Mem.store_valid_block_1;[exact SX|];eapply Mem.store_valid_block_1;[exact SP|];pose proof(allocation_valid_block RE.ge vars empty_env original q VB)as KEEP;rewrite AL in KEEP;exact KEEP. }
 assert(BIND:Cexec.sem_bind_parameters RE.ge PureDenotation.quiet_world e ma vars[Vptr b p;Vsingle x]=Some m).
 { unfold vars;cbn[Cexec.sem_bind_parameters];rewrite P,dec_eq_true;cbv[Cexec.do_assign_loc tfloat pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(8<=18446744073709551616);lia);rewrite SP;rewrite X,dec_eq_true;
 cbv[Cexec.do_assign_loc tfloat pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev];rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SX;reflexivity. }
 exists e,ma,m,bp,bx;split;[reflexivity|split;[exact BIND|split;[constructor;assumption|exact FRAME]]].
Qed.
Lemma locals_after_store:forall original e m mf bp bx b p x ch z v,
 ResetLocals original e m bp bx b p x->Mem.valid_block original b->Mem.store ch m b z v=Some mf->ResetLocals original e mf bp bx b p x.
Proof. intros original e m mf bp bx b p x ch z v L VB ST.
 assert(NP:b<>bp)by(intro EQ;subst b;eapply local_fresh;[exact L|exact VB|exact(local_p _ _ _ _ _ _ _ _ L)]).
 assert(NX:b<>bx)by(intro EQ;subst b;eapply local_fresh;[exact L|exact VB|exact(local_x _ _ _ _ _ _ _ _ L)]).
 destruct L as[P X LP LX SEP FREE FRESH];constructor;auto.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LP.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LX.
 - intros id bb ty LOOK q RG;eapply Mem.perm_store_1;[exact ST|apply(FREE id bb ty LOOK);exact RG].
Qed.
Print Assumptions locals_allocate.
