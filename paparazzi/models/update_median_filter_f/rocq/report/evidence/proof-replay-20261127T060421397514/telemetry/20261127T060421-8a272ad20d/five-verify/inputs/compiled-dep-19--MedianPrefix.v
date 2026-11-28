From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import MedianMemory Certified SourceShape.
Import ListNotations.
Local Open Scope Z_scope.
Local Open Scope error_monad_scope.

Definition filter_type := Tstruct Source._MedianFilterFloat noattr.
Definition filter_ptr_type := tptr filter_type.
Definition filter_value := Evalof(Evar Source._filter filter_ptr_type)filter_ptr_type.
Definition filter_object := Evalof(Ederef filter_value filter_type)filter_type.
Definition filter_field(id:ident)(ty:type) := Efield filter_object id ty.
Definition filter_read(id:ident)(ty:type) := Evalof(filter_field id ty)ty.
Definition sample_read := Evalof(Evar Source._new_data tfloat)tfloat.
Definition raw_assignment : expr :=
 match fn_body Source.f_update_median_filter_f with
 | Ssequence(Sdo a)_=>a | _=>Eval Vundef tvoid end.
Definition advance_assignment : expr :=
 match fn_body Source.f_update_median_filter_f with
 | Ssequence _(Ssequence(Sdo a)_)=>a | _=>Eval Vundef tvoid end.
Lemma raw_assignment_source :
 raw_assignment=Eassign
 (Ederef(Ebinop Oadd(filter_read Source._data(tarray tfloat 13))
   (filter_read Source._dataIndex tuchar)(tptr tfloat))tfloat)
 sample_read tfloat.
Proof. reflexivity. Qed.
Lemma advance_assignment_source :
 advance_assignment=Eassign(filter_field Source._dataIndex tuchar)
 (Ebinop Omod(Ebinop Oadd(filter_read Source._dataIndex tuchar)
   (Eval(Vint(Int.repr 1))tint)tint)(filter_read Source._size tuchar)tint)tuchar.
Proof. reflexivity. Qed.

Lemma local_scalar_read : forall(ge:Csem.genv)e m id b ty ch v,
 e!id=Some(b,ty)->access_mode ty=By_value ch->type_is_volatile ty=false->
 Mem.load ch m b 0=Some v ->
 pure_rval ge e m(Evalof(Evar id ty)ty)=Some v.
Proof.
 intros ge0 e m id b ty ch v LOOK MODE NV LOAD.
 cbn[pure_rval pure_lval];rewrite LOOK;repeat rewrite dec_eq_true.
 assert(D:Cexec.do_deref_loc ge0 PureDenotation.quiet_world ty m b Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,v)).
 { apply Cexec.do_deref_loc_complete;[|constructor].
   eapply deref_loc_value;[exact MODE|exact NV|].
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero;rewrite zle_true;
   [exact LOAD|change(size_chunk ch<=18446744073709551616);destruct ch;cbn;lia]. }
 rewrite D;reflexivity.
Qed.

Lemma filter_value_read : forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m filter_value=Some(Vptr b ofs).
Proof. intros;eapply local_scalar_read;[exact H|reflexivity|reflexivity|exact H0]. Qed.

Lemma filter_object_read : forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m filter_object=Some(Vptr b ofs).
Proof.
 intros e m bp b ofs E LD.
 unfold filter_object,filter_value;cbn[pure_rval pure_lval].
 rewrite E;repeat rewrite dec_eq_true.
 assert(D:Cexec.do_deref_loc ge PureDenotation.quiet_world filter_ptr_type m bp Ptrofs.zero Full=Some(PureDenotation.quiet_world,E0,Vptr b ofs)).
 { apply Cexec.do_deref_loc_complete;[|constructor].
   eapply deref_loc_value;[reflexivity|reflexivity|].
   change(Mem.loadv Mint64 m(Vptr bp Ptrofs.zero)=Some(Vptr b ofs)).
   unfold Mem.loadv;rewrite Ptrofs.unsigned_zero,zle_true;[exact LD|change(0+8<=18446744073709551616);lia]. }
 rewrite D;reflexivity.
Qed.

Lemma data_field_location : forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_lval ge e m(filter_field Source._data(tarray tfloat 13))=Some(b,ofs,Full).
Proof.
 intros e m bp b ofs E LD.
 change((match pure_rval ge e m filter_object with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 0),Full)|_=>None end)=Some(b,ofs,Full)).
 rewrite(filter_object_read e m bp b ofs E LD).
 change(Ptrofs.repr 0)with Ptrofs.zero;rewrite Ptrofs.add_zero;reflexivity.
Qed.

Lemma index_field_location : forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_lval ge e m(filter_field Source._dataIndex tuchar)=
 Some(b,Ptrofs.add ofs(Ptrofs.repr 104),Full).
Proof.
 intros e m bp b ofs E LD.
 change((match pure_rval ge e m filter_object with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 104),Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr 104),Full)).
 rewrite(filter_object_read e m bp b ofs E LD);reflexivity.
Qed.

Lemma size_field_location : forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_lval ge e m(filter_field Source._size tuchar)=
 Some(b,Ptrofs.add ofs(Ptrofs.repr 105),Full).
Proof.
 intros e m bp b ofs E LD.
 change((match pure_rval ge e m filter_object with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 105),Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr 105),Full)).
 rewrite(filter_object_read e m bp b ofs E LD);reflexivity.
Qed.

Lemma offset_address : forall ofs delta,
 0<=delta<108 -> Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Ptrofs.unsigned(Ptrofs.add ofs(Ptrofs.repr delta))=Ptrofs.unsigned ofs+delta.
Proof.
 intros ofs delta D B;rewrite Ptrofs.add_unsigned.
 rewrite(Ptrofs.unsigned_repr delta ltac:(change(0<=delta<=18446744073709551615);lia)).
 rewrite Ptrofs.unsigned_repr;[reflexivity|].
 pose proof(Ptrofs.unsigned_range ofs);change(0<=Ptrofs.unsigned ofs+delta<=18446744073709551615);change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.

Lemma index_field_read : forall e m bp b ofs index,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 pure_rval ge e m(filter_read Source._dataIndex tuchar)=Some(Vint index).
Proof.
 intros e m bp b ofs index E PTR B LD;unfold filter_read;change((match pure_lval ge e m(filter_field Source._dataIndex tuchar)with Some(bb,p,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world tuchar m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vint index)).
 rewrite (index_field_location e m bp b ofs E PTR).
 cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tuchar noattr].
 rewrite(offset_address ofs 104 ltac:(lia)B),zle_true;[rewrite LD;reflexivity|].
 change(Ptrofs.unsigned ofs+104+1<=18446744073709551616).
 change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.

Lemma size_field_read : forall e m bp b ofs size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 pure_rval ge e m(filter_read Source._size tuchar)=Some(Vint size).
Proof.
 intros e m bp b ofs size E PTR B LD;unfold filter_read;change((match pure_lval ge e m(filter_field Source._size tuchar)with Some(bb,p,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world tuchar m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vint size)).
 rewrite (size_field_location e m bp b ofs E PTR).
 cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tuchar noattr].
 rewrite(offset_address ofs 105 ltac:(lia)B),zle_true;[rewrite LD;reflexivity|].
 change(Ptrofs.unsigned ofs+105+1<=18446744073709551616).
 change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.

Lemma data_field_read : forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m(filter_read Source._data(tarray tfloat 13))=Some(Vptr b ofs).
Proof.
 intros e m bp b ofs E PTR.
 change((match pure_lval ge e m(filter_field Source._data(tarray tfloat 13))with Some(bb,p,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world(tarray tfloat 13)m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vptr b ofs)).
 rewrite(data_field_location e m bp b ofs E PTR);reflexivity.
Qed.

Print Assumptions filter_object_read.
Print Assumptions index_field_read.

Definition raw_lvalue : expr :=
 Ederef(Ebinop Oadd(filter_read Source._data(tarray tfloat 13))
   (filter_read Source._dataIndex tuchar)(tptr tfloat))tfloat.
Definition raw_offset(ofs:ptrofs)(index:int):ptrofs :=
 Ptrofs.add ofs(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints index)).

Lemma raw_lvalue_location : forall e m bp b ofs index,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 pure_lval ge e m raw_lvalue=Some(b,raw_offset ofs index,Full).
Proof.
 intros e m bp b ofs index E PTR B LD.
 change((match(match pure_rval ge e m(filter_read Source._data(tarray tfloat 13)),
   pure_rval ge e m(filter_read Source._dataIndex tuchar)with
 |Some v,Some w=>sem_binary_operation ge Oadd v(tarray tfloat 13)w tuchar m|_,_=>None end)with
   Some(Vptr bb p)=>Some(bb,p,Full)|_=>None end)=Some(b,raw_offset ofs index,Full)).
 rewrite(data_field_read e m bp b ofs E PTR),(index_field_read e m bp b ofs index E PTR B LD).
 reflexivity.
Qed.

Lemma raw_offset_address : forall ofs index,
 0<=Int.unsigned index<13 -> Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Ptrofs.unsigned(raw_offset ofs index)=Ptrofs.unsigned ofs+4*Int.unsigned index.
Proof.
 intros ofs index K B.
 assert(U:Ptrofs.unsigned(Ptrofs.of_ints index)=Int.unsigned index).
 { change(Ptrofs.unsigned(Ptrofs.repr(Int.signed index))=Int.unsigned index).
   rewrite Int.signed_eq_unsigned by(change(Int.unsigned index<=2147483647);lia).
   apply Ptrofs.unsigned_repr;change(0<=Int.unsigned index<=18446744073709551615);lia. }
 unfold raw_offset;rewrite Ptrofs.add_unsigned;unfold Ptrofs.mul;rewrite U.
 change(Ptrofs.unsigned(Ptrofs.repr(Ptrofs.unsigned ofs+
  Ptrofs.unsigned(Ptrofs.repr(4*Int.unsigned index))))=
  Ptrofs.unsigned ofs+4*Int.unsigned index).
 rewrite(Ptrofs.unsigned_repr(4*Int.unsigned index)ltac:(change(0<=4*Int.unsigned index<=18446744073709551615);lia)).
 apply Ptrofs.unsigned_repr;change(0<=Ptrofs.unsigned ofs+4*Int.unsigned index<=18446744073709551615).
 pose proof(Ptrofs.unsigned_range ofs);change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.

Theorem raw_assignment_atomic_eval : forall e m mr bp bs b ofs index sample,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 e!Source._new_data=Some(bs,tfloat) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Mem.load Mfloat32 m bs 0=Some(Vsingle sample) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 0<=Int.unsigned index<13 ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.store Mfloat32 m b(Ptrofs.unsigned ofs+4*Int.unsigned index)(Vsingle sample)=Some mr ->
 atomic_eval ge e m raw_assignment=Some(Vsingle sample,mr).
Proof.
 intros e m mr bp bs b ofs index sample E ES PTR SAMPLE B K IDX ST.
 rewrite raw_assignment_source.
 change((match pure_lval ge e m raw_lvalue,pure_rval ge e m sample_read with
 |Some loc,Some v=>commit ge m tfloat loc v tfloat|_,_=>None end)=Some(Vsingle sample,mr)).
 rewrite(raw_lvalue_location e m bp b ofs index E PTR B IDX).
 assert(S: pure_rval ge e m sample_read=Some(Vsingle sample)).
 { eapply local_scalar_read;[exact ES|reflexivity|reflexivity|exact SAMPLE]. }
 rewrite S;unfold commit.
 change((match Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m b(raw_offset ofs index)Full(Vsingle sample)with
 |Some(_,_,mf,v)=>Some(v,mf)|_=>None end)=Some(Vsingle sample,mr)).
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m b(raw_offset ofs index)Full(Vsingle sample)=Some(PureDenotation.quiet_world,E0,mr,Vsingle sample)).
 { apply Cexec.do_assign_loc_complete;[|constructor].
   eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite(raw_offset_address ofs index K B),zle_true;[exact ST|].
   change(Ptrofs.unsigned ofs+4*Int.unsigned index+4<=18446744073709551616).
   change Ptrofs.modulus with 18446744073709551616 in B;lia. }
 rewrite A;reflexivity.
Qed.

Theorem raw_assignment_certificate : forall e m mr bp bs b ofs index sample,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 e!Source._new_data=Some(bs,tfloat) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Mem.load Mfloat32 m bs 0=Some(Vsingle sample) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 0<=Int.unsigned index<13 ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.store Mfloat32 m b(Ptrofs.unsigned ofs+4*Int.unsigned index)(Vsingle sample)=Some mr ->
 value_certificate ge Source.f_update_median_filter_f e raw_assignment m(Vsingle sample)mr.
Proof. intros;eapply atomic_value_certificate;[reflexivity|eapply raw_assignment_atomic_eval;eauto]. Qed.
Print Assumptions raw_assignment_atomic_eval.
Print Assumptions raw_assignment_certificate.

Definition index_increment :expr:=Ebinop Oadd(filter_read Source._dataIndex tuchar)(Eval(Vint(Int.repr 1))tint)tint.
Definition advance_rhs :expr:=Ebinop Omod index_increment(filter_read Source._size tuchar)tint.

Lemma index_increment_read : forall e m bp b ofs index,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 pure_rval ge e m index_increment=Some(Vint(Int.repr(Int.unsigned index+1))).
Proof.
 intros e m bp b ofs index E PTR B IX.
 change((match pure_rval ge e m(filter_read Source._dataIndex tuchar),Some(Vint(Int.repr 1))with
 |Some v,Some w=>sem_binary_operation ge Oadd v tuchar w tint m|_,_=>None end)=Some(Vint(Int.repr(Int.unsigned index+1)))).
 rewrite(index_field_read e m bp b ofs index E PTR B IX).
 change(Some(Vint(Int.add index Int.one))=Some(Vint(Int.repr(Int.unsigned index+1)))).
 rewrite Int.add_unsigned,Int.unsigned_one;reflexivity.
Qed.

Lemma modulo_sem_small : forall m index size,
 1<=Int.unsigned size<=13 -> 0<=Int.unsigned index<Int.unsigned size ->
 sem_binary_operation ge Omod(Vint(Int.repr(Int.unsigned index+1)))tint(Vint size)tuchar m=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size))).
Proof.
 intros m index size N K.
 change((if Int.eq size Int.zero || Int.eq(Int.repr(Int.unsigned index+1))(Int.repr Int.min_signed)&&Int.eq size Int.mone
 then None else Some(Vint(Int.mods(Int.repr(Int.unsigned index+1))size)))=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))).
 assert(NZ:size<>Int.zero)by(intro EQ;rewrite EQ,Int.unsigned_zero in N;lia).
 assert(NM:size<>Int.mone)by(intro EQ;rewrite EQ,Int.unsigned_mone in N;change Int.modulus with 4294967296 in N;lia).
 rewrite(Int.eq_false size Int.zero NZ),(Int.eq_false size Int.mone NM),Bool.andb_false_r;cbn.
 unfold Int.mods;rewrite Int.signed_repr by(change(-2147483648<=Int.unsigned index+1<=2147483647);lia).
 rewrite Int.signed_eq_unsigned by(change(Int.unsigned size<=2147483647);lia).
 rewrite Z.rem_mod_nonneg by lia;reflexivity.
Qed.

Lemma advance_rhs_read : forall e m bp b ofs index size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 -> 0<=Int.unsigned index<Int.unsigned size ->
 pure_rval ge e m advance_rhs=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size))).
Proof.
 intros e m bp b ofs index size E PTR B IX SZ N K.
 change((match pure_rval ge e m index_increment,pure_rval ge e m(filter_read Source._size tuchar)with
 |Some v,Some w=>sem_binary_operation ge Omod v tint w tuchar m|_,_=>None end)=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))).
 rewrite(index_increment_read e m bp b ofs index E PTR B IX),(size_field_read e m bp b ofs size E PTR B SZ).
 apply modulo_sem_small;assumption.
Qed.

Theorem advance_assignment_atomic_eval : forall e m mi bp b ofs index size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 -> 0<=Int.unsigned index<Int.unsigned size ->
 Mem.store Mint8unsigned m b(Ptrofs.unsigned ofs+104)
  (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))=Some mi ->
 atomic_eval ge e m advance_assignment=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)),mi).
Proof.
 intros e m mi bp b ofs index size E PTR B IX SZ N K ST.
 rewrite advance_assignment_source.
 change((match pure_lval ge e m(filter_field Source._dataIndex tuchar),pure_rval ge e m advance_rhs with
 |Some loc,Some v=>commit ge m tuchar loc v tint|_,_=>None end)=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)),mi)).
 rewrite(index_field_location e m bp b ofs E PTR),(advance_rhs_read e m bp b ofs index size E PTR B IX SZ N K).
 assert(NEXT:0<=(Int.unsigned index+1)mod Int.unsigned size<256).
 { pose proof(Z.mod_pos_bound(Int.unsigned index+1)(Int.unsigned size)ltac:(lia));lia. }
 unfold commit.
 change((match Cexec.do_assign_loc ge PureDenotation.quiet_world tuchar m b(Ptrofs.add ofs(Ptrofs.repr 104))Full
 (Vint(Int.zero_ext 8(Int.repr((Int.unsigned index+1)mod Int.unsigned size))))with
 |Some(_,_,mf,v)=>Some(v,mf)|_=>None end)=
 Some(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)),mi)).
 rewrite(byte_repr_normalized _ NEXT).
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world tuchar m b(Ptrofs.add ofs(Ptrofs.repr 104))Full
 (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))=
 Some(PureDenotation.quiet_world,E0,mi,Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))).
 { apply Cexec.do_assign_loc_complete;[|constructor].
   eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite(offset_address ofs 104 ltac:(lia)B),zle_true;[exact ST|].
   change(Ptrofs.unsigned ofs+104+1<=18446744073709551616).
   change Ptrofs.modulus with 18446744073709551616 in B;lia. }
 rewrite A;reflexivity.
Qed.

Theorem advance_assignment_certificate : forall e m mi bp b ofs index size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 -> 0<=Int.unsigned index<Int.unsigned size ->
 Mem.store Mint8unsigned m b(Ptrofs.unsigned ofs+104)
 (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))=Some mi ->
 value_certificate ge Source.f_update_median_filter_f e advance_assignment m
 (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))mi.
Proof. intros;eapply atomic_value_certificate;[reflexivity|eapply advance_assignment_atomic_eval;eauto]. Qed.
Print Assumptions advance_assignment_atomic_eval.
Print Assumptions advance_assignment_certificate.

Lemma raw_assignment_alias : raw_assignment=SourceShape.RawInsert.
Proof. reflexivity. Qed.
Lemma advance_assignment_alias : advance_assignment=SourceShape.AdvanceIndex.
Proof. reflexivity. Qed.

Theorem prefix_statement_total : forall e m mr mi bp bs b ofs index size sample,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 e!Source._new_data=Some(bs,tfloat) ->
 bp<>b ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Mem.load Mfloat32 m bs 0=Some(Vsingle sample) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 -> 0<=Int.unsigned index<Int.unsigned size ->
 Mem.store Mfloat32 m b(Ptrofs.unsigned ofs+4*Int.unsigned index)(Vsingle sample)=Some mr ->
 Mem.store Mint8unsigned mr b(Ptrofs.unsigned ofs+104)
  (Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size)))=Some mi ->
 statement_total ge Source.f_update_median_filter_f e
 (Ssequence(Sdo SourceShape.RawInsert)(Sdo SourceShape.AdvanceIndex))
 (fun mm=>mm=m)(fun mm=>mm=mi).
Proof.
 intros e m mr mi bp bs b ofs index size sample E ES NE PTR SAMPLE B IX SZ N K RAW IDX.
 assert(PTRR:Mem.load Mint64 mr bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ RAW Mint64 bp 0( or_introl NE));exact PTR. }
 destruct(float_store_preserves_control m mr b(Ptrofs.unsigned ofs)(Int.unsigned index)sample ltac:(lia)RAW)as[IXR SZR].
 eapply statement_sequence with(M:=fun mm=>mm=mr).
 - apply statement_do;intros mm EQ;subst mm;exists(Vsingle sample),mr;split;[|reflexivity].
   rewrite <-raw_assignment_alias;eapply raw_assignment_certificate;eauto;lia.
 - apply statement_do;intros mm EQ;subst mm.
   exists(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size))),mi;split;[|reflexivity].
   rewrite <-advance_assignment_alias;eapply advance_assignment_certificate;eauto;[rewrite IXR;exact IX|rewrite SZR;exact SZ].
Qed.
Print Assumptions prefix_statement_total.
