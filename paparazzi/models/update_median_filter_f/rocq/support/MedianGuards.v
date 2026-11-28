From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Ctypes Cop Csyntax Csyntaxdefs.
From FiveShared.compcert_libc Require Import Library.
From FivePaparazziUpdateMedianFilterFSupport Require Import MedianMemory.
Open Scope Z_scope.

(** The propositions below are local operation guards.  A proof that every
    original Csem operation reaches one of these contexts remains separate. *)
Definition InInt(z:Z):Prop:=Int.min_signed<=z<=Int.max_signed.
Definition ArrayIndex(k:Z):Prop:=0<=k<13.

Record MemcpyGuards(m:mem)(b:block)(o n:Z):Prop := {
 copy_same_object_1:b=b;
 copy_same_object_2:b=b;
 copy_src_live:Mem.valid_pointer m b o=true;
 copy_dst_end_live:Mem.valid_pointer m b(o+52+4*n)=true;
 copy_dst_live:Mem.valid_pointer m b(o+52)=true;
 copy_src_end_live:Mem.valid_pointer m b(o+4*n)=true;
 copy_nonoverlap:Library.disjoint b(o+52)b o(4*n);
 copy_source_readable:Mem.range_perm m b o(o+4*n)Cur Readable;
 copy_destination_writable:Mem.range_perm m b(o+52)(o+52+4*n)Cur Writable
}.

Lemma writable_byte_live : forall m b lo hi z,
 Mem.range_perm m b lo hi Cur Writable -> lo<=z<hi ->
 Mem.valid_pointer m b z=true.
Proof.
 intros m b lo hi z WR Z;apply Mem.valid_pointer_nonempty_perm.
 eapply Mem.perm_implies;[apply WR;exact Z|constructor].
Qed.

Theorem memcpy_local_guards : forall m b o n,
 1<=n<=13 -> Mem.range_perm m b o(o+108)Cur Writable ->
 MemcpyGuards m b o n.
Proof.
 intros m b o n N WR;constructor;try reflexivity.
 - eapply writable_byte_live;[exact WR|lia].
 - eapply writable_byte_live;[exact WR|lia].
 - eapply writable_byte_live;[exact WR|lia].
 - eapply writable_byte_live;[exact WR|lia].
 - unfold Library.disjoint;right;left;lia.
 - intros z Z;eapply Mem.perm_implies;[apply WR;lia|constructor].
 - intros z Z;apply WR;lia.
Qed.

Theorem round_robin_guards : forall n index,
 1<=n<=13 -> 0<=index<n ->
 ArrayIndex index /\ InInt(index+1) /\ n<>0 /\
 ~ (index+1=Int.min_signed /\ n = -1) /\
 0<=(index+1)mod n<n /\ InInt((index+1)mod n).
Proof.
 intros n index N K;pose proof(Z.mod_pos_bound(index+1)n ltac:(lia)).
 unfold ArrayIndex,InInt;change Int.min_signed with(-2147483648);
 change Int.max_signed with 2147483647;repeat split;lia.
Qed.

Theorem outer_iteration_guards : forall n i,
 1<=n<=13 -> 1<=i<n ->
 ArrayIndex i /\ InInt(i-1) /\ InInt(i+1) /\ 0<=i-1<i /\ i+1<=13.
Proof.
 intros;unfold ArrayIndex,InInt;change Int.min_signed with(-2147483648);
 change Int.max_signed with 2147483647;repeat split;lia.
Qed.

Theorem inner_iteration_guards : forall n i j,
 1<=n<=13 -> 1<=i<n -> 0<=j<i ->
 ArrayIndex j /\ ArrayIndex(j+1) /\ InInt(j+1) /\ InInt(j-1) /\ -1<=j-1<i.
Proof.
 intros;unfold ArrayIndex,InInt;change Int.min_signed with(-2147483648);
 change Int.max_signed with 2147483647;repeat split;lia.
Qed.

Theorem insertion_exit_guards : forall n i j,
 1<=n<=13 -> 1<=i<n -> -1<=j<i ->
 ArrayIndex(j+1) /\ InInt(j+1).
Proof.
 intros;unfold ArrayIndex,InInt;change Int.min_signed with(-2147483648);
 change Int.max_signed with 2147483647;repeat split;lia.
Qed.

Theorem return_odd_guards : forall n,
 1<=n<=13 -> ArrayIndex(n/2).
Proof.
 intros n N;pose proof(Z.div_mod n 2 ltac:(lia)).
 pose proof(Z.mod_pos_bound n 2 ltac:(lia)).
 unfold ArrayIndex;lia.
Qed.

Theorem return_even_guards : forall n,
 1<=n<=13 -> n mod 2=0 ->
 ArrayIndex(n/2) /\ ArrayIndex(n/2-1) /\ InInt(n/2-1).
Proof.
 intros n N E;pose proof(Z.div_mod n 2 ltac:(lia));rewrite E in H.
 unfold ArrayIndex,InInt;change Int.min_signed with(-2147483648);
 change Int.max_signed with 2147483647;repeat split;lia.
Qed.

Theorem float_lt_total : forall ce m (a b:float32),
 exists v, Cop.sem_binary_operation ce Olt(Vsingle a)tfloat(Vsingle b)tfloat m=Some v.
Proof. intros;eexists;reflexivity. Qed.
Theorem float_mean_total : forall ce m (a b:float32),
 exists sum v,
 Cop.sem_binary_operation ce Oadd(Vsingle a)tfloat(Vsingle b)tfloat m=Some sum /\
 Cop.sem_binary_operation ce Odiv sum tfloat(Vint(Int.repr 2))tint m=Some v.
Proof. intros;eexists;eexists;split;reflexivity. Qed.

Print Assumptions memcpy_local_guards.
Print Assumptions round_robin_guards.
Print Assumptions inner_iteration_guards.
Print Assumptions float_lt_total.
Print Assumptions float_mean_total.
