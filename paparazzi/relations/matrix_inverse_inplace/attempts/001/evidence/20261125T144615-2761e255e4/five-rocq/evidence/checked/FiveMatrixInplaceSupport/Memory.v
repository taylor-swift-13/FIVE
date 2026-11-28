From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FiveMatInv3Case Require Import MatrixMemory.
From FiveInv2Case Require Import Contract MemoryEffects.
From FiveMatrixInplaceSupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Lemma bits_injective:forall x y,Float32.to_bits x=Float32.to_bits y->x=y.
Proof. intros x y H;rewrite<-(Float32.of_to_bits x),<-(Float32.of_to_bits y);f_equal;exact H. Qed.
Lemma det_exact:FiveInv2Case.Contract.Det input=d.
Proof. apply bits_injective;vm_compute;reflexivity. Qed.
Lemma reject_false:FiveInv2Case.Contract.Reject input=false.
Proof. vm_compute;reflexivity. Qed.
Lemma result_zero:FiveInv2Case.Contract.Result input=Vint Int.zero.
Proof. vm_compute;reflexivity. Qed.
Lemma snapshot_disjoint:forall k,snapshot false k=input.
Proof. destruct k;reflexivity. Qed.
Definition rhs(f:Z->float32)(i:Z):float32:=
 if Z.eq_dec i 0 then Float32.div(f 3)d else if Z.eq_dec i 1 then Float32.div(Float32.neg(f 1))d else if Z.eq_dec i 2 then Float32.div(Float32.neg(f 2))d else Float32.div(f 0)d.
Lemma rhs_snapshot:forall alias k,(k<4)%nat->rhs(snapshot alias k)(Z.of_nat k)=output alias(Z.of_nat k).
Proof. intros alias k K;assert(k=0%nat\/k=1%nat\/k=2%nat\/k=3%nat)by lia;destruct H as[-> | [-> | [-> | ->]]];destruct alias;apply bits_injective;vm_compute;reflexivity. Qed.
Lemma reads_store_same:forall m b p f i x mf,Reads m b p 4 f->0<=i<4->
 Mem.store Mfloat32 m b(Ptrofs.unsigned p+4*i)(Vsingle x)=Some mf->Reads mf b p 4(update f i x).
Proof. intros m b p f i x mf[AL[NW RD]]I ST;repeat split;auto;intros j J;unfold update;destruct(Z.eq_dec j i)as[->|NE].
 - erewrite Mem.load_store_same by exact ST;reflexivity.
 - erewrite Mem.load_store_other;[apply RD;exact J|exact ST|right;cbn[size_chunk];lia]. Qed.
Lemma source_after_store:forall alias k m mf bo bi po pi,link alias bo bi po pi->Reads m bi pi 4(snapshot alias k)->(k<4)%nat->
 Mem.store Mfloat32 m bo(Ptrofs.unsigned po+4*Z.of_nat k)(Vsingle(output alias(Z.of_nat k)))=Some mf->Reads mf bi pi 4(snapshot alias(S k)).
Proof. intros alias k m mf bo bi po pi LINK RD K ST;destruct alias.
 - destruct LINK as[-> ->];cbn[snapshot];eapply reads_store_same;eauto;lia.
 - rewrite snapshot_disjoint in RD|-*;eapply reads_store_preserved;eauto;exact LINK. Qed.
Lemma output_bounds:forall alias i x,In(i,x)(outputs alias)->0<=i<4.
Proof. intros alias i x H;cbn[outputs]in H;repeat destruct H as[EQ|H];try contradiction;inversion EQ;lia. Qed.
Lemma output_nodup:forall alias,NoDup(map fst(outputs alias)).
Proof. intros;cbn[outputs];repeat constructor;simpl;intuition discriminate. Qed.
Lemma outputs_member:forall alias i,0<=i<4->In(i,output alias i)(outputs alias).
Proof. intros alias i I;assert(i=0\/i=1\/i=2\/i=3)by lia;destruct H as[-> | [-> | [-> | ->]]];unfold outputs;repeat first[left;reflexivity|right]. Qed.
Lemma written_cells:forall alias m bo po mf,Writes m bo(Ptrofs.unsigned po)(outputs alias)mf->forall i,0<=i<4->Mem.loadbytes mf bo(Ptrofs.unsigned po+4*i)4=Some(encode_val Mfloat32(Vsingle(output alias i))).
Proof. intros;eapply writes_bytes;[eassumption|apply output_nodup|apply outputs_member;assumption]. Qed.
Lemma written_reads:forall alias m bo po mf,Writes m bo(Ptrofs.unsigned po)(outputs alias)mf->WriteRegion m bo po 4->Reads mf bo po 4(output alias).
Proof. intros alias m bo po mf WR[AL[NW RP]];repeat split;auto;intros i I.
 pose proof(written_cells alias m bo po mf WR i I)as BY.
 pose proof(Mem.loadbytes_load Mfloat32 mf bo(Ptrofs.unsigned po+4*i)_ BY ltac:(change(4|Ptrofs.unsigned po+4*i);destruct AL as[k E];exists(k+i);lia))as LD.
 pose proof(decode_encode_val_general(Vsingle(output alias i))Mfloat32 Mfloat32)as DE;change(decode_val Mfloat32(encode_val Mfloat32(Vsingle(output alias i)))=Vsingle(output alias i))in DE;rewrite DE in LD;exact LD. Qed.
Lemma written_bytes:forall alias m bo po mf,Writes m bo(Ptrofs.unsigned po)(outputs alias)mf->Mem.loadbytes mf bo(Ptrofs.unsigned po)16=Some(encoded alias).
Proof. intros alias m bo po mf WR.
 pose proof(written_cells alias m bo po mf WR 0 ltac:(lia))as A.
 pose proof(written_cells alias m bo po mf WR 1 ltac:(lia))as B.
 pose proof(written_cells alias m bo po mf WR 2 ltac:(lia))as C.
 pose proof(written_cells alias m bo po mf WR 3 ltac:(lia))as D.
 replace(Ptrofs.unsigned po+4*0)with(Ptrofs.unsigned po)in A by lia.
 replace(Ptrofs.unsigned po+4*1)with(Ptrofs.unsigned po+4)in B by lia.
 replace(Ptrofs.unsigned po+4*2)with(Ptrofs.unsigned po+8)in C by lia.
 replace(Ptrofs.unsigned po+4*3)with(Ptrofs.unsigned po+12)in D by lia.
 assert(CD:Mem.loadbytes mf bo(Ptrofs.unsigned po+8)8=Some(encode_val Mfloat32(Vsingle(output alias 2))++encode_val Mfloat32(Vsingle(output alias 3)))).
 { replace 8 with(4+4)at 2 by lia;eapply Mem.loadbytes_concat;try exact C;try lia;replace(Ptrofs.unsigned po+8+4)with(Ptrofs.unsigned po+12)by lia;exact D. }
 assert(BCD:Mem.loadbytes mf bo(Ptrofs.unsigned po+4)12=Some(encode_val Mfloat32(Vsingle(output alias 1))++encode_val Mfloat32(Vsingle(output alias 2))++encode_val Mfloat32(Vsingle(output alias 3)))).
 { replace 12 with(4+8)by lia;eapply Mem.loadbytes_concat;try exact B;try lia;replace(Ptrofs.unsigned po+4+4)with(Ptrofs.unsigned po+8)by lia;exact CD. }
 unfold encoded;replace 16 with(4+12)by lia;eapply Mem.loadbytes_concat;eauto;lia. Qed.
