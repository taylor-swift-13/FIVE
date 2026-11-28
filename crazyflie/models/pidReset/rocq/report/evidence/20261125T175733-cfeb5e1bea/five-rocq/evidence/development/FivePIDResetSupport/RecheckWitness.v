From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDResetSupport Require Import Allocation RecheckContract.
Import ListNotations.
Local Open Scope Z_scope.
Lemma allocation_trace:forall m regions mf,Allocations m regions mf->Allocate m regions mf.
Proof. intros m regions mf H;induction H;cbn;[reflexivity|exists ma;auto]. Qed.
Theorem harness_nonvacuity:HarnessNonvacuity.
Proof. intros starting bits;destruct(allocate_profile[112;112;4;4;16]starting)as[blocks[allocated[LEN[TRACE FACT]]]].
 destruct blocks as[|b0 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b1 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b2 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b3 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b4 bs];[cbn in LEN;discriminate|].
 destruct bs as[|extra bs];[|cbn in LEN;lia].
 set(q:={|packet_block:=b0;snapshot_block:=b1;bits_block:=b2;actual_block:=b3;changed_block:=b4|}).
 change(Allocations starting(objects q)allocated)in TRACE.
 change(AllocationFacts starting(objects q)allocated)in FACT.
 assert(NE:b0<>b2).
 { eapply different_nth with(xs:=map fst(objects q))(i:=0%nat)(j:=2%nat);[exact(af_distinct _ _ _ FACT)|reflexivity|reflexivity|lia]. }
 assert(WR:Mem.range_perm allocated b0 0(0+Z.of_nat(length(repeat(Byte(Byte.repr 0))112)))Cur Writable).
 { change(Mem.range_perm allocated b0 0 112 Cur Writable);intros z Z;eapply Mem.perm_implies;[apply(af_ranges _ _ _ FACT b0 112);[unfold q,objects;cbn;auto|exact Z]|constructor]. }
 destruct(Mem.range_perm_storebytes allocated b0 0(repeat(Byte(Byte.repr 0))112)WR)as[zeroed ZERO].
 assert(VA:Mem.valid_access zeroed Mint32 b2 0 Writable).
 { split;[|change(4|0);exists 0;lia].
 intros z Z;eapply Mem.perm_storebytes_1;[exact ZERO|];eapply Mem.perm_implies;[apply(af_ranges _ _ _ FACT b2 4);[unfold q,objects;cbn;auto|cbn[size_chunk]in Z;lia]|constructor]. }
 destruct(Mem.valid_access_store zeroed Mint32 b2 0(Vint bits)VA)as[initialized STORE].
 exists q,allocated,zeroed,initialized;split;[eapply allocation_trace;exact TRACE|split;[exact ZERO|split;[exact STORE|constructor]]].
 - exact(af_distinct _ _ _ FACT).
 - intros b n IN z Z;eapply Mem.perm_store_1;[exact STORE|];eapply Mem.perm_storebytes_1;[exact ZERO|];eapply Mem.perm_implies;[apply(af_ranges _ _ _ FACT b n IN);exact Z|constructor].
 - reflexivity.
 - apply Forall_forall;intros mv IN;apply repeat_spec in IN;subst mv;eexists;reflexivity.
 - change(Mem.loadbytes initialized b0 0 112=Some(repeat(Byte(Byte.repr 0))112)).
   erewrite Mem.loadbytes_store_other by(exact STORE||(left;exact NE));
   pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ ZERO)as BY;exact BY.
 - change(Mem.load Mint32 initialized b2 0=Some(Vint bits));erewrite Mem.load_store_same by exact STORE;reflexivity.
Qed.
Print Assumptions harness_nonvacuity.
