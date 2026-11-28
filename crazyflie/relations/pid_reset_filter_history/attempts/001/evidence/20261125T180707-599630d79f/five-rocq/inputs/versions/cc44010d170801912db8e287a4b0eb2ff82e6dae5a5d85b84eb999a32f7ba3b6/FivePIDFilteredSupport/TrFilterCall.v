From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation.
From FivePIDSupport Require Import Contract Bits CallMemory Memory Locals.
From FiveLPSupport Require Import Contract.
From FivePIDRecheckSupport Require Import MathGuards.
From FivePIDFilteredSupport Require Import Contract Memory Body FilterCall LPChain LPTrChain Tracked PidControl PidTrAssign PidTrBody.
Import ListNotations.
Module E:=FiveCrazyfliePID.Execution.
Module S:=FiveCrazyfliePID.Source.
Import FivePIDFilteredSupport.Contract FivePIDFilteredSupport.Memory.
Theorem filter_assignment_total:forall original e m bp bm byaw bo bd b p y s out d a x Q k,forall{CODE:PidControl.AllowedStatement(Sdo(Eassign(pid_field 4%nat)(filter_call a)tfloat))},
 Body.Live original e m bp bm byaw bo bd b p y s out d->simple a=true->typeof a=tfloat->PureDenotation.pure_rval E.ge e m a=Some(Vsingle x)->fp_math_guarded E.ge e m a->LPDomain(filter_view s)x->
 (forall mf,Body.Live original e mf bp bm byaw bo bd b p y(put(after_filter s x)4%nat(lp_output(filter_view s)x))out d->FivePIDFilteredSupport.Tracked.total E.ge Q(State S.f_pidUpdate Sskip k e mf))->
 FivePIDFilteredSupport.Tracked.total E.ge Q(State S.f_pidUpdate(Sdo(Eassign(pid_field 4%nat)(filter_call a)tfloat))k e m).
Proof.
 intros original e m bp bm byaw bo bd b p y s out d a x Q k CODE C SIMPLE TYPE VALUE MATH DOM END.
 pose proof(Body.live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as LOC;pose proof(Body.live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)as MEM.
 pose proof(local_pid _ _ _ _ _ _ _ _ _ _ _ LOC)as LOOK;pose proof(local_pid_load _ _ _ _ _ _ _ _ _ _ _ LOC)as PD.
 destruct(fresh_object_distinct _ _ _ _ _ _ _ _ _ _ _ _ LOC(Body.live_origin _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))as[NP REST].
 eapply PidControl.do_total;[exact CODE|];eapply PidTrAssign.assignment_call_prefix_total_effect with(Slot:=field_slot bp b p 4%nat)(b:=b)(p:=Ptrofs.add p(Ptrofs.repr 16))
 (fd:=Internal S.f_lpf2pApply)(args:=[Vptr b(lp_pos p);Vsingle x])(res:=lp_output(filter_view s)x)
 (Effect:=fun mf=>LPChain.LPStrongPost m b(lp_pos p)(filter_view s)x(Vsingle(lp_output(filter_view s)x))mf).
 - eapply field_slot_data;[exact LOOK|exact PD|lia].
 - intros;eapply field_slot_lred;eauto;lia.
 - intros;eapply field_slot_rred;eauto;lia.
 - intros lhs mf SLOT POST;destruct POST as[V[LP[F[VB[ACC KEEP]]]]].
   assert(PD':Mem.load Mptr mf bp 0=Some(Vptr b p))by(rewrite KEEP;[exact PD|exact(from_load_valid _ _ _ _ _ PD)|left;congruence]).
   destruct(field_slot_data e mf bp b p 4%nat LOOK PD' ltac:(lia)lhs SLOT)as[SI[TY DEN]];apply DEN;apply old_frame_refl.
 - intros lhs SLOT mf POST;eapply PidTrBody.field_slot_math;exact SLOT.
 - exists(pid_field 4%nat),(filter_call a);split;[reflexivity|split;[exists PtrName;reflexivity|]].
   eapply filter_pure_call;[exact(Body.live_filter _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)|exact LOOK|exact PD|exact SIMPLE|exact TYPE|exact VALUE].
 - cbn[fp_math_guarded filter_call];split;[apply PidTrBody.field_math|];split;[unfold filter_function;PidControl.trivial_math|];split;[unfold filter_address,pid_object,pid_pointer;PidControl.trivial_math|exact(conj MATH I)].
 - exact(Memory.pid_field_end _ _ _ _ 4%nat MEM ltac:(lia)).
 - intros base BASE CONT;eapply LPTrChain.lp_tracked_cont;[apply pid_lp_memory;exact MEM|exact DOM|exact BASE|].
   intros v mf POST;pose proof(proj1 POST)as V;subst v;apply CONT;exact POST.
 - intros mf POST;pose proof(live_after_filter _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ C POST)as CURRENT.
   destruct(Body.live_object_store _ _ _ _ _ _ _ _ _ _ _ _ _ _ 4%nat(lp_output(filter_view s)x)CURRENT ltac:(lia)ltac:(vm_compute;auto 20))as[ms[STORE NEW]].
   exists ms;split;[|apply END;exact NEW].
   pose proof(Memory.pid_field_pointer _ _ _ _ 4%nat(Body.live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ CURRENT)ltac:(lia))as POS;change(Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr 16))=base p+16)in POS;rewrite POS;exact STORE.
Qed.
