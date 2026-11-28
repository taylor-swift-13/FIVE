From Stdlib Require Import List ZArith Lia String.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeGetter.
Import ListNotations.
Open Scope Z_scope.
Local Transparent Archi.ptr64.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

Theorem orientation_getter_total_cont : forall Q k m sb,
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 (forall mf,Mem.unchanged_on(getter_old_blocks m)m mf ->
 total E.ge Q(Returnstate(Vptr sb(Ptrofs.repr 456))(call_cont k)mf)) ->
 total E.ge Q(Callstate(Internal S.f_orientationGetEulers_i)[Vptr sb(Ptrofs.repr 436)]k m).
Proof.
 intros Q k m sb STATUS END.
 assert(SVALID:Mem.valid_block m sb)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact STATUS|constructor]).
 destruct(Mem.alloc m 0 8)as[m1 local]eqn:ALLOC.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;exact ALLOC).
 assert(NE:sb<>local)by(congruence).
 assert(VAF:Mem.valid_access m1 Mint64 local 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn;lia|exists 0;reflexivity]. }
 assert(VAW:Mem.valid_access m1 Mint64 local 0 Writable)by(eapply Mem.valid_access_freeable_any;exact VAF).
 destruct(Mem.valid_access_store _ _ _ _(Vptr sb(Ptrofs.repr 436))VAW)as[m2 STORE].
 assert(LOAD:Mem.load Mint64 m2 local 0=Some(Vptr sb(Ptrofs.repr 436)))by exact(Mem.load_store_same _ _ _ _ _ _ STORE).
 assert(STATUS2:Mem.load Mint8unsigned m2 sb 436=Some(Vint(Int.repr 2))).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint8unsigned sb 436)by auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint8unsigned sb 436)by exact SVALID;exact STATUS. }
 assert(PERM:Mem.range_perm m2 local 0 8 Cur Freeable).
 { intros ofs RANGE;eapply Mem.perm_store_1;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. }
 destruct(Mem.range_perm_free _ _ _ _ PERM)as[mf FREE].
 assert(FL:Mem.free_list m2(blocks_of_env E.ge(ori_env local))=Some mf).
 { change(Mem.free_list m2[(local,0,8)]=Some mf);cbn[Mem.free_list];rewrite FREE;reflexivity. }
 eapply internal_function_total with(e:=ori_env local)(m1:=m1)(m2:=m2).
 - cbn[fn_params fn_vars var_names];repeat constructor;cbn;auto.
 - change(Cexec.do_alloc_variables E.ge empty_env m[(S._orientation,tptr ori_type)]=(ori_env local,m1)).
   cbn[Cexec.do_alloc_variables].
   change(match Mem.alloc m 0 8 with |(mm,b)=>(PTree.set S._orientation(b,tptr ori_type)empty_env,mm)end=(ori_env local,m1)).
   rewrite ALLOC;reflexivity.
 - change(Cexec.sem_bind_parameters E.ge Control.quiet(ori_env local)m1[(S._orientation,tptr ori_type)][Vptr sb(Ptrofs.repr 436)]=Some m2).
   cbn[Cexec.sem_bind_parameters]. unfold ori_env at 1;rewrite PTree.gss.
   cbn[sem_cast classify_cast Cexec.do_assign_loc access_mode type_is_volatile attr_of_type attr_volatile tptr noattr Mptr Archi.ptr64 Mem.storev].
   rewrite Ptrofs.unsigned_zero,STORE;reflexivity.
 - rewrite orientation_body_shape;apply sequence_total.
   eapply if_pure_total with(v:=Vint Int.zero)(choice:=false).
   + reflexivity.
   + exact(ori_guard_warm _ _ _ LOAD STATUS2).
   + reflexivity.
   + apply skip_sequence_total.
     eapply return_pure_total with(v:=Vptr sb(Ptrofs.repr 456))(res:=Vptr sb(Ptrofs.repr 456))(mf:=mf).
     * reflexivity.
     * exact(ori_return_value _ _ _ LOAD).
     * reflexivity.
     * exact FL.
     * apply END.
       eapply Mem.unchanged_on_trans with(m2:=m1);[eapply Mem.alloc_unchanged_on;exact ALLOC|].
       eapply Mem.unchanged_on_trans with(m2:=m2).
       -- eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
       -- eapply Mem.free_unchanged_on;[exact FREE|intros;exact FRESH].
Qed.
Print Assumptions orientation_getter_total_cont.
