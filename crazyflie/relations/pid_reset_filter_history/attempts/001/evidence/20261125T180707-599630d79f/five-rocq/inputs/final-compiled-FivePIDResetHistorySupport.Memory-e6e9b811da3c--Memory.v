From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes.
From FivePIDSupport Require Import Contract.
From FivePIDResetSupport Require Import Copy ByteMemory Allocation.
Require FivePIDResetSupport.Call.
From FivePIDResetHistorySupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Local Arguments initial_distinct {m q} _.
Local Arguments initial_writable {m q} _ b n _.
Local Arguments initial_a {m q} _.
Local Arguments initial_b {m q} _.
Lemma p8_unsigned:Ptrofs.unsigned p8=8.
Proof. vm_compute;reflexivity. Qed.
Lemma packet_length:forall history,length(packet history)=112%nat.
Proof. destruct history;vm_compute;reflexivity. Qed.
Lemma packet_initialized:forall history,Forall(fun mv=>exists c,mv=Byte c)(packet history).
Proof. destruct history;vm_compute;repeat first[apply Forall_cons|apply Forall_nil|solve[eexists;reflexivity]]. Qed.
Lemma packet_float_slice:forall history j,(j<23)%nat->
 firstn 4(skipn(8+4*j)%nat(packet history))=encode_val Mfloat32(Vsingle(initial history j)).
Proof. intros history j J;destruct history;do 23(destruct j as[|j];[vm_compute;reflexivity|]);lia. Qed.
Lemma packet_flag_slice:forall history,firstn 1(skipn 100(packet history))=encode_val Mbool(Vint Int.one).
Proof. destruct history;vm_compute;reflexivity. Qed.
Theorem packet_field_bytes:forall history m b,Mem.loadbytes m b 0 112=Some(packet history)->forall j,(j<23)%nat->
 Mem.loadbytes m b(8+P.float_offset j)4=Some(encode_val Mfloat32(Vsingle(initial history j))).
Proof. intros history m b READ j J;pose proof(loadbytes_slice m b 0 112(packet history)(8+4*Z.of_nat j)4 READ ltac:(lia)ltac:(lia)ltac:(lia))as SL.
 change(Mem.loadbytes m b(8+4*Z.of_nat j)4=Some(firstn 4(skipn(Z.to_nat(8+4*Z.of_nat j))(packet history))))in SL.
 replace(Z.to_nat(8+4*Z.of_nat j))with(8+4*j)%nat in SL by lia;rewrite(packet_float_slice history j J)in SL;exact SL. Qed.
Theorem packet_field_load:forall history m b,Mem.loadbytes m b 0 112=Some(packet history)->forall j,(j<23)%nat->
 Mem.load Mfloat32 m b(8+P.float_offset j)=Some(Vsingle(initial history j)).
Proof. intros history m b READ j J;pose proof(packet_field_bytes history m b READ j J)as BY.
 pose proof(Mem.loadbytes_load Mfloat32 m b(8+P.float_offset j)_ BY ltac:(change(4|8+4*Z.of_nat j);exists(2+Z.of_nat j);lia))as LD;pose proof(decode_encode_val_general(Vsingle(initial history j))Mfloat32 Mfloat32)as DE;change(decode_val Mfloat32(encode_val Mfloat32(Vsingle(initial history j)))=Vsingle(initial history j))in DE;rewrite DE in LD;exact LD. Qed.
Theorem packet_flag_load:forall history m b,Mem.loadbytes m b 0 112=Some(packet history)->Mem.load Mbool m b 100=Some(Vint Int.one).
Proof. intros history m b READ;pose proof(loadbytes_slice m b 0 112(packet history)100 1 READ ltac:(lia)ltac:(lia)ltac:(lia))as SL.
 change(Mem.loadbytes m b 100 1=Some(firstn 1(skipn 100(packet history))))in SL;rewrite(packet_flag_slice history)in SL.
 pose proof(Mem.loadbytes_load Mbool m b 100 _ SL ltac:(change(1|100);exists 100;lia))as LD;pose proof(decode_encode_val_general(Vint Int.one)Mbool Mbool)as DE;change(decode_val Mbool(encode_val Mbool(Vint Int.one))=Vint Int.one)in DE;rewrite DE in LD;exact LD. Qed.
Theorem packet_reset_memory:forall history m b,Mem.loadbytes m b 0 112=Some(packet history)->Mem.range_perm m b 0 112 Cur Writable->R.ResetMemory m b p8.
Proof. intros history m b READ WR;constructor.
 - change(0<=8/\8+96<=18446744073709551615);lia.
 - change(Mem.range_perm m b 8 104 Cur Writable);intros z Z;apply WR;lia.
 - change(4|8);exists 2;lia. Qed.
Theorem packet_pid_memory:forall history m b,Mem.loadbytes m b 0 112=Some(packet history)->Mem.range_perm m b 0 112 Cur Writable->F.PidMemory m b p8(initial history).
Proof. intros history m b READ WR;constructor.
 - change(0<=8/\8+96<=18446744073709551615);lia.
 - intros j J;change(Mem.load Mfloat32 m b(8+P.float_offset j)=Some(Vsingle(initial history j)));eapply packet_field_load;eauto.
 - intros j J;change(Mem.valid_access m Mfloat32 b(8+P.float_offset j)Writable);split;[intros z Z;apply WR;cbn[size_chunk]in Z;unfold P.float_offset in Z;lia|change(4|8+4*Z.of_nat j);exists(2+Z.of_nat j);lia].
 - change(Mem.load Mbool m b 100=Some(Vint Int.one));eapply packet_flag_load;eauto.
 - change(Mem.valid_access m Mbool b 100 Writable);eapply byte_access;[exact WR|lia]. Qed.
Definition Ranges(m:mem)(q:Layout):Prop:=forall b n,In(b,n)(buffers q)->Mem.range_perm m b 0 n Cur Writable.
Lemma initial_ranges:forall m q,Admissible m q->Ranges m q.
Proof. intros m q H;exact(initial_writable H). Qed.
Lemma buffers_positive:forall q b n,In(b,n)(buffers q)->0<n.
Proof. intros q b n IN;cbn[buffers In]in IN;repeat destruct IN as[EQ|IN];try contradiction;injection EQ as<- <-;lia. Qed.
Lemma initial_valid:forall m q,Admissible m q->forall b n,In(b,n)(buffers q)->Mem.valid_block m b.
Proof. intros m q H b n IN;eapply range_valid;[exact(initial_writable H b n IN)|eapply buffers_positive;eauto]. Qed.
Ltac separated H ix jx:=lazymatch type of H with Admissible _ ?q=>eapply different_nth with(xs:=map fst(buffers q))(i:=ix)(j:=jx);[exact(initial_distinct H)|reflexivity|reflexivity|lia]end.
Theorem initial_objects:forall m q,Admissible m q->F.PidMemory m(pid_a q)p8(initial false)/\F.PidMemory m(pid_b q)p8(initial true).
Proof. intros m q H;split;eapply packet_pid_memory;[exact(initial_a H)|exact(initial_writable H(pid_a q)112 ltac:(cbn[buffers In];auto 20))|exact(initial_b H)|exact(initial_writable H(pid_b q)112 ltac:(cbn[buffers In];auto 20))]. Qed.
Print Assumptions packet_pid_memory.
Print Assumptions initial_objects.

Lemma pid_valid:forall m b snap,F.PidMemory m b p8 snap->Mem.valid_block m b.
Proof. intros m b snap M;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact(F.pid_write _ _ _ _ M 0%nat ltac:(lia))|constructor]. Qed.
Lemma range_reset_memory:forall m b,Mem.range_perm m b 0 112 Cur Writable->R.ResetMemory m b p8.
Proof. intros m b WR;constructor;[change(0<=8/\8+96<=18446744073709551615);lia|change(Mem.range_perm m b 8 104 Cur Writable);intros z Z;apply WR;lia|change(4|8);exists 2;lia]. Qed.
Lemma initial_reset_field:forall history j,In j[1%nat;2%nat;3%nat;4%nat]->initial history j=R.reset_value Float32.zero j.
Proof. intros history j IN;destruct IN as[<-|[<-|[<-|[<-|BAD]]]];try contradiction;reflexivity. Qed.
Theorem reset_same_object:forall history m mf b,F.PidMemory m b p8(initial history)->R.Post m b p8 Float32.zero Vundef mf->F.PidMemory mf b p8(initial history).
Proof. intros history m mf b M POST;constructor.
 - exact(F.pid_offset _ _ _ _ M).
 - intros j J;destruct(in_dec Nat.eq_dec j[1%nat;2%nat;3%nat;4%nat])as[IN|NOT].
 + rewrite(initial_reset_field history j IN);exact(R.post_fields _ _ _ _ _ _ POST j IN).
 + rewrite(R.post_load_frame _ _ _ _ _ _ POST Mfloat32 b(P.base p8+P.float_offset j)(pid_valid m b(initial history)M)ltac:(unfold R.Outside;right;cbn[size_chunk];cbn[In]in NOT;unfold P.float_offset;lia));exact(F.pid_load _ _ _ _ M j J).
 - intros j J;apply(R.post_access _ _ _ _ _ _ POST);exact(F.pid_write _ _ _ _ M j J).
 - rewrite(R.post_load_frame _ _ _ _ _ _ POST Mbool b(P.base p8+92)(pid_valid m b(initial history)M)ltac:(unfold R.Outside;right;right;lia));exact(F.pid_enable _ _ _ _ M).
 - apply(R.post_access _ _ _ _ _ _ POST);exact(F.pid_enable_write _ _ _ _ M). Qed.
Theorem reset_other_object:forall m mf target actual b snap,F.PidMemory m b p8 snap->R.Post m target p8 actual Vundef mf->b<>target->F.PidMemory mf b p8 snap.
Proof. intros m mf target actual b snap M POST NE;constructor.
 - exact(F.pid_offset _ _ _ _ M).
 - intros j J;rewrite(R.post_load_frame _ _ _ _ _ _ POST Mfloat32 b(P.base p8+P.float_offset j)(pid_valid m b snap M)ltac:(left;exact NE));exact(F.pid_load _ _ _ _ M j J).
 - intros j J;apply(R.post_access _ _ _ _ _ _ POST);exact(F.pid_write _ _ _ _ M j J).
 - rewrite(R.post_load_frame _ _ _ _ _ _ POST Mbool b(P.base p8+92)(pid_valid m b snap M)ltac:(left;exact NE));exact(F.pid_enable _ _ _ _ M).
 - apply(R.post_access _ _ _ _ _ _ POST);exact(F.pid_enable_write _ _ _ _ M). Qed.
Theorem reset_pair_post:forall m q,Admissible m q->forall ma mb,
 R.Returns(pid_a q)p8 Float32.zero m Vundef ma->R.Returns(pid_b q)p8 Float32.zero ma Vundef mb->
 F.PidMemory mb(pid_a q)p8(initial false)/\F.PidMemory mb(pid_b q)p8(initial true).
Proof. intros m q H ma mb RA RB;destruct(initial_objects m q H)as[A B].
 assert(PA:R.Post m(pid_a q)p8 Float32.zero Vundef ma).
 { eapply FivePIDResetSupport.Call.reset_all_returns;[apply range_reset_memory;exact(initial_writable H(pid_a q)112 ltac:(cbn[buffers In];auto 20))|exact RA]. }
 assert(BMA:F.PidMemory ma(pid_b q)p8(initial true))by(eapply reset_other_object;[exact B|exact PA|separated H 1%nat 0%nat]).
 assert(AMA:F.PidMemory ma(pid_a q)p8(initial false))by(eapply reset_same_object;eauto).
 assert(PB:R.Post ma(pid_b q)p8 Float32.zero Vundef mb).
 { eapply FivePIDResetSupport.Call.reset_all_returns;[apply range_reset_memory;eapply post_range;[exact PA|exact(initial_writable H(pid_b q)112 ltac:(cbn[buffers In];auto 20))]|exact RB]. }
 split;[eapply reset_other_object;[exact AMA|exact PB|separated H 0%nat 1%nat]|eapply reset_same_object;[exact BMA|exact PB]]. Qed.
Print Assumptions reset_pair_post.
