From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval Total.
From PprzTrigInitSupport Require Import Control.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeGetter.
From StabWarmSupport Require Import WarmGetter CallPrefix.
Import ListNotations.
Open Scope Z_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

Theorem state_getter_total_cont : forall Q k m sb,
 Genv.find_symbol E.ge S._state=Some sb ->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2)) ->
 (forall mf,Mem.unchanged_on(getter_old_blocks m)m mf ->
 total E.ge Q(Returnstate(Vptr sb(Ptrofs.repr 456))(call_cont k)mf)) ->
 total E.ge Q(Callstate(Internal S.f_stateGetNedToBodyEulers_i)[]k m).
Proof.
 intros Q k m sb SYMBOL STATUS END.
 destruct actual_orientation_target as(bori&ORISYM&ORIDEF).
 eapply internal_function_total with(e:=empty_env)(m1:=m)(m2:=m).
 - constructor.
 - reflexivity.
 - reflexivity.
 - rewrite state_getter_shape;apply return_start_total.
   eapply pure_call_prefix_total with(fd:=Internal S.f_orientationGetEulers_i)(vs:=[Vptr sb(Ptrofs.repr 436)])(ty:=tptr euler_type).
   + exists state_rf,(Econs state_arg Enil),(Vptr bori Ptrofs.zero),(Econs(Eval(Vptr sb(Ptrofs.repr 436))(tptr ori_type))Enil).
     split;[reflexivity|]. split;[reflexivity|]. split;[reflexivity|].
     split;[apply state_rf_value;exact ORISYM|].
     split;[cbn[pure_args];rewrite(state_arg_value _ _ SYMBOL);reflexivity|].
     eapply red_call with(tyargs:=[tptr ori_type])(tyres:=tptr euler_type)(cconv:=cc_default);[exact ORIDEF| |reflexivity|reflexivity].
     econstructor;[reflexivity|constructor].
   + eapply orientation_getter_total_cont;[exact STATUS|].
     intros mf FRAME;cbn[call_cont]. apply return_to_caller_total.
     eapply return_value_total with(res:=Vptr sb(Ptrofs.repr 456))(mf:=mf).
     * reflexivity.
     * reflexivity.
     * apply END;exact FRAME.
Qed.
Print Assumptions state_getter_total_cont.
