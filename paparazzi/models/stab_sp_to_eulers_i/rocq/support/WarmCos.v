From Stdlib Require Import Bool List String ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Integers Floats Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainBody PlainEntry.
From PprzTrigInitSupport Require Import Control SideEffects.
Import ListNotations.
Open Scope Z_scope.
Module S:=PidTiltAttitude.Source.

From StabWarmSupport Require Import WarmCosPreparation.

Theorem cos_zero_total_cont : forall (ge:Csem.genv) Q k m table bsin lookup,
 Genv.find_symbol ge S._pprz_trig_int=Some table ->
 Genv.find_symbol ge S._pprz_itrig_sin=Some bsin ->
 Genv.find_funct ge(Vptr bsin Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 (forall n,0<=n<6434 ->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n))) ->
 (forall mf,Mem.unchanged_on(old_blocks m)m mf ->
   total ge Q(Returnstate(Vint(lookup 6433))(call_cont k)mf)) ->
 total ge Q(Callstate(Internal S.f_pprz_itrig_cos)[Vint Int.zero]k m).
Proof.
 intros ge Q k m table bsin lookup TABLESYM SINSYM SINDEF TABLE END.
 destruct(Mem.alloc m 0 4)as[m1 local]eqn:ALLOC.
 assert(FRESH:~Mem.valid_block m local)by(eapply Mem.fresh_block_alloc;exact ALLOC).
 assert(TVALID:Mem.valid_block m table).
 { eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;
   [eapply Mem.load_valid_access;apply(TABLE 0);lia|constructor]. }
 assert(NE:table<>local)by(congruence).
 assert(VAF:Mem.valid_access m1 Mint32 local 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn;lia|exists 0;reflexivity]. }
 assert(VAW:Mem.valid_access m1 Mint32 local 0 Writable)by(eapply Mem.valid_access_freeable_any;exact VAF).
 destruct(Mem.valid_access_store _ _ _ _(Vint Int.zero)VAW)as[m2 STORE].
 assert(LOAD:Mem.load Mint32 m2 local 0=Some(Vint Int.zero))by exact(Mem.load_store_same _ _ _ _ _ _ STORE).
 assert(LOCAL:Mem.valid_block m2 local).
 { eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LOAD|constructor]. }
 assert(PERM:Mem.range_perm m2 local 0 4 Cur Freeable).
 { intros ofs RANGE;eapply Mem.perm_store_1;[exact STORE|exact(Mem.perm_alloc_2 _ _ _ _ _ ALLOC ofs Cur RANGE)]. }
 assert(TABLE2:forall n,0<=n<6434 ->Mem.load Mint16signed m2 table(2*n)=Some(Vint(lookup n))).
 { intros n NB;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE Mint16signed table(2*n))by auto.
   rewrite(Mem.load_alloc_unchanged _ _ _ _ _ ALLOC Mint16signed table(2*n))by exact TVALID;apply TABLE;exact NB. }
 eapply internal_function_total with(e:=angle_env local)(m1:=m1)(m2:=m2).
 - cbn[S.f_pprz_itrig_cos fn_params fn_vars var_names];repeat constructor;cbn;auto.
 - change(Cexec.do_alloc_variables ge empty_env m[(S._angle,tint)]=(angle_env local,m1)).
   cbn[Cexec.do_alloc_variables].
   change(match Mem.alloc m 0 4 with |(mm,bb)=>(PTree.set S._angle(bb,tint)empty_env,mm)end=(angle_env local,m1)).
   rewrite ALLOC;reflexivity.
 - apply bind_angle;exact STORE.
 - rewrite cos_call_shape;apply return_start_total.
   apply cos_call_preparation_total with(bsin:=bsin);auto.
   apply sin_entry_total_cont with(table:=table)(lookup:=lookup);auto.
   + change(-12867<=6433<=12867);lia.
   + intros ms SINFRAME.
     change(total ge Q(Returnstate(Vint(lookup 6433))
       (Kcall S.f_pprz_itrig_cos(angle_env local)(fun x=>x)tint(Kreturn k))ms)).
     apply return_to_caller_total.
     assert(PERMS:Mem.range_perm ms local 0 4 Cur Freeable).
     { intros ofs RANGE;eapply Mem.perm_unchanged_on;[exact SINFRAME|exact LOCAL|apply PERM;exact RANGE]. }
     destruct(Mem.range_perm_free _ _ _ _ PERMS)as[mf FREE].
     apply return_value_total with(res:=Vint(lookup 6433))(mf:=mf).
     * reflexivity.
     * rewrite angle_env_blocks;cbn[Mem.free_list];rewrite FREE;reflexivity.
     * apply END.
       eapply Mem.unchanged_on_trans with(m2:=m1);[eapply Mem.alloc_unchanged_on;exact ALLOC|].
       eapply Mem.unchanged_on_trans with(m2:=m2).
       -- eapply Mem.store_unchanged_on;[exact STORE|intros;exact FRESH].
       -- eapply Mem.unchanged_on_trans with(m2:=ms).
          ++ eapply Mem.unchanged_on_implies;[exact SINFRAME|]. intros b ofs OLD VALID;exact VALID.
          ++ eapply Mem.free_unchanged_on;[exact FREE|intros;exact FRESH].
Qed.
Print Assumptions cos_call_preparation_total.
Print Assumptions cos_zero_total_cont.
