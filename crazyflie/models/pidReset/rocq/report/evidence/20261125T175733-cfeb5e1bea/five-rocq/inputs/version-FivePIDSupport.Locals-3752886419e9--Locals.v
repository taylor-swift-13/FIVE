From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From PprzTrigInitSupport Require Import Control.
From FivePIDSupport Require Import Contract Bits CallMemory Memory.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Record LocalContext(original:mem)(e:env)(m:mem)(bp bm byaw bo bd b:block)(p:ptrofs)(y:float32):Prop:={
 local_pid:e!Source._pid=Some(bp,pid_pointer_type);local_measured:e!Source._measured=Some(bm,tfloat);
 local_yaw:e!Source._isYawAngle=Some(byaw,tbool);local_output:e!Source._output=Some(bo,tfloat);local_delta:e!Source._delta=Some(bd,tfloat);
 local_pid_load:Mem.load Mptr m bp 0=Some(Vptr b p);local_measured_load:Mem.load Mfloat32 m bm 0=Some(Vsingle y);local_yaw_load:Mem.load Mbool m byaw 0=Some(Vint Int.zero);
 local_separated:env_separated e;local_free:LocalFreeable Execution.ge e m;local_fresh:FreshFrom e original;
 local_output_write:Mem.valid_access m Mfloat32 bo 0 Writable;local_delta_write:Mem.valid_access m Mfloat32 bd 0 Writable;
 local_bits:e!Source.___FLOAT_BITS=None;local_constrain:e!Source._constrain=None
}.
Definition local_vars:list(ident*type):=[(Source._pid,pid_pointer_type);(Source._measured,tfloat);(Source._isYawAngle,tbool);(Source._output,tfloat);(Source._delta,tfloat)].
Definition local_params:list(ident*type):=[(Source._pid,pid_pointer_type);(Source._measured,tfloat);(Source._isYawAngle,tbool)].
Lemma local_vars_nodup:NoDup(map fst local_vars).
Proof. unfold local_vars;cbn;repeat constructor;simpl;intuition discriminate. Qed.
Lemma pointer_access:forall m b,Mem.range_perm m b 0 8 Cur Freeable->Mem.valid_access m Mptr b 0 Writable.
Proof. intros;split;[intros z RANGE;eapply Mem.perm_implies;[apply H;exact RANGE|constructor]|change(8|0);exists 0;lia]. Qed.
Lemma bool_access:forall m b,Mem.range_perm m b 0 1 Cur Freeable->Mem.valid_access m Mbool b 0 Writable.
Proof. intros;split;[intros z RANGE;eapply Mem.perm_implies;[apply H;exact RANGE|constructor]|change(1|0);exists 0;lia]. Qed.
Theorem pid_locals_allocate:forall original b p y,exists e ma m bp bm byaw bo bd,
 Cexec.do_alloc_variables Execution.ge empty_env original local_vars=(e,ma)/\
 Cexec.sem_bind_parameters Execution.ge Control.quiet e ma local_params[Vptr b p;Vsingle y;Vint Int.zero]=Some m/\
 LocalContext original e m bp bm byaw bo bd b p y/\OldFrame original m.
Proof.
 intros original b p y;destruct(Cexec.do_alloc_variables Execution.ge empty_env original local_vars)as[e ma]eqn:AL.
 destruct(allocated_variable Execution.ge local_vars empty_env original Source._pid pid_pointer_type local_vars_nodup ltac:(unfold local_vars;simpl;auto 10))as[bp[V[FV[VALV PV]]]].
 destruct(allocated_variable Execution.ge local_vars empty_env original Source._measured tfloat local_vars_nodup ltac:(unfold local_vars;simpl;auto 10))as[bm[L[FL[VALL PL]]]].
 destruct(allocated_variable Execution.ge local_vars empty_env original Source._isYawAngle tbool local_vars_nodup ltac:(unfold local_vars;simpl;auto 10))as[byaw[H[FH[VALH PH]]]].
 destruct(allocated_variable Execution.ge local_vars empty_env original Source._output tfloat local_vars_nodup ltac:(unfold local_vars;simpl;auto 10))as[bo[O[FO[VALO PO]]]].
 destruct(allocated_variable Execution.ge local_vars empty_env original Source._delta tfloat local_vars_nodup ltac:(unfold local_vars;simpl;auto 10))as[bd[D[FD[VALD PD]]]].
 rewrite AL in V,L,H,O,D,PV,PL,PH,PO,PD;cbn[fst snd]in V,L,H,O,D,PV,PL,PH,PO,PD.

 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated Execution.ge local_vars empty_env original
 ltac:(intros id q ty E;rewrite PTree.gempty in E;discriminate)
 ltac:(intros id1 id2 q ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as S;rewrite AL in S;exact S. }
 assert(DVL:bp<>bm).
 { intro EQ;subst bm;assert(ID:Source._pid=Source._measured)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(DVH:bp<>byaw).
 { intro EQ;subst byaw;assert(ID:Source._pid=Source._isYawAngle)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(DLH:bm<>byaw).
 { intro EQ;subst byaw;assert(ID:Source._measured=Source._isYawAngle)by(eapply SEP;eauto);vm_compute in ID;discriminate. }

 assert(FREE:LocalFreeable Execution.ge e ma).
 { intros id q ty E;pose proof(Cexec.do_alloc_variables_sound Execution.ge local_vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin Execution.ge local_vars original e ma A id q ty E)as[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]];[| | | | |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite V in E;injection E as EB;subst q;exact PV.
 - injection EQ as EI ET;subst id ty;rewrite L in E;injection E as EB;subst q;exact PL.
 - injection EQ as EI ET;subst id ty;rewrite H in E;injection E as EB;subst q;exact PH.
 - injection EQ as EI ET;subst id ty;rewrite O in E;injection E as EB;subst q;exact PO.
 - injection EQ as EI ET;subst id ty;rewrite D in E;injection E as EB;subst q;exact PD.
 }
 assert(FRESH:FreshFrom e original).
 { intros q VB id ty E;pose proof(Cexec.do_alloc_variables_sound Execution.ge local_vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin Execution.ge local_vars original e ma A id q ty E)as[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]];[| | | | |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite V in E;injection E as EB;subst q;exact(FV VB).
 - injection EQ as EI ET;subst id ty;rewrite L in E;injection E as EB;subst q;exact(FL VB).
 - injection EQ as EI ET;subst id ty;rewrite H in E;injection E as EB;subst q;exact(FH VB).
 - injection EQ as EI ET;subst id ty;rewrite O in E;injection E as EB;subst q;exact (FO VB).
 - injection EQ as EI ET;subst id ty;rewrite D in E;injection E as EB;subst q;exact (FD VB).
 }

 assert(AV:Mem.valid_access ma Mptr bp 0 Writable)by(apply pointer_access;exact PV).
 destruct(Mem.valid_access_store ma Mptr bp 0(Vptr b p)AV)as[mv SV].
 assert(ALOC:Mem.valid_access mv Mfloat32 bm 0 Writable)by(eapply Mem.store_valid_access_1;[exact SV|apply access32;exact PL]).
 destruct(Mem.valid_access_store mv Mfloat32 bm 0(Vsingle y)ALOC)as[ml SL].
 assert(AH:Mem.valid_access ml Mbool byaw 0 Writable)by(eapply Mem.store_valid_access_1;[exact SL|];eapply Mem.store_valid_access_1;[exact SV|apply bool_access;exact PH]).
 destruct(Mem.valid_access_store ml Mbool byaw 0(Vint Int.zero)AH)as[m SH].
 assert(DV:Mem.load Mptr m bp 0=Some(Vptr b p)).
 { erewrite Mem.load_store_other by(exact SH||(left;exact DVH));erewrite Mem.load_store_other by(exact SL||(left;exact DVL));erewrite Mem.load_store_same by exact SV;reflexivity. }
 assert(DL:Mem.load Mfloat32 m bm 0=Some(Vsingle y)).
 { erewrite Mem.load_store_other by(exact SH||(left;exact DLH));erewrite Mem.load_store_same by exact SL;reflexivity. }
 assert(DH:Mem.load Mbool m byaw 0=Some(Vint Int.zero)).
 { erewrite Mem.load_store_same by exact SH;reflexivity. }
 assert(FINALFREE:LocalFreeable Execution.ge e m).
 { intros id q ty LOOK z RANGE;eapply Mem.perm_store_1;[exact SH|];eapply Mem.perm_store_1;[exact SL|];eapply Mem.perm_store_1;[exact SV|];apply(FREE id q ty LOOK);exact RANGE. }
 assert(WO:Mem.valid_access m Mfloat32 bo 0 Writable)by(apply access32;exact(FINALFREE Source._output bo tfloat O)).
 assert(WD:Mem.valid_access m Mfloat32 bd 0 Writable)by(apply access32;exact(FINALFREE Source._delta bd tfloat D)).
 assert(FRAME:OldFrame original m).
 { constructor.
 - intros ch q ofs VB.
   erewrite Mem.load_store_other by(exact SH||(left;intro EQ;subst q;exact(FH VB))).
   erewrite Mem.load_store_other by(exact SL||(left;intro EQ;subst q;exact(FL VB))).
   erewrite Mem.load_store_other by(exact SV||(left;intro EQ;subst q;exact(FV VB))).
   pose proof(allocation_load_frame Execution.ge local_vars empty_env original ch q ofs VB)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros q ofs n VB.
   erewrite Mem.loadbytes_store_other by(exact SH||(left;intro EQ;subst q;exact(FH VB))).
   erewrite Mem.loadbytes_store_other by(exact SL||(left;intro EQ;subst q;exact(FL VB))).
   erewrite Mem.loadbytes_store_other by(exact SV||(left;intro EQ;subst q;exact(FV VB))).
   pose proof(allocation_bytes_frame Execution.ge local_vars empty_env original q ofs n VB)as KEEP;rewrite AL in KEEP;exact KEEP.

 - intros ch q ofs perm VA;eapply Mem.store_valid_access_1;[exact SH|];eapply Mem.store_valid_access_1;[exact SL|];eapply Mem.store_valid_access_1;[exact SV|].
   pose proof(allocation_access Execution.ge local_vars empty_env original ch q ofs perm VA)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros q VB;eapply Mem.store_valid_block_1;[exact SH|];eapply Mem.store_valid_block_1;[exact SL|];eapply Mem.store_valid_block_1;[exact SV|].
   pose proof(allocation_valid_block Execution.ge local_vars empty_env original q VB)as KEEP;rewrite AL in KEEP;exact KEEP. }
 assert(MN:e!Source.___FLOAT_BITS=None).
 { pose proof(allocation_keeps_binding Execution.ge local_vars empty_env original Source.___FLOAT_BITS)as KEEP.
 assert(NOT:~In Source.___FLOAT_BITS(map fst local_vars))by(vm_compute;intros[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]];try discriminate;contradiction).
 specialize(KEEP NOT);rewrite AL in KEEP;cbn[fst]in KEEP;rewrite PTree.gempty in KEEP;exact KEEP. }
 assert(MX:e!Source._constrain=None).
 { pose proof(allocation_keeps_binding Execution.ge local_vars empty_env original Source._constrain)as KEEP.
 assert(NOT:~In Source._constrain(map fst local_vars))by(vm_compute;intros[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]];try discriminate;contradiction).
 specialize(KEEP NOT);rewrite AL in KEEP;cbn[fst]in KEEP;rewrite PTree.gempty in KEEP;exact KEEP. }
 assert(BIND:Cexec.sem_bind_parameters Execution.ge Control.quiet e ma local_params[Vptr b p;Vsingle y;Vint Int.zero]=Some m).
 { unfold local_params;cbn[Cexec.sem_bind_parameters].
 rewrite V,dec_eq_true;cbv[Cexec.do_assign_loc tfloat tbool pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(8<=18446744073709551616);lia);rewrite SV.
 rewrite L,dec_eq_true;cbv[Cexec.do_assign_loc tfloat tbool pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SL.
 rewrite H,dec_eq_true;cbv[Cexec.do_assign_loc tfloat tbool pid_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(1<=18446744073709551616);lia);rewrite SH.
 reflexivity. }
 exists e,ma,m,bp,bm,byaw,bo,bd;split;[reflexivity|split;[exact BIND|split;[constructor;assumption|exact FRAME]]].
Qed.

Print Assumptions pid_locals_allocate.

Lemma locals_after_old:forall original e m mf bp bm byaw bo bd b p y,
 LocalContext original e m bp bm byaw bo bd b p y->OldFrame m mf->LocalContext original e mf bp bm byaw bo bd b p y.
Proof.
 intros original e m mf bp bm byaw bo bd b p y C F;destruct C as[P M Y O D LP LM LY SEP FREE FRESH WO WD BITS CON];constructor;auto.
 - rewrite(old_load _ _ F Mptr bp 0(from_load_valid _ _ _ _ _ LP));assumption.
 - rewrite(old_load _ _ F Mfloat32 bm 0(from_load_valid _ _ _ _ _ LM));assumption.
 - rewrite(old_load _ _ F Mbool byaw 0(from_load_valid _ _ _ _ _ LY));assumption.
 - eapply freeable_after_frame;eauto.
 - eapply old_access;eauto.
 - eapply old_access;eauto.
Qed.
Lemma locals_after_store:forall original e m mf bp bm byaw bo bd b p y ch q ofs v,
 LocalContext original e m bp bm byaw bo bd b p y->Mem.store ch m q ofs v=Some mf->
 q<>bp->q<>bm->q<>byaw->LocalContext original e mf bp bm byaw bo bd b p y.
Proof.
 intros original e m mf bp bm byaw bo bd b p y ch q ofs v C ST NP NM NY;
 destruct C as[P M Y O D LP LM LY SEP FREE FRESH WO WD BITS CON];constructor;auto.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LP.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LM.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LY.
 - intros id bb ty LOOK z R;eapply Mem.perm_store_1;[exact ST|apply(FREE id bb ty LOOK);exact R].
 - eapply Mem.store_valid_access_1;eauto.
 - eapply Mem.store_valid_access_1;eauto.
Qed.
Lemma env_blocks_distinct:forall e id1 id2 b1 b2 ty1 ty2,
 env_separated e->e!id1=Some(b1,ty1)->e!id2=Some(b2,ty2)->id1<>id2->b1<>b2.
Proof. intros e id1 id2 b1 b2 ty1 ty2 SEP L1 L2 NE EQ;subst b2;apply NE;eapply SEP;eauto. Qed.
Lemma fresh_object_distinct:forall original e m bp bm byaw bo bd b p y bb,
 LocalContext original e m bp bm byaw bo bd b p y->Mem.valid_block original bb->
 bb<>bp/\bb<>bm/\bb<>byaw/\bb<>bo/\bb<>bd.
Proof.
 intros original e m bp bm byaw bo bd b p y bb C VB;destruct C as[P M Y O D LP LM LY SEP FREE FRESH WO WD BITS CON].
 repeat split;intro EQ;subst bb;eapply FRESH;eauto.
Qed.
Lemma pid_after_old:forall m mf b p s,PidMemory m b p s->OldFrame m mf->PidMemory mf b p s.
Proof.
 intros m mf b p s MEM F;constructor.
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;rewrite(old_load _ _ F Mfloat32 b(base p+float_offset j)(pid_valid _ _ _ _ MEM));apply pid_load;assumption.
 - intros j J;eapply old_access;[exact F|eapply pid_write;eauto].
 - rewrite(old_load _ _ F Mbool b(base p+92)(pid_valid _ _ _ _ MEM));exact(pid_enable _ _ _ _ MEM).
 - eapply old_access;[exact F|eapply pid_enable_write;exact MEM].
Qed.
Lemma pid_after_other_store:forall m mf b p s ch q ofs v,
 PidMemory m b p s->q<>b->Mem.store ch m q ofs v=Some mf->PidMemory mf b p s.
Proof.
 intros m mf b p s ch q ofs v MEM NE ST;constructor.
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;erewrite Mem.load_store_other by(exact ST||(left;congruence));eapply pid_load;eauto.
 - intros j J;eapply Mem.store_valid_access_1;[exact ST|eapply pid_write;eauto].
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));eapply pid_enable;exact MEM.
 - eapply Mem.store_valid_access_1;[exact ST|eapply pid_enable_write;exact MEM].
Qed.
Lemma frame_fresh_store:forall original m mf b p offsets ch q ofs v,
 Frame original m b p offsets->~Mem.valid_block original q->Mem.store ch m q ofs v=Some mf->Frame original mf b p offsets.
Proof.
 intros original m mf b p offsets ch q ofs v F FRESH ST bb z VB OUT.
 erewrite Mem.loadbytes_store_other by(exact ST||(left;intro EQ;subst bb;contradiction));apply F;assumption.
Qed.
Print Assumptions locals_after_store.
Print Assumptions pid_after_old.
