From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Values Memory Memdata.
From StabWarmSupport Require Import EntryTotal RotationTotal.
From StabCbmcAttempt001 Require Import ByteCopy RecheckArithmetic.
Import ListNotations.
Open Scope Z_scope.

Lemma first_four_word i bytes:
 firstn 4(encode_val Mint32(Vint i)++bytes)=encode_val Mint32(Vint i) /\
 skipn 4(encode_val Mint32(Vint i)++bytes)=bytes.
Proof.
 pose proof(encode_val_length Mint32(Vint i))as L.
 change(length(encode_val Mint32(Vint i))=4%nat)in L.
 rewrite <-L,firstn_app,firstn_all,skipn_app,skipn_all,Nat.sub_diag;cbn;rewrite app_nil_r;auto.
Qed.
Lemma decode_word i:decode_val Mint32(encode_val Mint32(Vint i))=Vint i.
Proof. exact(decode_encode_val_general(Vint i)Mint32 Mint32). Qed.
Lemma three_word_loads m b i j k:
 Mem.loadbytes m b 0 12=Some(encode_val Mint32(Vint i)++encode_val Mint32(Vint j)++encode_val Mint32(Vint k))->
 Mem.load Mint32 m b 0=Some(Vint i)/\Mem.load Mint32 m b 4=Some(Vint j)/\Mem.load Mint32 m b 8=Some(Vint k).
Proof.
 intros BYTES.
 destruct(loadbytes_first_split m b 0 4 8 _ BYTES ltac:(lia)ltac:(lia))as[A BC].
 destruct(first_four_word i(encode_val Mint32(Vint j)++encode_val Mint32(Vint k)))as[FI SI].
 change(Mem.loadbytes m b 0 4=Some(firstn 4(encode_val Mint32(Vint i)++encode_val Mint32(Vint j)++encode_val Mint32(Vint k))))in A.
 change(Mem.loadbytes m b 4 8=Some(skipn 4(encode_val Mint32(Vint i)++encode_val Mint32(Vint j)++encode_val Mint32(Vint k))))in BC.
 rewrite FI in A;rewrite SI in BC.
 destruct(loadbytes_first_split m b 4 4 4 _ BC ltac:(lia)ltac:(lia))as[B C].
 destruct(first_four_word j(encode_val Mint32(Vint k)))as[FJ SJ].
 change(Mem.loadbytes m b 4 4=Some(firstn 4(encode_val Mint32(Vint j)++encode_val Mint32(Vint k))))in B.
 change(Mem.loadbytes m b 8 4=Some(skipn 4(encode_val Mint32(Vint j)++encode_val Mint32(Vint k))))in C.
 rewrite FJ in B;rewrite SJ in C.
 split;[|split];erewrite <-decode_word;eapply Mem.loadbytes_load;eauto;first[exists 0;reflexivity|exists 1;reflexivity|exists 2;reflexivity].
Qed.
Theorem original_symbolic_output_loads m b x y:
 Mem.loadbytes m b 0 12=Some(entry_symbolic_bytes x y)->
 Mem.load Mint32 m b 0=Some(Vint(roll_bits y))/\
 Mem.load Mint32 m b 4=Some(Vint(pitch_bits x))/\Mem.load Mint32 m b 8=Some(Vint Int.zero).
Proof. apply three_word_loads. Qed.
Lemma original_concrete_output_bytes:entry_symbolic_bytes 2858 2858=witness_bytes.
Proof.
 destruct original_concrete_witness as[PH TH].
 unfold entry_symbolic_bytes,warm_rotation_bytes,witness_bytes;change(encode_val Mint32(Vint(roll_bits 2858))++encode_val Mint32(Vint(pitch_bits 2858))++encode_val Mint32(Vint Int.zero)=encode_val Mint32(Vint(Int.repr 2857))++encode_val Mint32(Vint(Int.repr(-2858)))++encode_val Mint32(Vint Int.zero)).
 rewrite PH,TH;reflexivity.
Qed.
Print Assumptions original_symbolic_output_loads.
Print Assumptions original_concrete_output_bytes.
