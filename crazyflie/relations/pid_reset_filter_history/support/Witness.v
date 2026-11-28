From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Values Memory Memdata.
From FivePIDResetSupport Require Import Allocation.
From FivePIDResetHistorySupport Require Import Contract Memory.
Import ListNotations.
Local Open Scope Z_scope.
Lemma allocation_trace:forall m regions mf,Allocations m regions mf->Allocated m regions mf.
Proof. intros m regions mf H;induction H;cbn;[reflexivity|exists ma;auto]. Qed.
Theorem nonvacuity:forall starting:mem,exists q allocated first initialized,
 Allocated starting(buffers q)allocated/\Mem.storebytes allocated(pid_a q)0(packet false)=Some first/\
 Mem.storebytes first(pid_b q)0(packet true)=Some initialized/\Admissible initialized q.
Proof. intro starting;destruct(allocate_profile[112;112;112;112;8;8;4;4;4;4;92;92]starting)as[blocks[allocated[LEN[TRACE FACT]]]].
 destruct blocks as[|b0 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b1 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b2 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b3 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b4 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b5 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b6 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b7 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b8 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b9 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b10 bs];[cbn in LEN;discriminate|].
 destruct bs as[|b11 bs];[cbn in LEN;discriminate|].
 destruct bs as[|extra bs];[|cbn in LEN;lia].
 set(q:={|pid_a:=b0;pid_b:=b1;before_a:=b2;before_b:=b3;hist_a:=b4;hist_b:=b5;ret_a:=b6;ret_b:=b7;word_a:=b8;word_b:=b9;fields_a:=b10;fields_b:=b11|}).
 change(Allocations starting(buffers q)allocated)in TRACE;change(AllocationFacts starting(buffers q)allocated)in FACT.
 assert(NE:b0<>b1).
 { eapply different_nth with(xs:=map fst(buffers q))(i:=0%nat)(j:=1%nat);[exact(af_distinct _ _ _ FACT)|reflexivity|reflexivity|lia]. }
 assert(WA:Mem.range_perm allocated b0 0(0+Z.of_nat(length(packet false)))Cur Writable).
 { rewrite packet_length;change(Mem.range_perm allocated b0 0 112 Cur Writable);intros z Z;eapply Mem.perm_implies;[apply(af_ranges _ _ _ FACT b0 112);[unfold q,buffers;cbn;auto 20|exact Z]|constructor]. }
 destruct(Mem.range_perm_storebytes allocated b0 0(packet false)WA)as[first A].
 assert(WB:Mem.range_perm first b1 0(0+Z.of_nat(length(packet true)))Cur Writable).
 { rewrite packet_length;change(Mem.range_perm first b1 0 112 Cur Writable);intros z Z;eapply Mem.perm_storebytes_1;[exact A|];eapply Mem.perm_implies;[apply(af_ranges _ _ _ FACT b1 112);[unfold q,buffers;cbn;auto 20|exact Z]|constructor]. }
 destruct(Mem.range_perm_storebytes first b1 0(packet true)WB)as[initialized B].
 exists q,allocated,first,initialized;split;[eapply allocation_trace;exact TRACE|split;[exact A|split;[exact B|constructor]]].
 - exact(af_distinct _ _ _ FACT).
 - intros bb n IN z Z;eapply Mem.perm_storebytes_1;[exact B|];eapply Mem.perm_storebytes_1;[exact A|];eapply Mem.perm_implies;[apply(af_ranges _ _ _ FACT bb n IN);exact Z|constructor].
 - change(Mem.loadbytes initialized b0 0 112=Some(packet false));erewrite Mem.loadbytes_storebytes_other;[|exact B|lia|left;exact NE].
   pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ A)as BY;rewrite packet_length in BY;exact BY.
 - change(Mem.loadbytes initialized b1 0 112=Some(packet true));pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ B)as BY;rewrite packet_length in BY;exact BY.
Qed.
Print Assumptions nonvacuity.
