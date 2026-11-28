From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Values Memory.
Import ListNotations.
Local Open Scope Z_scope.
Inductive Allocations:mem->list(block*Z)->mem->Prop:=
 |allocations_nil:forall m,Allocations m[]m
 |allocations_cons:forall m ma mf b n rest,Mem.alloc m 0 n=(ma,b)->Allocations ma rest mf->Allocations m((b,n)::rest)mf.
Record AllocationFacts(original:mem)(regions:list(block*Z))(mf:mem):Prop:={
 af_distinct:NoDup(map fst regions);
 af_ranges:forall b n,In(b,n)regions->Mem.range_perm mf b 0 n Cur Freeable;
 af_valid:forall b,Mem.valid_block original b->Mem.valid_block mf b;
 af_perm:forall b z k perm,Mem.perm original b z k perm->Mem.perm mf b z k perm;
 af_fresh:forall b n,In(b,n)regions->~Mem.valid_block original b
}.
Theorem allocate_profile:forall sizes original,exists blocks mf,
 length blocks=length sizes/\Allocations original(combine blocks sizes)mf/\AllocationFacts original(combine blocks sizes)mf.
Proof. induction sizes as[|n sizes IH];intros original.
 - exists[],original;split;[reflexivity|split;[constructor|constructor;cbn;intros;try contradiction;auto;constructor]].
 - destruct(Mem.alloc original 0 n)as[ma b]eqn:AL;destruct(IH ma)as[blocks[mf[LEN[TRACE FACT]]]].
   assert(VB:Mem.valid_block ma b).
   { unfold Mem.valid_block;rewrite(Mem.nextblock_alloc _ _ _ _ _ AL),(Mem.alloc_result _ _ _ _ _ AL);apply Pos.lt_succ_diag_r. }
   exists(b::blocks),mf;split;[cbn;lia|split;[cbn;econstructor;eauto|constructor;cbn[combine map]]].
 + constructor;[|exact(af_distinct _ _ _ FACT)].
   intro IN;apply in_map_iff in IN;destruct IN as[[bb nn][EQ IN]];cbn in EQ;subst bb;exact(af_fresh _ _ _ FACT b nn IN VB).
 + intros bb nn[EQ|IN].
   * injection EQ as<- <-;intros z Z;eapply af_perm;[exact FACT|eapply Mem.perm_alloc_2;eauto].
   * eapply af_ranges;eauto.
 + intros bb V;apply(af_valid _ _ _ FACT);eapply Mem.valid_block_alloc;eauto.
 + intros bb z k perm P;apply(af_perm _ _ _ FACT);eapply Mem.perm_alloc_1;eauto.
 + intros bb nn[EQ|IN]V.
   * injection EQ as<- <-;exact(Mem.fresh_block_alloc _ _ _ _ _ AL V).
   * apply(af_fresh _ _ _ FACT bb nn IN);eapply Mem.valid_block_alloc;eauto.
Qed.
Print Assumptions allocate_profile.

Lemma nodup_nth_error_unique(A:Type):forall xs:list A,NoDup xs->forall i j x,nth_error xs i=Some x->nth_error xs j=Some x->i=j.
Proof. intros xs ND;induction ND as[|head tail NOT DUP IH];intros i j x A1 B1;destruct i,j;cbn in A1,B1;try discriminate;auto.
 - injection A1 as<-;exfalso;apply NOT;eapply nth_error_In;exact B1.
 - injection B1 as<-;exfalso;apply NOT;eapply nth_error_In;exact A1.
 - f_equal;eapply IH;eauto. Qed.
Lemma different_nth(A:Type):forall xs:list A,NoDup xs->forall i j x y,
 nth_error xs i=Some x->nth_error xs j=Some y->i<>j->x<>y.
Proof. intros xs ND i j x y AX BY NE EQ;subst y;apply NE;eapply nodup_nth_error_unique;eauto. Qed.
