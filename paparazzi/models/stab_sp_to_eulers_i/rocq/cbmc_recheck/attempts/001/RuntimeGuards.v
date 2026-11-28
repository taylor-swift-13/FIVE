From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveShared.verification Require Import Obligations.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control SideEffects.
Import ListNotations.
Open Scope Z_scope.

Lemma quiet_immediate_safe_t ge e kind a m :
 quiet_expr a=true -> Csem.imm_safe ge e kind a m ->
 Cexec.imm_safe_t ge e Control.quiet kind a m.
Proof.
 intros QUIET SAFE;inversion SAFE;subst.
 - constructor.
 - constructor.
 - eapply Cexec.imm_safe_t_lred;eauto.
 - assert(t=E0).
   { eapply quiet_rred;[eapply quiet_context_hole;eauto|eassumption]. }
   subst t;eapply Cexec.imm_safe_t_rred;[eassumption|constructor|eassumption].
 - eapply Cexec.imm_safe_t_callred;eauto.
Qed.

Lemma immediate_read_load ge e ty m b ofs ch :
 type_is_volatile ty=false ->access_mode ty=By_value ch ->
 Csem.imm_safe ge e RV(Evalof(Eloc b ofs Full ty)ty)m ->
 exists v,Mem.load ch m b(Ptrofs.unsigned ofs)=Some v.
Proof.
 intros VOL MODE SAFE.
 assert(Q:quiet_expr(Evalof(Eloc b ofs Full ty)ty)=true).
 { change((negb(type_is_volatile ty)&&negb(type_is_volatile ty))=true);rewrite VOL;reflexivity. }
 pose proof(quiet_immediate_safe_t ge e RV _ m Q SAFE)as ST.
 pose proof(Cexec.imm_safe_t_inv ge e Control.quiet RV _ m ST)as INV.
 cbn[Cexec.invert_expr_prop]in INV.
 destruct INV as[_[t[v[w[READ POSS]]]]].
 inversion READ;subst;try congruence.
 unfold Mem.loadv in *.
 repeat match goal with H:access_mode ty=By_value _|-_=>rewrite MODE in H;inversion H;subst;clear H end.
 match goal with H:(if ?c then _ else _)=Some _|-_=>destruct c;try discriminate end;eauto.
Qed.

Lemma stuck_is_error ge : source_error ge Stuckstate.
Proof.
 split.
 - intros[v[m E]];discriminate.
 - intros t next[E|S];inversion E||inversion S.
Qed.

Theorem reachable_read_load ge initial f k e m C ty b ofs ch t :
 no_error ge initial ->
 star Csem.step ge initial t(ExprState f(C(Evalof(Eloc b ofs Full ty)ty))k e m) ->
 Csem.context RV RV C ->type_is_volatile ty=false ->access_mode ty=By_value ch ->
 exists v,Mem.load ch m b(Ptrofs.unsigned ofs)=Some v.
Proof.
 intros SAFE PATH CTX VOL MODE.
 destruct(Mem.load ch m b(Ptrofs.unsigned ofs))as[v|]eqn:LOAD;[eauto|].
 exfalso.
 assert(BAD:~Csem.imm_safe ge e RV(Evalof(Eloc b ofs Full ty)ty)m).
 { intros IM;destruct(immediate_read_load ge e ty m b ofs ch VOL MODE IM)as[w W];congruence. }
 assert(STEP:Csem.step ge(ExprState f(C(Evalof(Eloc b ofs Full ty)ty))k e m)E0 Stuckstate).
 { left;eapply Csem.step_stuck;[exact CTX|exact BAD]. }
 apply(SAFE(t**E0)Stuckstate);[|apply stuck_is_error].
 eapply star_trans;[exact PATH|eapply star_one;exact STEP|reflexivity].
Qed.

Lemma immediate_deref_pointer ge e ty pty m p :
 type_is_volatile ty=false ->type_is_volatile pty=false ->
 Csem.imm_safe ge e LV(Ederef(Eval p pty)ty)m ->
 exists b ofs,p=Vptr b ofs.
Proof.
 intros VT VP SAFE.
 assert(Q:quiet_expr(Ederef(Eval p pty)ty)=true).
 { change((negb(type_is_volatile ty)&&negb(type_is_volatile pty))=true);rewrite VT,VP;reflexivity. }
 pose proof(quiet_immediate_safe_t ge e LV _ m Q SAFE)as ST.
 pose proof(Cexec.imm_safe_t_inv ge e Control.quiet LV _ m ST)as INV.
 exact INV.
Qed.
Theorem reachable_deref_pointer ge initial f k e m C ty pty p t :
 no_error ge initial ->
 star Csem.step ge initial t(ExprState f(C(Ederef(Eval p pty)ty))k e m) ->
 Csem.context LV RV C ->type_is_volatile ty=false ->type_is_volatile pty=false ->
 exists b ofs,p=Vptr b ofs.
Proof.
 intros SAFE PATH CTX VT VP.
 assert(D:(exists b ofs,p=Vptr b ofs)\/ ~(exists b ofs,p=Vptr b ofs)).
 { destruct p;try(right;intros[b[ofs EQ]];discriminate);left;eauto. }
 destruct D as[YES|NO];[exact YES|];exfalso.
 assert(BAD:~Csem.imm_safe ge e LV(Ederef(Eval p pty)ty)m).
 { intros IM;apply NO;exact(immediate_deref_pointer ge e ty pty m p VT VP IM). }
 assert(STEP:Csem.step ge(ExprState f(C(Ederef(Eval p pty)ty))k e m)E0 Stuckstate)
   by(left;eapply Csem.step_stuck;[exact CTX|exact BAD]).
 apply(SAFE(t**E0)Stuckstate);[eapply star_trans;[exact PATH|eapply star_one;exact STEP|reflexivity]|apply stuck_is_error].
Qed.

Record ReadPointerGuards(m:mem)(ch:memory_chunk)(b:block)(ofs:ptrofs):Prop:={
 read_nonnull:Vptr b ofs<>Vnullptr;
 read_typed:Mem.valid_access m ch b(Ptrofs.unsigned ofs)Readable;
 read_live:Mem.valid_block m b;
 read_current:Mem.perm m b(Ptrofs.unsigned ofs)Cur Nonempty;
 read_object_range:Mem.range_perm m b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+size_chunk ch)Cur Readable;
 read_not_integer:(forall i,Vptr b ofs<>Vint i)/\(forall i,Vptr b ofs<>Vlong i)
}.
Lemma loaded_read_guards m ch b ofs v :
 Mem.load ch m b(Ptrofs.unsigned ofs)=Some v ->ReadPointerGuards m ch b ofs.
Proof.
 intros LOAD;pose proof(Mem.load_valid_access _ _ _ _ _ LOAD)as VA.
 constructor.
 - unfold Vnullptr,Vptrofs;destruct Archi.ptr64;discriminate.
 - exact VA.
 - eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor].
 - eapply Mem.perm_implies;[apply(proj1 VA);pose proof(size_chunk_pos ch);lia|constructor].
 - exact(proj1 VA).
 - split;intros;discriminate.
Qed.
Theorem reachable_read_guards ge initial f k e m C ty b ofs ch t :
 no_error ge initial ->
 star Csem.step ge initial t(ExprState f(C(Evalof(Eloc b ofs Full ty)ty))k e m) ->
 Csem.context RV RV C ->type_is_volatile ty=false ->access_mode ty=By_value ch ->
 ReadPointerGuards m ch b ofs.
Proof.
 intros SAFE PATH CTX VOL MODE.
 destruct(reachable_read_load ge initial f k e m C ty b ofs ch t SAFE PATH CTX VOL MODE)as[v LOAD].
 eapply loaded_read_guards;exact LOAD.
Qed.
Print Assumptions reachable_read_load.
Print Assumptions reachable_read_guards.
