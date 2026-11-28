From Stdlib Require Import ZArith Lia Bool Reals Lra.
From Flocq.Core Require Import Core.
From Flocq.IEEE754 Require Import Binary Bits.
From compcert Require Import Coqlib Integers Floats Values.
From FivePIDSupport Require Import Contract BitExpressions.
Local Open Scope Z_scope.
Local Transparent Float32.to_bits.
Lemma finite_encoding:forall x,finite32 x->exists a,
 0<=a<2139095040 /\bits_of_b32 x=(if Bsign 24 128 x then 2147483648+a else a).
Proof.
 intros x FIN;destruct x as[s|s|s p NP|s mx ex CAN];try discriminate FIN.
 - exists 0;split;[lia|];destruct s;reflexivity.
 - pose proof CAN as BOUND;unfold SpecFloat.bounded in BOUND;apply andb_true_iff in BOUND;destruct BOUND as[C E].
   unfold SpecFloat.canonical_mantissa in C;rewrite Zpos_digits2_pos in C;apply Zeq_bool_eq in C.
   apply Z.leb_le in E.
   assert(EX:(-149<=ex /\ex<=104)%Z).
   { unfold SpecFloat.fexp,FLT_exp,SpecFloat.emin in C;cbn in E;lia. }
   assert(MX:(Z.pos mx<16777216)%Z).
   { change(Z.pos mx<2^24)%Z;apply(Zpower_gt_Zdigits radix2 24(Z.pos mx));unfold SpecFloat.fexp,FLT_exp,SpecFloat.emin in C;lia. }
   unfold bits_of_b32,bits_of_binary_float.
   destruct(Zle_bool 0(Z.pos mx-2^23))eqn:MM.
   + apply Z.leb_le in MM.
     exists((ex+150)*8388608+(Z.pos mx-8388608));split;[change(0<=(ex+150)*8388608+(Z.pos mx-8388608)<2139095040);lia|].
     unfold join_bits;rewrite Z.shiftl_mul_pow2 by lia;destruct s.
     * change((256+(ex - -149 + 1))*8388608+(Z.pos mx-8388608)=2147483648+((ex+150)*8388608+(Z.pos mx-8388608)));ring.
     * change((0+(ex - -149 + 1))*8388608+(Z.pos mx-8388608)=((ex+150)*8388608+(Z.pos mx-8388608)));ring.
   + apply Z.leb_gt in MM;exists(Z.pos mx);split;[change(Z.pos mx-8388608<0)in MM;lia|].
     unfold join_bits;rewrite Z.shiftl_mul_pow2 by lia;destruct s.
     * change((256+0)*8388608+Z.pos mx=2147483648+Z.pos mx);ring.
     * change((0+0)*8388608+Z.pos mx=Z.pos mx);ring.
Qed.
Lemma finite_unsigned_bits:forall x,finite32 x->exists a,
 0<=a<2139095040 /\Int.unsigned(Float32.to_bits x)=(if Bsign 24 128 x then 2147483648+a else a).
Proof.
 intros x FIN;destruct(finite_encoding x FIN)as[a[RANGE BITS]];exists a;split;[exact RANGE|].
 unfold Float32.to_bits;rewrite Int.unsigned_repr;[exact BITS|].
 rewrite BITS;destruct(Bsign 24 128 x);[change(0<=2147483648+a<=4294967295)|change(0<=a<=4294967295)];lia.
Qed.
Lemma finite_mask_bits:forall x,finite32 x->
 (0<=Int.unsigned(Int.and(Float32.to_bits x)(Int.repr 2147483647))<2139095040)%Z.
Proof.
 intros x FIN;destruct(finite_unsigned_bits x FIN)as[a[RANGE BITS]].
 replace(Int.repr 2147483647)with(Int.repr(two_p 31-1))by reflexivity.
 rewrite <-Int.zero_ext_and by lia;rewrite Int.zero_ext_mod by(change(0<=31<32);lia).
 rewrite BITS;change(0<=(if Bsign 24 128 x then 2147483648+a else a)mod 2147483648<2139095040).
 destruct(Bsign 24 128 x);[replace(2147483648+a)with(a+1*2147483648)by lia;rewrite Z_mod_plus_full|];rewrite Z.mod_small by lia;exact RANGE.
Qed.
Theorem finite_nan_guard:forall x,finite32 x->nan_value x=Vint Int.zero.
Proof.
 intros x FIN;pose proof(finite_mask_bits x FIN)as RANGE.
 unfold nan_value;unfold Int.cmpu;cbn;unfold Int.ltu.
 rewrite Int.unsigned_repr by(change(0<=2139095040<=4294967295);lia).
 rewrite zlt_false by lia;reflexivity.
Qed.
Print Assumptions finite_nan_guard.

Theorem finite_sign_bits:forall x,finite32 x->sign_bits x=if Bsign 24 128 x then Int.one else Int.zero.
Proof.
 intros x FIN;destruct(finite_unsigned_bits x FIN)as[a[RANGE BITS]].
 unfold sign_bits;change(Int.shru(Float32.to_bits x)(Int.repr(Int.zwordsize-1))=if Bsign 24 128 x then Int.one else Int.zero).
 rewrite Int.shru_lt_zero.
 assert(SG:Int.lt(Float32.to_bits x)Int.zero=Bsign 24 128 x).
 { unfold Int.lt;rewrite Int.signed_zero;unfold Int.signed;rewrite BITS.
   destruct(Bsign 24 128 x).
   - change((if zlt(if zlt(2147483648+a)2147483648 then 2147483648+a else 2147483648+a-4294967296)0 then true else false)=true).
     rewrite(@zlt_false Z (2147483648+a)2147483648 (2147483648+a)(2147483648+a-4294967296))by lia;rewrite zlt_true by lia;reflexivity.
   - change((if zlt(if zlt a 2147483648 then a else a-4294967296)0 then true else false)=false).
     rewrite(@zlt_true Z a 2147483648 a(a-4294967296))by lia;rewrite zlt_false by lia;reflexivity. }
 rewrite SG;reflexivity.
Qed.
Theorem finite_sign_real:forall x,finite32 x->
 if Bsign 24 128 x then (real32 x<=0)%R else(0<=real32 x)%R.
Proof.
 intros x FIN;destruct x as[s|s|s p NP|s mx ex CAN];try discriminate FIN.
 - destruct s;change(0<=0)%R;lra.
 - destruct s.
   + change(IZR(-Z.pos mx)*bpow radix2 ex<=0)%R;rewrite opp_IZR.
     assert(P:(0<IZR(Z.pos mx))%R)by(apply IZR_lt;lia);pose proof(bpow_gt_0 radix2 ex);nra.
   + change(0<=IZR(Z.pos mx)*bpow radix2 ex)%R.
     assert(P:(0<IZR(Z.pos mx))%R)by(apply IZR_lt;lia);pose proof(bpow_gt_0 radix2 ex);nra.
Qed.
Local Transparent Float32.cmp.
Theorem finite_cmp_lt:forall x y,finite32 x->finite32 y->
 (Float32.cmp Clt x y=true <->(real32 x<real32 y)%R).
Proof.
 intros x y FX FY;unfold Float32.cmp,Float32.compare.
 rewrite(Bcompare_correct 24 128 x y FX FY).
 change(cmp_of_comparison Clt(Some(Rcompare(real32 x)(real32 y)))=true<->(real32 x<real32 y)%R).
 destruct(Rcompare_spec(real32 x)(real32 y));cbn;split;intro RES;try reflexivity;try discriminate;lra.
Qed.
Print Assumptions finite_sign_bits.
Print Assumptions finite_cmp_lt.
