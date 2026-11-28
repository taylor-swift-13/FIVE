From Stdlib Require Import List ZArith Lia Bool String FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Determinism Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter AttitudeRotate AttitudeEntry.
From StabWarmSupport Require Import WarmMemory WarmFrame WarmGetter WarmState WarmCosPreparation RotationCalls RotationTotal EntryControl EntryTotal CallPrefix CallComma.
Import ListNotations.
Open Scope Z_scope.
Local Open Scope string_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.

From StabCbmcAttempt001 Require Import SourceControlFoundation.
From compcert Require Import Floats.
Lemma cos_call_preparation_total : forall (ge:Csem.genv) Q f, forall {CF:WarmFunction f}, forall k local m bsin,
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 Mem.load Mint32 m local 0=Some(Vint Int.zero) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_sin)[Vint(Int.repr 6433)]
  (Kcall f (angle_env local)(fun x=>x)tint k)m) ->
 total ge Q(ExprState f(Ecall cos_rf(Econs cos_arg Enil)tint)k(angle_env local)m).
Proof.
 intros ge Q f CF k local m bsin SYM FUN LOAD END.
 assert(EF:(angle_env local)!S._pprz_itrig_sin=None).
 { unfold angle_env;rewrite PTree.gso by(vm_compute;discriminate);apply PTree.gempty. }
 assert(EA:(angle_env local)!PprzTrigPlain.Source._angle=Some(local,tint))by(apply PTree.gss).
 assert(ARG:Cexec.do_deref_loc ge Control.quiet tint m local Ptrofs.zero Full=Some(Control.quiet,E0,Vint Int.zero)).
 { cbn[Cexec.do_deref_loc tint type_is_volatile noattr access_mode].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=Ptrofs.modulus);vm_compute;discriminate).
   rewrite LOAD;reflexivity. }
 assert(FADDR:Cexec.do_deref_loc ge Control.quiet(Tfunction[tint]tint cc_default)m bsin Ptrofs.zero Full=
   Some(Control.quiet,E0,Vptr bsin Ptrofs.zero))by reflexivity.
 assert(TY:type_of_fundef(Internal S.f_pprz_itrig_sin)=Tfunction[tint]tint cc_default)by reflexivity.
 assert(CAST:sem_cast(Vint(Int.repr 6433))tint tint m=Some(Vint(Int.repr 6433)))by reflexivity.
 assert(SH:sem_binary_operation ge Oshl(Vint(Int.repr 1))tint(Vint(Int.repr 12))tint m=Some(Vint(Int.repr 4096)))by reflexivity.
 assert(MU:sem_binary_operation ge Omul(Vfloat(Float.of_bits(Int64.repr 4609753056924675352)))tdouble(Vint(Int.repr 4096))tint m=
  Some(Vfloat(Float.mul(Float.of_bits(Int64.repr 4609753056924675352))(Float.of_int(Int.repr 4096)))))by reflexivity.
 assert(CA:sem_cast(Vfloat(Float.mul(Float.of_bits(Int64.repr 4609753056924675352))(Float.of_int(Int.repr 4096))))tdouble tint m=Some(Vint(Int.repr 6433)))by(vm_compute;reflexivity).
 assert(ADD:sem_binary_operation ge Oadd(Vint Int.zero)tint(Vint(Int.repr 6433))tint m=Some(Vint(Int.repr 6433)))by reflexivity.
 cbv beta iota zeta delta[cos_rf cos_arg read_angle halfpi_expr fold_stmt rest body fun_sin PprzTrigPlain.Source.f_pprz_itrig_sin fn_body].
 let rec dag := first[exact END|
   eapply quiet_successors_total with(CF:=CF);
   [reflexivity|
    repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
     Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
     Cexec.sem_cast_arguments classify_fun typeof];
     cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app];
     rewrite ?EF,?EA,?SYM,?ARG,?FADDR,?FUN,?TY,?CAST,?SH,?MU,?CA,?ADD,?dec_eq_true));
     repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
    intros rule trace next IN;
    repeat(progress(cbn[Cexec.do_step Cexec.step_expr Cexec.step_exprlist Cexec.is_val Cexec.is_loc
     Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
     Cexec.sem_cast_arguments classify_fun typeof]in IN;
     cbv beta iota zeta delta[Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret List.map List.app]in IN;
     rewrite ?EF,?EA,?SYM,?ARG,?FADDR,?FUN,?TY,?CAST,?SH,?MU,?CA,?ADD,?dec_eq_true in IN));
    cbn in IN;repeat match goal with H:_ \/ _|-_=>destruct H end;
    try contradiction;match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;
    dag]]
 in dag.
Qed.
