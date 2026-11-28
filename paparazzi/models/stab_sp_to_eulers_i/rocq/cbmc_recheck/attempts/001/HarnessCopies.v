From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Values Memory Memdata Events Ctypes Csyntax Csem.
From FiveGuidanceEntry Require Import BigstepSupport.
From PidTotalTiltSupport Require Import AttitudeEntry.
From StabWarmSupport Require Import EntryTotal.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge A.prog.
Record EulerCopy(m:mem)(src dst:block)(bytes:list memval)(mf:mem):Prop:={
 euler_copy_store:Mem.storebytes m dst 0 bytes=Some mf;
 euler_copy_assign:assign_loc X.ge eu_ty m dst Ptrofs.zero Full(Vptr src Ptrofs.zero)E0 mf(Vptr src Ptrofs.zero);
 euler_copy_bytes:Mem.loadbytes mf dst 0 12=Some bytes;
 euler_copy_access:access_preserved m mf;
 euler_copy_frame:Mem.unchanged_on(fun b ofs=>b<>dst\/ofs<0\/12<=ofs)m mf
}.
Theorem original_euler_copy_exists m src dst bytes:
 src<>dst->Mem.loadbytes m src 0 12=Some bytes->Mem.range_perm m dst 0 12 Cur Writable->
 exists mf,EulerCopy m src dst bytes mf.
Proof.
 intros NE READ WRITE.
 pose proof(Mem.loadbytes_length _ _ _ _ _ READ)as LEN.
 assert(W:Mem.range_perm m dst 0(0+Z.of_nat(length bytes))Cur Writable).
 { rewrite LEN;exact WRITE. }
 destruct(Mem.range_perm_storebytes _ _ _ _ W)as[mf STORE].
 exists mf;constructor.
 - exact STORE.
 - eapply assign_loc_copy with(bytes:=bytes);try reflexivity.
   + change(4|0);exists 0;lia.
   + change(4|0);exists 0;lia.
   + left;exact NE.
   + exact READ.
   + exact STORE.
 - pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ STORE)as B;rewrite LEN in B;exact B.
 - intros ch b ofs p ACCESS;eapply Mem.storebytes_valid_access_1;eauto.
 - eapply Mem.storebytes_unchanged_on;[exact STORE|].
   intros ofs B [D|[L|U]];try contradiction;rewrite LEN in B;cbn in B;lia.
Qed.
Print Assumptions original_euler_copy_exists.
