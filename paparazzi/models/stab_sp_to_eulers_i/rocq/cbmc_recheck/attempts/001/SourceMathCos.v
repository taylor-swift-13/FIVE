From Stdlib Require Import List ZArith Lia Bool String FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Floats Values Memory Memdata Events Globalenvs Determinism Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry BranchPure.
From PprzTrigInitSupport Require Import Control SideEffects.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter AttitudeRotate AttitudeEntry.
From StabWarmSupport Require Import WarmMemory WarmFrame RotationCalls RotationTotal EntryControl EntryTotal CallPrefix CallComma.
From StabCbmcAttempt001 Require Import SourceControlFoundation SourceRotationMath SourceMathFoundation.
Import ListNotations.
Open Scope Z_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.
Lemma cos_call_preparation_total : forall(ge:Csem.genv) Q f,forall{CF:WarmFunction f},forall k local m bsin,
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 Mem.load Mint32 m local 0=Some(Vint Int.zero) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_sin)[Vint(Int.repr 6433)](Kcall f(angle_env local)(fun x=>x)tint k)m) ->
 total ge Q(ExprState f(Ecall cos_rf(Econs cos_arg Enil)tint)k(angle_env local)m).
Proof.
 intros ge Q f CF k local m bsin SYM FUN LOAD END.
 eapply pure_call_prefix_total with(fd:=Internal S.f_pprz_itrig_sin)(vs:=[Vint(Int.repr 6433)])(ty:=tint);control_auto.
 - exists cos_rf,(Econs cos_arg Enil),(Vptr bsin Ptrofs.zero),(Econs(Eval(Vint(Int.repr 6433))tint)Enil).
   split;[reflexivity|]. split;[reflexivity|]. split;[reflexivity|].
   split;[apply cos_rf_value;exact SYM|].
   split;[cbn[pure_args];rewrite(cos_arg_zero _ _ _ LOAD);reflexivity|].
   eapply red_call with(tyargs:=[tint])(tyres:=tint)(cconv:=cc_default);[exact FUN| |reflexivity|reflexivity].
   econstructor;[reflexivity|constructor].
 - apply full_cos_preparation_math;exact LOAD.
 - exact END.
Qed.

Theorem cos_zero_total_cont : forall (ge:Csem.genv) Q k m table bsin lookup,
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf ->
   total ge Q(Returnstate(Vint(lookup 6433))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_cos)[Vint Int.zero]k m).
Proof.
 intros ge Q k m table bsin lookup TABLESYM SINSYM SINDEF TABLE END. all: control_auto.
 destruct(Mem.alloc m 0 4)as[m1 local]eqn:ALLOC. all: control_auto.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;control_auto;exact ALLOC). all: control_auto.
 assert(TVALID:Mem.valid_block m table). all: control_auto.
 { eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;
   [eapply Mem.load_valid_access;control_auto;apply(TABLE 0);control_auto;lia|constructor]. all: control_auto. }
 assert(NE:table<>local)by(congruence). all: control_auto.
 assert(VAF:Mem.valid_access m1 Mint32 local 0 Freeable). all: control_auto.
 { eapply Mem.valid_access_alloc_same;control_auto;[exact ALLOC|lia|cbn;control_auto;lia|exists 0;control_auto;reflexivity]. all: control_auto. }
 assert(VAW:Mem.valid_access m1 Mint32 local 0 Writable)by(eapply Mem.valid_access_freeable_any;control_auto;exact VAF). all: control_auto.
 destruct(Mem.valid_access_store _ _ _ _(Vint Int.zero)VAW)as[m2 STORE]. all: control_auto.
 assert(LOAD:Mem.load Mint32 m2 local 0=Some(Vint Int.zero))by exact(Mem.load_store_same _ _ _ _ _ _ STORE). all: control_auto.
 assert(LOCAL:Mem.valid_block m2 local). all: control_auto.
 { eapply Mem.valid_access_valid_block;control_auto;eapply Mem.valid_access_implies;control_auto;[eapply Mem.load_valid_access;control_auto;exact LOAD|constructor]. all: control_auto. }
 assert(PERM:Mem.range_perm m2 local 0 4 Cur Freeable). all: control_auto.
 { intros ofs RANGE;control_auto;eapply Mem.perm_store_1;control_auto;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. all: control_auto. }
 assert(TABLE2:forall n,0<=n<6434 ->Mem.load Mint16signed m2 table(2*n)=Some(Vint(lookup n))). all: control_auto.
 { intros n NB;control_auto;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto. all: control_auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID;control_auto;apply TABLE;control_auto;exact NB. all: control_auto. }
 eapply internal_function_total with(e:=angle_env local)(m1:=m1)(m2:=m2). all: control_auto.
 - cbn[S.f_pprz_itrig_cos fn_params fn_vars var_names];control_auto;repeat constructor;control_auto;cbn;control_auto;auto. all: control_auto.
 - change(Cexec.do_alloc_variables ge empty_env m[(S._angle,tint)]=(angle_env local,m1)). all: control_auto.
   cbn[Cexec.do_alloc_variables]. all: control_auto.
   change(match Mem.alloc m 0 4 with |(mm,bb)=>(PTree.set S._angle(bb,tint)empty_env,mm)end=(angle_env local,m1)). all: control_auto.
   rewrite ALLOC;control_auto;reflexivity. all: control_auto.
 - apply bind_angle;control_auto;exact STORE. all: control_auto.
 - rewrite cos_call_shape;control_auto;apply return_start_total. all: control_auto.
   apply cos_call_preparation_total with(bsin:=bsin);control_auto;auto. all: control_auto.
   apply sin_entry_total_cont with(table:=table)(lookup:=lookup);control_auto;auto. all: control_auto.
   + change(0<=6433<=6433);control_auto;lia. all: control_auto.
   + intros ms SINFRAME. all: control_auto.
     change(total ge Q(Returnstate(Vint(lookup 6433))
       (Kcall S.f_pprz_itrig_cos(angle_env local)(fun x=>x)tint(Kreturn k))ms)). all: control_auto.
     apply return_to_caller_total. all: control_auto.
     assert(PERMS:Mem.range_perm ms local 0 4 Cur Freeable). all: control_auto.
     { intros ofs RANGE;control_auto;eapply Mem.perm_unchanged_on;control_auto;[exact SINFRAME|exact LOCAL|apply PERM;control_auto;exact RANGE]. all: control_auto. }
     destruct(Mem.range_perm_free _ _ _ _ PERMS)as[mf FREE]. all: control_auto.
     apply return_value_total with(res:=Vint(lookup 6433))(mf:=mf). all: control_auto.
     * reflexivity. all: control_auto.
     * rewrite angle_env_blocks;control_auto;cbn[Mem.free_list];control_auto;rewrite FREE;control_auto;reflexivity. all: control_auto.
     * apply END. all: control_auto.
       eapply Mem.unchanged_on_trans with(m2:=m1);control_auto;[eapply Mem.alloc_unchanged_on;control_auto;exact ALLOC|]. all: control_auto.
       eapply Mem.unchanged_on_trans with(m2:=m2). all: control_auto.
       -- eapply Mem.store_unchanged_on;control_auto;[exact STORE|intros;control_auto;exact FRESH]. all: control_auto.
       -- eapply Mem.unchanged_on_trans with(m2:=ms). all: control_auto.
          ++ eapply Mem.unchanged_on_implies;control_auto;[exact SINFRAME|]. all: control_auto. intros b ofs OLD VALID;control_auto;exact VALID. all: control_auto.
          ++ eapply Mem.free_unchanged_on;control_auto;[exact FREE|intros;control_auto;exact FRESH]. all: control_auto.
Qed.


Print Assumptions cos_zero_total_cont.
