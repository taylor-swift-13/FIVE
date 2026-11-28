From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From PaparazziMeanI Require Import Source Execution.
From MeanISupport Require Import MeanCore.
Import ListNotations.
Local Open Scope Z_scope.

Lemma small_unsigned:forall z,0<=z<=256 ->Int.unsigned(Int.repr z)=z.
Proof. intros;apply Int.unsigned_repr;change(0<=z<=4294967295);lia. Qed.
Lemma bool_value:forall m b,bool_val(Val.of_bool b)tint m=Some b.
Proof. destruct b;reflexivity. Qed.
Lemma zero_test_read:forall e m bn n,
 e!Source._n_elements=Some(bn,tuint)->Mem.load Mint32 m bn 0=Some(Vint(Int.repr n))->0<=n<=256->
 pure_rval ge e m ZeroTest=Some(Val.of_bool(Z.eqb n 0)).
Proof.
 intros e m bn n EN LN HN.
 assert(RN:pure_rval ge e m N=Some(Vint(Int.repr n)))by(eapply local_read;eauto;reflexivity).
 unfold ZeroTest,Lit;cbn[pure_rval];fold N;rewrite RN.
 change(Some(Val.of_bool(Int.eq(Int.repr n)Int.zero))=Some(Val.of_bool(Z.eqb n 0))).
 unfold Int.eq;rewrite(small_unsigned n HN);unfold zeq;destruct(Z.eq_dec n 0);subst;rewrite ?Z.eqb_refl;try reflexivity.
 assert(EQ:Z.eqb n 0=false)by(apply Z.eqb_neq;assumption);rewrite EQ;reflexivity.
Qed.
Lemma loop_test_read:forall e m bn bi n k,
 e!Source._n_elements=Some(bn,tuint)->e!Source._i=Some(bi,tuint)->
 Mem.load Mint32 m bn 0=Some(Vint(Int.repr n))->Mem.load Mint32 m bi 0=Some(Vint(Int.repr k))->
 0<=n<=256->0<=k<=256->
 pure_rval ge e m Test=Some(Val.of_bool(Z.ltb k n)).
Proof.
 intros e m bn bi n k EN EI LN LI HN HK.
 assert(RN:pure_rval ge e m N=Some(Vint(Int.repr n)))by(eapply local_read;eauto;reflexivity).
 assert(RI:pure_rval ge e m I=Some(Vint(Int.repr k)))by(eapply local_read;eauto;reflexivity).
 unfold Test;change((match pure_rval ge e m I,pure_rval ge e m N with Some v,Some w=>sem_binary_operation ge Olt v tuint w tuint m|_,_=>None end)=Some(Val.of_bool(Z.ltb k n))).
 rewrite RN,RI;change(Some(Val.of_bool(Int.ltu(Int.repr k)(Int.repr n)))=Some(Val.of_bool(Z.ltb k n))).
 unfold Int.ltu;rewrite(small_unsigned n HN),(small_unsigned k HK);unfold zlt;destruct(Z_lt_dec k n).
 - assert(LT:Z.ltb k n=true)by(apply Z.ltb_lt;assumption);rewrite LT;reflexivity.
 - assert(LT:Z.ltb k n=false)by(apply Z.ltb_ge;lia);rewrite LT;reflexivity.
Qed.
Lemma array_read:forall e m bp bi b ofs k n x,
 e!Source._array=Some(bp,PtrTy)->e!Source._i=Some(bi,tuint)->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs)->Mem.load Mint32 m bi 0=Some(Vint(Int.repr k))->
 0<=k<n->n<=256->Ptrofs.unsigned ofs+4*n<=Ptrofs.modulus->
 Mem.load Mint32 m b(Ptrofs.unsigned ofs+4*k)=Some(Vint x)->
 pure_rval ge e m Read=Some(Vint x).
Proof.
 intros e m bp bi b ofs k n x EP EI LP LI HK HN NW LD.
 assert(RP:pure_rval ge e m P=Some(Vptr b ofs))by(eapply local_read;eauto;reflexivity).
 assert(RI:pure_rval ge e m I=Some(Vint(Int.repr k)))by(eapply local_read;eauto;reflexivity).
 assert(SCALE:Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_intu(Int.repr k))=Ptrofs.repr(4*k)).
 { unfold Ptrofs.of_intu;rewrite(small_unsigned k ltac:(lia));unfold Ptrofs.mul;rewrite(Ptrofs.unsigned_repr k ltac:(change(0<=k<=18446744073709551615);lia));reflexivity. }
 assert(ADDR:Ptrofs.unsigned(Ptrofs.add ofs(Ptrofs.repr(4*k)))=Ptrofs.unsigned ofs+4*k).
 { rewrite Ptrofs.add_unsigned,(Ptrofs.unsigned_repr(4*k)ltac:(change(0<=4*k<=18446744073709551615);lia)),Ptrofs.unsigned_repr;[reflexivity|].
   pose proof(Ptrofs.unsigned_range ofs);change(0<=Ptrofs.unsigned ofs+4*k<=18446744073709551615);change Ptrofs.modulus with 18446744073709551616 in NW;lia. }
 unfold Read;change((match(match pure_rval ge e m P,pure_rval ge e m I with Some v,Some w=>sem_binary_operation ge Oadd v PtrTy w tuint m|_,_=>None end)with Some(Vptr bb pos)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world tint m bb pos Full with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vint x)).
 rewrite RP,RI;change((match Cexec.do_deref_loc ge PureDenotation.quiet_world tint m b(Ptrofs.add ofs(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_intu(Int.repr k))))Full with Some(_,_,v)=>Some v|_=>None end)=Some(Vint x)).
 rewrite SCALE;cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tint noattr].
 rewrite ADDR,zle_true;[rewrite LD;reflexivity|change(Ptrofs.unsigned ofs+4*k+4<=18446744073709551616);change Ptrofs.modulus with 18446744073709551616 in NW;lia].
Qed.
Lemma add_eval:forall e m mf bs a x,
 e!Source._sum=Some(bs,tfloat)->Mem.load Mfloat32 m bs 0=Some(Vsingle a)->
 pure_rval ge e m Read=Some(Vint x)->
 Mem.store Mfloat32 m bs 0(Vsingle(Float32.add a(Float32.of_int x)))=Some mf ->
 atomic_eval ge e m(match Add with Sdo a=>a|_=>Eval Vundef tvoid end)=Some(Vsingle(Float32.add a(Float32.of_int x)),mf).
Proof.
 intros e m mf bs a x ES LS READ ST;unfold Add;cbn[atomic_eval pure_lval];rewrite ES;repeat rewrite dec_eq_true.
 change((match pure_rval ge e m(Ecast Read tfloat)with Some vr=>match Cexec.do_deref_loc ge PureDenotation.quiet_world tfloat m bs Ptrofs.zero Full with
 Some(_,_,vl)=>match sem_binary_operation ge Oadd vl tfloat vr tfloat m with Some vo=>commit ge m tfloat(bs,Ptrofs.zero,Full)vo tfloat|_=>None end|_=>None end|_=>None end)=Some(Vsingle(Float32.add a(Float32.of_int x)),mf)).
 assert(CAST:pure_rval ge e m(Ecast Read tfloat)=Some(Vsingle(Float32.of_int x))).
 { change((match pure_rval ge e m Read with Some v=>sem_cast v tint tfloat m|_=>None end)=Some(Vsingle(Float32.of_int x)));rewrite READ;reflexivity. }
 assert(D:Cexec.do_deref_loc ge PureDenotation.quiet_world tfloat m bs Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,Vsingle a)).
 { apply Cexec.do_deref_loc_complete;[|constructor];eapply deref_loc_value;[reflexivity|reflexivity|].
   change(Mem.loadv Mfloat32 m(Vptr bs Ptrofs.zero)=Some(Vsingle a));unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[exact LS|change(4<=18446744073709551616);lia]. }
 rewrite CAST,D;unfold commit;cbn[sem_binary_operation sem_add typeof sem_cast classify_cast].
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m bs Ptrofs.zero Full(Vsingle(Float32.add a(Float32.of_int x)))=Some(PureDenotation.quiet_world,E0,mf,Vsingle(Float32.add a(Float32.of_int x)))).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[reflexivity|reflexivity|];unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(4<=18446744073709551616);lia]. }
 rewrite A;reflexivity.
Qed.
Lemma return_read:forall e m bn bs n a r,
 e!Source._n_elements=Some(bn,tuint)->e!Source._sum=Some(bs,tfloat)->
 Mem.load Mint32 m bn 0=Some(Vint(Int.repr n))->Mem.load Mfloat32 m bs 0=Some(Vsingle a)->
 Float32.to_int(Float32.div a(Float32.of_intu(Int.repr n)))=Some r ->
 pure_rval ge e m Ret=Some(Vint r).
Proof.
 intros e m bn bs n a r EN ES LN LS CAST.
 assert(RN:pure_rval ge e m N=Some(Vint(Int.repr n)))by(eapply local_read;eauto;reflexivity).
 assert(RS:pure_rval ge e m S=Some(Vsingle a))by(eapply local_read;eauto;reflexivity).
 unfold Ret;change((match(match pure_rval ge e m S,pure_rval ge e m N with Some v,Some w=>sem_binary_operation ge Odiv v tfloat w tuint m|_,_=>None end)with Some v=>sem_cast v tfloat tint m|_=>None end)=Some(Vint r)).
 rewrite RN,RS;change(option_map Vint(Float32.to_int(Float32.div a(Float32.of_intu(Int.repr n))))=Some(Vint r));rewrite CAST;reflexivity.
Qed.
Print Assumptions array_read.
Print Assumptions add_eval.
