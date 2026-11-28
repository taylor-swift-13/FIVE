From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib AST Integers Values Memory Memdata Events Globalenvs Ctypes Csyntax Csem.
Import ListNotations.
Open Scope Z_scope.
Definition witness_bytes:list memval :=
 encode_val Mint32(Vint(Int.repr 2857))++encode_val Mint32(Vint(Int.repr(-2858)))++encode_val Mint32(Vint Int.zero).
Lemma witness_bytes_length:length witness_bytes=12%nat.
Proof. reflexivity. Qed.

Record MemcpySafety12(m:mem)(src dst:block):Prop:={
 copy_dst_one_past:Mem.weak_valid_pointer m dst 12=true;
 copy_src_distinct:src<>dst;
 copy_src_live:Mem.valid_pointer m src 0=true;
 copy_src_one_past:Mem.weak_valid_pointer m src 12=true;
 copy_dst_distinct:dst<>src;
 copy_dst_live:Mem.valid_pointer m dst 0=true;
 copy_nonoverlap:src<>dst \/ 0+12<=0 \/0+12<=0;
 copy_readable:Mem.range_perm m src 0 12 Cur Readable;
 copy_writable:Mem.range_perm m dst 0 12 Cur Writable
}.
Lemma copy_safety m src dst : src<>dst ->
 Mem.range_perm m src 0 12 Cur Readable ->Mem.range_perm m dst 0 12 Cur Writable ->
 MemcpySafety12 m src dst.
Proof.
 intros NE R W;constructor;auto.
 - apply Mem.weak_valid_pointer_spec;right;apply Mem.valid_pointer_nonempty_perm.
   eapply Mem.perm_implies;[apply W;change(0<=12-1<12);lia|constructor].
 - apply Mem.valid_pointer_nonempty_perm;eapply Mem.perm_implies;[apply R;lia|constructor].
 - apply Mem.weak_valid_pointer_spec;right;apply Mem.valid_pointer_nonempty_perm.
   eapply Mem.perm_implies;[apply R;change(0<=12-1<12);lia|constructor].
 - apply Mem.valid_pointer_nonempty_perm;eapply Mem.perm_implies;[apply W;lia|constructor].
Qed.
Lemma loadbytes_first_split m b ofs n1 n2 bytes :
 Mem.loadbytes m b ofs(n1+n2)=Some bytes ->0<=n1 ->0<=n2 ->
 Mem.loadbytes m b ofs n1=Some(firstn(Z.to_nat n1)bytes) /\
 Mem.loadbytes m b(ofs+n1)n2=Some(skipn(Z.to_nat n1)bytes).
Proof.
 intros LOAD N1 N2.
 destruct(Mem.loadbytes_split m b ofs n1 n2 bytes LOAD ltac:(lia)ltac:(lia))as[b1[b2[L1[L2 EQ]]]].
 pose proof(Mem.loadbytes_length _ _ _ _ _ L1)as LEN.
 subst bytes;rewrite <-LEN,firstn_app,skipn_app,firstn_all,skipn_all,Nat.sub_diag.
 cbn;rewrite app_nil_r;auto.
Qed.
Lemma witness_word_loads m b : Mem.loadbytes m b 0 12=Some witness_bytes ->
 Mem.load Mint32 m b 0=Some(Vint(Int.repr 2857)) /\
 Mem.load Mint32 m b 4=Some(Vint(Int.repr 4294964438)) /\
 Mem.load Mint32 m b 8=Some(Vint Int.zero).
Proof.
 intros LOAD.
 destruct(loadbytes_first_split m b 0 4 8 witness_bytes LOAD ltac:(lia)ltac:(lia))as[A BC].
 destruct(loadbytes_first_split m b 4 4 4 _ BC ltac:(lia)ltac:(lia))as[B C].
 assert(L0:Mem.load Mint32 m b 0=Some(decode_val Mint32(firstn 4 witness_bytes))).
 { eapply Mem.loadbytes_load;[exact A|exists 0;reflexivity]. }
 assert(L4:Mem.load Mint32 m b 4=Some(decode_val Mint32(firstn 4(skipn 4 witness_bytes)))).
 { eapply Mem.loadbytes_load;[exact B|exists 1;reflexivity]. }
 assert(L8:Mem.load Mint32 m b 8=Some(decode_val Mint32(skipn 4(skipn 4 witness_bytes)))).
 { eapply Mem.loadbytes_load;[exact C|exists 2;reflexivity]. }
 change(Mem.load Mint32 m b 0=Some(Vint(Int.repr 2857)))in L0.
 change(Mem.load Mint32 m b 4=Some(Vint(Int.repr 4294964438)))in L4.
 change(Mem.load Mint32 m b 8=Some(Vint Int.zero))in L8.
 auto.
Qed.

Record ByteCopyObservation(ge:Csem.genv)(m:mem)(src dst:block)(mf:mem):Prop:={
 copy_guard_receipt:MemcpySafety12 m src dst;
 copy_source_bytes:Mem.loadbytes m src 0 12=Some witness_bytes;
 copy_external_call:extcall_memcpy_sem 12 1(Genv.to_senv(Csem.genv_genv ge))
   [Vptr dst Ptrofs.zero;Vptr src Ptrofs.zero]m E0 Vundef mf;
 copy_store_prefix:Mem.storebytes m dst 0 witness_bytes=Some mf;
 copy_destination_bytes:Mem.loadbytes mf dst 0 12=Some witness_bytes;
 copy_unsigned_words:Mem.load Mint32 mf dst 0=Some(Vint(Int.repr 2857)) /\
   Mem.load Mint32 mf dst 4=Some(Vint(Int.repr 4294964438)) /\
   Mem.load Mint32 mf dst 8=Some(Vint Int.zero);
 copy_frame:Mem.unchanged_on(fun b ofs=>b<>dst \/ofs<0\/12<=ofs)m mf
}.
Theorem byte_copy_observation ge m src dst :src<>dst ->
 Mem.loadbytes m src 0 12=Some witness_bytes ->Mem.range_perm m dst 0 12 Cur Writable ->
 exists mf,ByteCopyObservation ge m src dst mf.
Proof.
 intros NE READ WRITE.
 assert(R:Mem.range_perm m src 0 12 Cur Readable)by(exact(Mem.loadbytes_range_perm m src 0 12 witness_bytes READ)).
 assert(W:Mem.range_perm m dst 0(0+Z.of_nat(length witness_bytes))Cur Writable)by(exact WRITE).
 destruct(Mem.range_perm_storebytes _ _ _ _ W)as[mf STORE].
 assert(BYTES:Mem.loadbytes mf dst 0 12=Some witness_bytes).
 { pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ STORE)as H;exact H. }
 exists mf;constructor.
 - apply copy_safety;assumption.
 - exact READ.
 - econstructor;try rewrite Ptrofs.unsigned_zero;try exact READ;try exact STORE;try(left;reflexivity);
   try lia;try(exists 12;reflexivity);try(intros;exists 0;reflexivity);left;exact NE.
 - exact STORE.
 - exact BYTES.
 - apply witness_word_loads;exact BYTES.
 - eapply Mem.storebytes_unchanged_on;[exact STORE|].
   intros ofs B [D|[L|U]];try contradiction;change(0<=ofs<12)in B;lia.
Qed.
Print Assumptions byte_copy_observation.
Print Assumptions witness_word_loads.
