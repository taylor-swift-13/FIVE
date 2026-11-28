From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From PprzTrigInitSupport Require Import Control.
From FivePIDSupport Require Import Contract Bits CallMemory Locals.
From FiveLPSupport Require Import Contract Memory.
From FiveCrazyflieLPF2P Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Record LPLocals(original:mem)(e:env)(m:mem)(bp bx bd bo b:block)(p:ptrofs)(x:float32):Prop:={
 lc_p:e!FiveCrazyflieLPF2P.Source._lpfData=Some(bp,lp_pointer_type);lc_x:e!FiveCrazyflieLPF2P.Source._sample=Some(bx,tfloat);
 lc_d:e!FiveCrazyflieLPF2P.Source._delay_element_0=Some(bd,tfloat);lc_o:e!FiveCrazyflieLPF2P.Source._output=Some(bo,tfloat);
 lc_load_p:Mem.load Mptr m bp 0=Some(Vptr b p);lc_load_x:Mem.load Mfloat32 m bx 0=Some(Vsingle x);
 lc_separated:env_separated e;lc_free:LocalFreeable FiveCrazyflieLPF2P.Execution.ge e m;lc_fresh:FreshFrom e original;
 lc_write_d:Mem.valid_access m Mfloat32 bd 0 Writable;lc_write_o:Mem.valid_access m Mfloat32 bo 0 Writable;
 lc_bits:e!FiveCrazyflieLPF2P.Source.___FLOAT_BITS=None
}.
Definition lp_vars:list(ident*type):=[(FiveCrazyflieLPF2P.Source._lpfData,lp_pointer_type);(FiveCrazyflieLPF2P.Source._sample,tfloat);(FiveCrazyflieLPF2P.Source._delay_element_0,tfloat);(FiveCrazyflieLPF2P.Source._output,tfloat)].
Definition lp_params:list(ident*type):=[(FiveCrazyflieLPF2P.Source._lpfData,lp_pointer_type);(FiveCrazyflieLPF2P.Source._sample,tfloat)].
Lemma lp_vars_nodup:NoDup(map fst lp_vars).
Proof. unfold lp_vars;cbn;repeat constructor;simpl;intuition discriminate. Qed.
Theorem lp_locals_allocate:forall original b p x,exists e ma m bp bx bd bo,
 Cexec.do_alloc_variables FiveCrazyflieLPF2P.Execution.ge empty_env original lp_vars=(e,ma)/\
 Cexec.sem_bind_parameters FiveCrazyflieLPF2P.Execution.ge Control.quiet e ma lp_params[Vptr b p;Vsingle x]=Some m/\
 LPLocals original e m bp bx bd bo b p x/\OldFrame original m.
Proof.
 intros original b p x;destruct(Cexec.do_alloc_variables FiveCrazyflieLPF2P.Execution.ge empty_env original lp_vars)as[e ma]eqn:AL.
 destruct(allocated_variable FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original FiveCrazyflieLPF2P.Source._lpfData lp_pointer_type lp_vars_nodup ltac:(unfold lp_vars;simpl;auto 10))as[bp[P[FP[VP PP]]]].
 destruct(allocated_variable FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original FiveCrazyflieLPF2P.Source._sample tfloat lp_vars_nodup ltac:(unfold lp_vars;simpl;auto 10))as[bx[X[FX[VX PX]]]].
 destruct(allocated_variable FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original FiveCrazyflieLPF2P.Source._delay_element_0 tfloat lp_vars_nodup ltac:(unfold lp_vars;simpl;auto 10))as[bd[D[FD[VD PD]]]].
 destruct(allocated_variable FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original FiveCrazyflieLPF2P.Source._output tfloat lp_vars_nodup ltac:(unfold lp_vars;simpl;auto 10))as[bo[O[FO[VO PO]]]].
 rewrite AL in P,X,D,O,PP,PX,PD,PO;cbn[fst snd]in P,X,D,O,PP,PX,PD,PO.
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original
 ltac:(intros id q ty E;rewrite PTree.gempty in E;discriminate)
 ltac:(intros id1 id2 q ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as S;rewrite AL in S;exact S. }
 assert(NPX:bp<>bx).
 { intro EQ;subst bx;assert(ID:FiveCrazyflieLPF2P.Source._lpfData=FiveCrazyflieLPF2P.Source._sample)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(FREE:LocalFreeable FiveCrazyflieLPF2P.Execution.ge e ma).
 { intros id q ty E;pose proof(Cexec.do_alloc_variables_sound FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin FiveCrazyflieLPF2P.Execution.ge lp_vars original e ma A id q ty E)as[EQ|[EQ|[EQ|[EQ|BAD]]]];[| | | |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite P in E;injection E as EB;subst q;exact PP.
 - injection EQ as EI ET;subst id ty;rewrite X in E;injection E as EB;subst q;exact PX.
 - injection EQ as EI ET;subst id ty;rewrite D in E;injection E as EB;subst q;exact PD.
 - injection EQ as EI ET;subst id ty;rewrite O in E;injection E as EB;subst q;exact PO. }
 assert(FRESH:FreshFrom e original).
 { intros q VB id ty E;pose proof(Cexec.do_alloc_variables_sound FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin FiveCrazyflieLPF2P.Execution.ge lp_vars original e ma A id q ty E)as[EQ|[EQ|[EQ|[EQ|BAD]]]];[| | | |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite P in E;injection E as EB;subst q;exact(FP VB).
 - injection EQ as EI ET;subst id ty;rewrite X in E;injection E as EB;subst q;exact(FX VB).
 - injection EQ as EI ET;subst id ty;rewrite D in E;injection E as EB;subst q;exact(FD VB).
 - injection EQ as EI ET;subst id ty;rewrite O in E;injection E as EB;subst q;exact(FO VB). }
 assert(AP:Mem.valid_access ma Mptr bp 0 Writable)by(apply pointer_access;exact PP).
 destruct(Mem.valid_access_store ma Mptr bp 0(Vptr b p)AP)as[mp SP].
 assert(AX:Mem.valid_access mp Mfloat32 bx 0 Writable)by(eapply Mem.store_valid_access_1;[exact SP|apply access32;exact PX]).
 destruct(Mem.valid_access_store mp Mfloat32 bx 0(Vsingle x)AX)as[m SX].
 assert(LP:Mem.load Mptr m bp 0=Some(Vptr b p)).
 { erewrite Mem.load_store_other by(exact SX||(left;exact NPX));erewrite Mem.load_store_same by exact SP;reflexivity. }
 assert(LX:Mem.load Mfloat32 m bx 0=Some(Vsingle x))by(erewrite Mem.load_store_same by exact SX;reflexivity).
 assert(FINALFREE:LocalFreeable FiveCrazyflieLPF2P.Execution.ge e m).
 { intros id q ty LOOK z RANGE;eapply Mem.perm_store_1;[exact SX|];eapply Mem.perm_store_1;[exact SP|];apply(FREE id q ty LOOK);exact RANGE. }
 assert(WD:Mem.valid_access m Mfloat32 bd 0 Writable)by(apply access32;exact(FINALFREE FiveCrazyflieLPF2P.Source._delay_element_0 bd tfloat D)).
 assert(WO:Mem.valid_access m Mfloat32 bo 0 Writable)by(apply access32;exact(FINALFREE FiveCrazyflieLPF2P.Source._output bo tfloat O)).
 assert(FRAME:OldFrame original m).
 { constructor.
 - intros ch q ofs VB;erewrite Mem.load_store_other by(exact SX||(left;intro EQ;subst q;exact(FX VB)));erewrite Mem.load_store_other by(exact SP||(left;intro EQ;subst q;exact(FP VB))).
   pose proof(allocation_load_frame FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original ch q ofs VB)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros q ofs n VB;erewrite Mem.loadbytes_store_other by(exact SX||(left;intro EQ;subst q;exact(FX VB)));erewrite Mem.loadbytes_store_other by(exact SP||(left;intro EQ;subst q;exact(FP VB))).
   pose proof(allocation_bytes_frame FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original q ofs n VB)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros ch q ofs perm VA;eapply Mem.store_valid_access_1;[exact SX|];eapply Mem.store_valid_access_1;[exact SP|];pose proof(allocation_access FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original ch q ofs perm VA)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros q VB;eapply Mem.store_valid_block_1;[exact SX|];eapply Mem.store_valid_block_1;[exact SP|];pose proof(allocation_valid_block FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original q VB)as KEEP;rewrite AL in KEEP;exact KEEP. }
 assert(BITS:e!FiveCrazyflieLPF2P.Source.___FLOAT_BITS=None).
 { pose proof(allocation_keeps_binding FiveCrazyflieLPF2P.Execution.ge lp_vars empty_env original FiveCrazyflieLPF2P.Source.___FLOAT_BITS)as KEEP.
 assert(NOT:~In FiveCrazyflieLPF2P.Source.___FLOAT_BITS(map fst lp_vars))by(vm_compute;intros[EQ|[EQ|[EQ|[EQ|BAD]]]];try discriminate;contradiction).
 specialize(KEEP NOT);rewrite AL in KEEP;cbn[fst]in KEEP;rewrite PTree.gempty in KEEP;exact KEEP. }
 assert(BIND:Cexec.sem_bind_parameters FiveCrazyflieLPF2P.Execution.ge Control.quiet e ma lp_params[Vptr b p;Vsingle x]=Some m).
 { unfold lp_params;cbn[Cexec.sem_bind_parameters].
 rewrite P,dec_eq_true;cbv[Cexec.do_assign_loc tfloat lp_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(8<=18446744073709551616);lia);rewrite SP.
 rewrite X,dec_eq_true;cbv[Cexec.do_assign_loc tfloat lp_pointer_type tptr noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SX;reflexivity. }
 exists e,ma,m,bp,bx,bd,bo;split;[reflexivity|split;[exact BIND|split;[constructor;assumption|exact FRAME]]].
Qed.
Lemma lp_locals_after_old:forall original e m mf bp bx bd bo b p x,
 LPLocals original e m bp bx bd bo b p x->OldFrame m mf->LPLocals original e mf bp bx bd bo b p x.
Proof.
 intros original e m mf bp bx bd bo b p x C F;destruct C as[P X D O LP LX SEP FREE FRESH WD WO BITS];constructor;auto.
 - rewrite(old_load _ _ F Mptr bp 0(from_load_valid _ _ _ _ _ LP));assumption.
 - rewrite(old_load _ _ F Mfloat32 bx 0(from_load_valid _ _ _ _ _ LX));assumption.
 - eapply freeable_after_frame;eauto.
 - eapply old_access;eauto.
 - eapply old_access;eauto.
Qed.
Lemma lp_locals_after_store:forall original e m mf bp bx bd bo b p x ch q ofs v,
 LPLocals original e m bp bx bd bo b p x->Mem.store ch m q ofs v=Some mf->q<>bp->q<>bx->LPLocals original e mf bp bx bd bo b p x.
Proof.
 intros original e m mf bp bx bd bo b p x ch q ofs v C ST NP NX;destruct C as[P X D O LP LX SEP FREE FRESH WD WO BITS];constructor;auto.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LP.
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));exact LX.
 - intros id bb ty LOOK z R;eapply Mem.perm_store_1;[exact ST|apply(FREE id bb ty LOOK);exact R].
 - eapply Mem.store_valid_access_1;eauto.
 - eapply Mem.store_valid_access_1;eauto.
Qed.
Lemma lp_fresh_distinct:forall original e m bp bx bd bo b p x bb,
 LPLocals original e m bp bx bd bo b p x->Mem.valid_block original bb->bb<>bp/\bb<>bx/\bb<>bd/\bb<>bo.
Proof. intros original e m bp bx bd bo b p x bb C VB;destruct C as[P X D O LP LX SEP FREE FRESH WD WO BITS];repeat split;intro EQ;subst bb;eapply FRESH;eauto. Qed.
