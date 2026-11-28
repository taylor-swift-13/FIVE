From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Values Memory Memdata Events Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From PprzTrigRelationSupport Require Import Total.
From PidTiltAttitude Require Import Source Execution.
From StabWarmSupport Require Import WarmMemory EntryTotal.
From StabCbmcAttempt001 Require Import RuntimeGuards.
Open Scope Z_scope.
Module S:=PidTiltAttitude.Source.
Module E:=PidTiltAttitude.Execution.
Local Opaque E.ge S.prog.
Definition ReadComponent(slot:nat)(m:mem)(ch:memory_chunk)(b:block)(ofs:ptrofs):Prop:=
 match slot with
 |1%nat=>Vptr b ofs<>Vnullptr
 |2%nat=>Mem.valid_access m ch b(Ptrofs.unsigned ofs)Readable
 |3%nat=>Mem.valid_block m b
 |4%nat=>Mem.perm m b(Ptrofs.unsigned ofs)Cur Nonempty
 |5%nat=>Mem.range_perm m b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+size_chunk ch)Cur Readable
 |6%nat=>(forall i,Vptr b ofs<>Vint i)/\(forall i,Vptr b ofs<>Vlong i)
 |_=>False end.
Lemma read_component_proved slot m ch b ofs:
 (1<=slot<=6)%nat->ReadPointerGuards m ch b ofs->ReadComponent slot m ch b ofs.
Proof.
 intros B G;destruct G as[N T L C R I];destruct slot as[|[|[|[|[|[|[|slot]]]]]]];cbn[ReadComponent]in *;try lia;assumption.
Qed.
Definition ScalarCallGoal(f:function)(ch:memory_chunk)(slot:nat):Prop:=
 (forall args base,warm_precondition args base->forall prefix k e m C ty pty p,
 star Csem.step E.ge(E.entry args base)prefix(ExprState f(C(Ederef(Eval p pty)ty))k e m)->
 Csem.context LV RV C->type_is_volatile ty=false->type_is_volatile pty=false->exists b ofs,p=Vptr b ofs)/\
 (forall args base,warm_precondition args base->forall prefix k e m C ty b ofs,
 star Csem.step E.ge(E.entry args base)prefix(ExprState f(C(Evalof(Eloc b ofs Full ty)ty))k e m)->
 Csem.context RV RV C->type_is_volatile ty=false->access_mode ty=By_value ch->ReadComponent slot m ch b ofs).
Lemma warm_no_error args m:warm_precondition args m->no_error E.ge(E.entry args m).
Proof. intros PRE;apply Total.total_no_error with(Q:=fun _ _=>True);apply EntryTotal.warm_entry_total;exact PRE. Qed.
Theorem original_scalar_call_guards f ch slot:(1<=slot<=6)%nat->ScalarCallGoal f ch slot.
Proof.
 intros SLOT;split.
 - intros args base PRE prefix k e m C ty pty p PATH CTX VT VP.
   eapply reachable_deref_pointer;[apply warm_no_error;exact PRE|exact PATH|exact CTX|exact VT|exact VP].
 - intros args base PRE prefix k e m C ty b ofs PATH CTX VT MODE.
   apply read_component_proved;[exact SLOT|].
   eapply reachable_read_guards;[apply warm_no_error;exact PRE|exact PATH|exact CTX|exact VT|exact MODE].
Qed.
Print Assumptions original_scalar_call_guards.
