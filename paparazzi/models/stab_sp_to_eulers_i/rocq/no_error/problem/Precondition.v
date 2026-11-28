From Stdlib Require Import List ZArith Lia.
From compcert Require Import Values Integers.
Import ListNotations.
From StabWarmSupport Require Import WarmMemory.
Definition precondition := warm_precondition.
Theorem precondition_inhabited : exists args m, precondition args m.
Proof.
 destruct(warm_precondition_inhabited 0 0 ltac:(lia) ltac:(lia)) as(m&bo&bs&sb&tb&R&P).
 exists [Vptr bo Ptrofs.zero;Vptr bs Ptrofs.zero],m;exact P.
Qed.
