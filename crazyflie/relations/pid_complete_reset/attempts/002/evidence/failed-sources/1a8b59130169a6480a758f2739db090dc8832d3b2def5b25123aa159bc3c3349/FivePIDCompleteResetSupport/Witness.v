From Stdlib Require Import List ZArith Reals Lia Lra FunctionalExtensionality.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDSupport Require Import Contract Roundoff.
From FivePIDCompleteReset Require Import Spec.
From FivePIDCompleteResetSupport Require Import Protocol.
Require FivePIDFilteredSupport.Witness FivePIDResetSupport.Memory.
Import ListNotations.
Local Open Scope Z_scope.
Lemma initialize_memory:forall s b n m mf,F.Initialize s b n m mf->RC.ResetMemory m b Ptrofs.zero->RC.ResetMemory mf b Ptrofs.zero.
Proof. intros s b n m mf INIT;induction INIT;intro MEM;[exact MEM|eapply FivePIDResetSupport.Memory.reset_after_store;[apply IHINIT;exact MEM|eassumption]]. Qed.
Theorem object_exists:forall(original:mem)s,exists m b,Object m b Ptrofs.zero s.
Proof.
 intros original s;destruct(FivePIDFilteredSupport.Witness.allocate_pid original s)as[ma[b[mb[mf[ALLOC[FLAG[INIT PID]]]]]]].
 assert(MA:RC.ResetMemory ma b Ptrofs.zero).
 { constructor.
 - change(0<=0/\0+96<=18446744073709551615);lia.
 - intros z Z;change(0<=z<96)in Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;[exact ALLOC|exact Z]|constructor].
 - change(4|0);exists 0;lia. }
 exists mf,b;constructor.
 - eapply initialize_memory;[exact INIT|eapply FivePIDResetSupport.Memory.reset_after_store;[exact MA|exact FLAG]].
 - exact(FC.pid_load _ _ _ _ PID).
Qed.
(* Candidate binary32 constants only.  These numerical lemmas do not establish MathInterface or any libm implementation semantics. *)
Definition candidateT(_:float32):float32:=Float32.of_bits(Int.repr 1054086093).
Definition candidateC(_:float32):float32:=Float32.of_bits(Int.repr 1060439283).
Definition sample128:float32:=Float32.of_bits(Int.repr 1124073472).
Definition cutoff16:float32:=Float32.of_bits(Int.repr 1098907648).
Definition seed:=FivePIDFilteredSupport.Witness.seed.
Definition initial:=initialized seed Float32.zero sample128 cutoff16 candidateT candidateC.
Eval vm_compute in Float32.to_bits(a1 candidateT candidateC sample128 cutoff16).
Eval vm_compute in Float32.to_bits(a2 candidateT candidateC sample128 cutoff16).
Eval vm_compute in Float32.to_bits(b0 candidateT candidateC sample128 cutoff16).
Eval vm_compute in Float32.to_bits(Float32.mul two32(b0 candidateT candidateC sample128 cutoff16)).
Print Assumptions object_exists.
