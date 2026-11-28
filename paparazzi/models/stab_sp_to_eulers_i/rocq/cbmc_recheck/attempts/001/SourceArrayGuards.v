From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib AST Integers Values Memory Memdata Events Ctypes Csyntax Csyntaxdefs Csem Smallstep.
From StabWarmSupport Require Import WarmMemory.
From StabCbmcAttempt001 Require Import RuntimeGuards ScalarGuardBindings SourceGuardCoverage StackPermissions.
Open Scope Z_scope.
Local Opaque E.ge S.prog.
Definition OriginalTableExtent(base:mem)(tb:block):Prop:=
 forall ofs,Mem.perm base tb ofs Max Nonempty->0<=ofs<12868.
Lemma signed_index_repr64 i:
 let z:=2*Int.signed i in
 Ptrofs.unsigned(Ptrofs.repr z)<12868->0<=Int.signed i<6434.
Proof.
 cbn zeta;pose proof(Int.signed_range i)as RANGE.
 change(-2147483648<=Int.signed i<=2147483647)in RANGE.
 intros U;destruct(Z_le_dec 0(2*Int.signed i))as[POS|NEG].
 - rewrite Ptrofs.unsigned_repr in U by(change(0<=2*Int.signed i<=18446744073709551615);lia);lia.
 - rewrite Ptrofs.unsigned_repr_eq in U.
   change((2*Int.signed i)mod 18446744073709551616<12868)in U.
   rewrite <-(Z.mod_add(2*Int.signed i)1 18446744073709551616 ltac:(lia))in U.
   rewrite Z.mod_small in U by lia;lia.
Qed.
Theorem warm_entry_table_read_index args base tb index prefix f k e m C:
 warm_precondition args base->Mem.valid_block base tb->OriginalTableExtent base tb->
 star Csem.step E.ge(E.entry args base)prefix
 (ExprState f(C(Evalof(Eloc tb(Ptrofs.repr(2*Int.signed index))Full tshort)tshort))k e m)->
 Csem.context RV RV C->0<=Int.signed index<6434.
Proof.
 intros PRE VALID EXTENT PATH CTX.
 destruct(reachable_read_load E.ge(E.entry args base)f k e m C tshort tb(Ptrofs.repr(2*Int.signed index))Mint16signed prefix(warm_no_error args base PRE)PATH CTX eq_refl eq_refl)as[v LOAD].
 pose proof(Mem.load_valid_access _ _ _ _ _ LOAD)as[READ ALIGN].
 assert(PERM:Mem.perm m tb(Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index)))Cur Readable).
 { apply READ;change(Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index))<=Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index))<Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index))+2);lia. }
 assert(MAX:Mem.perm base tb(Ptrofs.unsigned(Ptrofs.repr(2*Int.signed index)))Max Nonempty).
 { eapply warm_entry_initial_max_bound;[exact PRE|exact PATH|reflexivity|exact VALID|].
   apply Mem.perm_cur_max;eapply Mem.perm_implies;[exact PERM|constructor]. }
 apply signed_index_repr64;exact(proj2(EXTENT _ MAX)).
Qed.
Print Assumptions warm_entry_table_read_index.
