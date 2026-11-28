From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Values Memory Events Ctypes Csyntax Csem Smallstep.
From StabWarmSupport Require Import WarmMemory.
From StabCbmcAttempt001 Require Import SourceGuardCoverage StackPermissions.
Import ListNotations.
Open Scope Z_scope.
Local Opaque E.ge S.prog.
Definition AggregateComponent(slot:nat)(m:mem)(bs:block):Prop:=
 match slot with
 |1%nat=>Vptr bs Ptrofs.zero<>Vnullptr
 |2%nat=>Mem.valid_block m bs/\Mem.range_perm m bs 8 24 Cur Readable
 |3%nat=>Mem.valid_block m bs
 |4%nat=>Mem.perm m bs 8 Cur Nonempty
 |5%nat=>Mem.range_perm m bs 8 24 Cur Readable
 |6%nat=>(forall i,Vptr bs(Ptrofs.repr 8)<>Vint i)/\(forall i,Vptr bs(Ptrofs.repr 8)<>Vlong i)
 |_=>False end.
Definition AggregateCallGoal(slot:nat):Prop:=forall base ret bs sb tb x y,
 warm_ready base ret bs sb tb x y->forall prefix current m,
 star Csem.step E.ge(E.entry[Vptr ret Ptrofs.zero;Vptr bs Ptrofs.zero]base)prefix current->
 state_memory current=Some m->AggregateComponent slot m bs.
Theorem original_aggregate_call_guards slot:(1<=slot<=6)%nat->AggregateCallGoal slot.
Proof.
 intros SLOT base ret bs sb tb x y READY prefix current m PATH MEMORY.
 assert(PRE:warm_precondition[Vptr ret Ptrofs.zero;Vptr bs Ptrofs.zero]base).
 { exists ret,bs,sb,tb,x,y;auto. }
 assert(R:Mem.range_perm m bs 8 24 Cur Readable).
 { eapply warm_entry_initial_range;[exact PRE|exact PATH|exact MEMORY|].
   intros ofs B;apply(ready_setpoint_perm _ _ _ _ _ _ _ READY);lia. }
 assert(V:Mem.valid_block m bs)by(eapply Mem.perm_valid_block;apply(R 8);lia).
 assert(P:Mem.perm m bs 8 Cur Nonempty)by(eapply Mem.perm_implies;[apply R;lia|constructor]).
 destruct slot as[|[|[|[|[|[|[|slot]]]]]]];cbn[AggregateComponent]in *;try lia;auto.
 - unfold Vnullptr,Vptrofs;destruct Archi.ptr64;discriminate.
 - split;intros;discriminate.
Qed.
Print Assumptions original_aggregate_call_guards.
