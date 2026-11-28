From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Cstrategy Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FivePaparazziGetTransportDelay Require Import Source.
From FivePaparazziUpdateMedianFilterFSupport Require Import MedianPrefix Certified InternalCall.
From FivePaparazziGetTransportDelaySupport Require Import Inputs.
Import ListNotations.
Local Open Scope Z_scope.
Definition Ptr := Evalof(Evar Source._td(tptr TD))(tptr TD).
Definition Obj := Evalof(Ederef Ptr TD)TD.
Definition Field(id:ident)(ty:type):=Efield Obj id ty.
Definition Read(id:ident)(ty:type):=Evalof(Field id ty)ty.
Definition W:=Read Source._write_index tuchar.
Definition D:=Read Source._delay_samples tuchar.
Definition Buf:=Read Source._buffer(tarray tfloat 20).
Definition R:=Evalof(Evar Source._read_index tuchar)tuchar.
Definition Lit(z:Z) : expr := (Eval(Vint(Int.repr z))tint).
Definition Index:=Ebinop Omod(Ebinop Osub(Ebinop Osub(Ebinop Oadd W(Lit 20)tint)D tint)(Lit 1)tint)(Lit 20)tint.
Definition Assign:=Eassign(Evar Source._read_index tuchar)Index tuchar.
Definition Return:=Evalof(Ederef(Ebinop Oadd Buf R(tptr tfloat))tfloat)tfloat.
Lemma source_body : fn_body Source.f_get_transport_delay=Ssequence(Sdo Assign)(Sreturn(Some Return)).
Proof. reflexivity. Qed.
Definition index_value(w d:Z):int:=
 Int.zero_ext 8(Int.mods(Int.sub(Int.sub(Int.add(Int.repr w)(Int.repr 20))(Int.repr d))(Int.repr 1))(Int.repr 20)).
Definition mathematical_index(w d:Z):Z:=(w+19-d) mod 20.
Lemma bounded_cases : forall z:Z,0<=z<=20 ->
 z=0 \/ z=1 \/ z=2 \/ z=3 \/ z=4 \/ z=5 \/ z=6 \/ z=7 \/ z=8 \/ z=9 \/ z=10 \/ z=11 \/ z=12 \/ z=13 \/ z=14 \/ z=15 \/ z=16 \/ z=17 \/ z=18 \/ z=19 \/ z=20.
Proof. intros;lia. Qed.
Ltac cases20 z := let C:=fresh in assert(C:0<=z<=20)by(unfold SafeRing,Ring in *;intuition lia);apply bounded_cases in C;repeat match goal with H:_ \/ _|-_=>destruct H end;subst z.
Lemma index_value_safe : forall w d,SafeRing w d ->
 index_value w d=Int.repr(mathematical_index w d) /\ 0<=mathematical_index w d<20.
Proof.
 intros w d SAFE;cases20 w;cases20 d;
 try solve[unfold SafeRing,Ring in SAFE;intuition lia];vm_compute;intuition discriminate.
Qed.
Lemma exceptional_index : index_value 0 20=Int.repr 255.
Proof. vm_compute;reflexivity. Qed.
Lemma object_read : forall e m bp b ofs,
 e!Source._td=Some(bp,tptr TD) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m Obj=Some(Vptr b ofs).
Proof.
 intros e m bp b ofs E LD;unfold Obj,Ptr;cbn[pure_rval pure_lval];rewrite E;repeat rewrite dec_eq_true.
 assert(A:Cexec.do_deref_loc ge quiet_world(tptr TD)m bp Ptrofs.zero Full=Some(quiet_world,E0,Vptr b ofs)).
 { apply Cexec.do_deref_loc_complete;[|constructor];eapply deref_loc_value;[reflexivity|reflexivity|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[exact LD|change(8<=18446744073709551616);lia]. }
 rewrite A;reflexivity.
Qed.
Lemma offset84 : forall ofs delta,0<=delta<84 -> Ptrofs.unsigned ofs+84<=Ptrofs.modulus ->
 Ptrofs.unsigned(Ptrofs.add ofs(Ptrofs.repr delta))=Ptrofs.unsigned ofs+delta.
Proof.
 intros ofs delta D B;rewrite Ptrofs.add_unsigned.
 rewrite(Ptrofs.unsigned_repr delta ltac:(change(0<=delta<=18446744073709551615);lia)).
 rewrite Ptrofs.unsigned_repr;[reflexivity|].
 pose proof(Ptrofs.unsigned_range ofs);change(0<=Ptrofs.unsigned ofs+delta<=18446744073709551615);change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.
Lemma field_read : forall e m bp b ofs id delta z,
 (id=Source._write_index /\ delta=1) \/ (id=Source._delay_samples /\ delta=0) ->
 e!Source._td=Some(bp,tptr TD) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+84<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+delta)=Some(Vint z) ->
 pure_rval ge e m(Read id tuchar)=Some(Vint z).
Proof.
 intros e m bp b ofs id delta z KIND E PTR B LD.
 assert(L:pure_lval ge e m(Field id tuchar)=Some(b,Ptrofs.add ofs(Ptrofs.repr delta),Full)).
 { destruct KIND as[[-> ->]|[-> ->]].
   - change((match pure_rval ge e m Obj with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 1),Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr 1),Full));rewrite(object_read e m bp b ofs E PTR);reflexivity.
   - change((match pure_rval ge e m Obj with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 0),Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr 0),Full));rewrite(object_read e m bp b ofs E PTR);reflexivity. }
 change((match pure_lval ge e m(Field id tuchar)with Some(bb,p,bf)=>match Cexec.do_deref_loc ge quiet_world tuchar m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vint z)).
 rewrite L;cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tuchar noattr].
 assert(DEL:0<=delta<84)by(destruct KIND as[[_ ->]|[_ ->]];lia).
 rewrite(offset84 ofs delta DEL B),zle_true;[rewrite LD;reflexivity|].
 change(Ptrofs.unsigned ofs+delta+1<=18446744073709551616);change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.
Lemma index_eval : forall e m w d,
 pure_rval ge e m W=Some(Vint(Int.repr w)) ->
 pure_rval ge e m D=Some(Vint(Int.repr d)) ->
 pure_rval ge e m Index=Some(Vint(Int.mods(Int.sub(Int.sub(Int.add(Int.repr w)(Int.repr 20))(Int.repr d))(Int.repr 1))(Int.repr 20))).
Proof.
 intros e m w d EW ED;unfold Index,Lit;cbn[pure_rval typeof];rewrite EW,ED.
 set(num:=Int.sub(Int.sub(Int.add(Int.repr w)(Int.repr 20))(Int.repr d))(Int.repr 1)).
 change((if Int.eq(Int.repr 20)Int.zero || (Int.eq num (Int.repr Int.min_signed) && Int.eq(Int.repr 20)Int.mone) then None else Some(Vint(Int.mods num(Int.repr 20))))=Some(Vint(Int.mods num(Int.repr 20)))).
 change(Int.eq(Int.repr 20)Int.zero)with false;change(Int.eq(Int.repr 20)Int.mone)with false.
 rewrite andb_false_r;reflexivity.
Qed.
Lemma assign_eval : forall e m mf br w d,
 e!Source._read_index=Some(br,tuchar) ->
 pure_rval ge e m W=Some(Vint(Int.repr w)) -> pure_rval ge e m D=Some(Vint(Int.repr d)) ->
 Mem.store Mint8unsigned m br 0(Vint(index_value w d))=Some mf ->
 atomic_eval ge e m Assign=Some(Vint(index_value w d),mf).
Proof.
 intros e m mf br w d E EW ED ST;unfold Assign;cbn[atomic_eval pure_lval];rewrite E;rewrite !dec_eq_true.
 rewrite(index_eval e m w d EW ED);unfold commit.
 change((match Cexec.do_assign_loc ge quiet_world tuchar m br Ptrofs.zero Full(Vint(index_value w d))with Some(_,_,mm,vv)=>Some(vv,mm)|_=>None end)=Some(Vint(index_value w d),mf)).
 assert(A:Cexec.do_assign_loc ge quiet_world tuchar m br Ptrofs.zero Full(Vint(index_value w d))=Some(quiet_world,E0,mf,Vint(index_value w d))).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(1<=18446744073709551616);lia]. }
 rewrite A;reflexivity.
Qed.
Lemma buffer_base : forall e m bp b ofs,
 e!Source._td=Some(bp,tptr TD) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m Buf=Some(Vptr b(Ptrofs.add ofs(Ptrofs.repr 4))).
Proof.
 intros e m bp b ofs E PTR.
 assert(L:pure_lval ge e m(Field Source._buffer(tarray tfloat 20))=Some(b,Ptrofs.add ofs(Ptrofs.repr 4),Full)).
 { change((match pure_rval ge e m Obj with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 4),Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr 4),Full));rewrite(object_read e m bp b ofs E PTR);reflexivity. }
 change((match pure_lval ge e m(Field Source._buffer(tarray tfloat 20))with Some(bb,p,bf)=>match Cexec.do_deref_loc ge quiet_world(tarray tfloat 20)m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vptr b(Ptrofs.add ofs(Ptrofs.repr 4)))).
 rewrite L;reflexivity.
Qed.
Lemma return_eval : forall e m bp br b ofs z f,
 e!Source._td=Some(bp,tptr TD) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 e!Source._read_index=Some(br,tuchar) -> Mem.load Mint8unsigned m br 0=Some(Vint(Int.repr z)) ->
 Ptrofs.unsigned ofs+84<=Ptrofs.modulus -> 0<=z<20 ->
 Mem.load Mfloat32 m b(Ptrofs.unsigned ofs+4+4*z)=Some(Vsingle f) ->
 pure_rval ge e m Return=Some(Vsingle f).
Proof.
 intros e m bp br b ofs z f EP PTR ER RI B Z LD.
 assert(RR:pure_rval ge e m R=Some(Vint(Int.repr z)))by(eapply local_scalar_read;[exact ER|reflexivity|reflexivity|exact RI]).
 assert(LV:pure_lval ge e m(Ederef(Ebinop Oadd Buf R(tptr tfloat))tfloat)=Some(b,Ptrofs.add(Ptrofs.add ofs(Ptrofs.repr 4))(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z))),Full)).
 { change((match(match pure_rval ge e m Buf,pure_rval ge e m R with Some v,Some w=>sem_binary_operation ge Oadd v(tarray tfloat 20)w tuchar m|_,_=>None end)with Some(Vptr bb p)=>Some(bb,p,Full)|_=>None end)=Some(b,Ptrofs.add(Ptrofs.add ofs(Ptrofs.repr 4))(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z))),Full)).
   rewrite(buffer_base e m bp b ofs EP PTR),RR;reflexivity. }
 unfold Return;change((match pure_lval ge e m(Ederef(Ebinop Oadd Buf R(tptr tfloat))tfloat)with Some(bb,p,bf)=>match Cexec.do_deref_loc ge quiet_world tfloat m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vsingle f));rewrite LV.
 assert(SCALE:Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z))=Ptrofs.repr(4*z)).
 { unfold Ptrofs.of_ints;rewrite Int.signed_repr by(change(-2147483648<=z<=2147483647);lia).
   unfold Ptrofs.mul;rewrite(Ptrofs.unsigned_repr z ltac:(change(0<=z<=18446744073709551615);lia));reflexivity. }
 change((match Cexec.do_deref_loc ge quiet_world tfloat m b(Ptrofs.add(Ptrofs.add ofs(Ptrofs.repr 4))(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z))))Full with Some(_,_,v)=>Some v|_=>None end)=Some(Vsingle f)).
 rewrite SCALE,Ptrofs.add_assoc.
 assert(ADD:Ptrofs.add(Ptrofs.repr 4)(Ptrofs.repr(4*z))=Ptrofs.repr(4+4*z)).
 { unfold Ptrofs.add;rewrite(Ptrofs.unsigned_repr(4*z)ltac:(change(0<=4*z<=18446744073709551615);lia));reflexivity. }
 rewrite ADD;cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tfloat noattr].
 rewrite(offset84 ofs(4+4*z)ltac:(lia)B),zle_true.
 - replace(Ptrofs.unsigned ofs+(4+4*z))with(Ptrofs.unsigned ofs+4+4*z)by lia;rewrite LD;reflexivity.
 - change(Ptrofs.unsigned ofs+(4+4*z)+4<=18446744073709551616);change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.
Print Assumptions index_value_safe.
Print Assumptions assign_eval.
Print Assumptions return_eval.
