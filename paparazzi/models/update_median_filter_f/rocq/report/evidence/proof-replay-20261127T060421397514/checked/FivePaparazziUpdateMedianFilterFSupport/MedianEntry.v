From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import FunctionAllocation StackCleanup.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import SourceShape MedianMemory MedianPrefix MedianMemcpy SortMemory Certified.
Import ListNotations.
Local Open Scope Z_scope.

Definition median_variables:=fn_params Source.f_update_median_filter_f++fn_vars Source.f_update_median_filter_f.
Lemma median_variables_shape:
 median_variables=[(Source._filter,tptr FilterTy);(Source._new_data,tfloat);
 (Source._temp,tfloat);(Source._i,tint);(Source._j,tint)].
Proof. reflexivity. Qed.
Lemma median_variables_distinct:NoDup(map fst median_variables).
Proof. rewrite median_variables_shape;cbn;repeat (apply NoDup_cons;[vm_compute;intuition congruence|]);apply NoDup_nil. Qed.

Record AllocatedFrame(old:mem)(e:env)(ma:mem)(bp bs bt bi bj:block):Prop:={
 frame_allocate:alloc_variables ge empty_env old median_variables e ma;
 frame_filter:e!Source._filter=Some(bp,tptr FilterTy);
 frame_sample:e!Source._new_data=Some(bs,tfloat);
 frame_temp:e!Source._temp=Some(bt,tfloat);
 frame_i:e!Source._i=Some(bi,tint);
 frame_j:e!Source._j=Some(bj,tint);
 frame_no_memcpy:e!Source._memcpy=None;
 frame_separated:env_separated e;
 frame_fresh:forall id bx ty,e!id=Some(bx,ty)->~Mem.valid_block old bx;
 frame_free:forall id bx ty,e!id=Some(bx,ty)->Mem.range_perm ma bx 0(sizeof ge ty)Cur Freeable;
 frame_perm:forall b z k p,Mem.perm old b z k p->Mem.perm ma b z k p;
 frame_load:forall ch b z,Mem.valid_block old b->Mem.load ch ma b z=Mem.load ch old b z
}.

Theorem median_allocate:forall m,exists e ma bp bs bt bi bj,
 AllocatedFrame m e ma bp bs bt bi bj.
Proof.
 intros m;set(e:=fst(Cexec.do_alloc_variables ge empty_env m median_variables)).
 set(ma:=snd(Cexec.do_alloc_variables ge empty_env m median_variables)).
 assert(ALLOC:alloc_variables ge empty_env m median_variables e ma).
 { unfold e,ma;apply Cexec.do_alloc_variables_sound. }
 assert(ORIGIN:forall id bx ty,e!id=Some(bx,ty)->In(id,ty)median_variables).
 { eapply allocated_environment_origin;exact ALLOC. }
 assert(SLOT:forall id ty,In(id,ty)median_variables->exists bx,
 e!id=Some(bx,ty)/\~Mem.valid_block m bx/\Mem.range_perm ma bx 0(sizeof ge ty)Cur Freeable).
 { intros id ty IN;destruct(allocated_variable ge median_variables empty_env m id ty median_variables_distinct IN)
 as[bx[LOOK[FRESH[VALID FREE]]]];exists bx;auto. }
 destruct(SLOT Source._filter(tptr FilterTy)ltac:(rewrite median_variables_shape;cbn;auto 10))as[bp[EP _]].
 destruct(SLOT Source._new_data tfloat ltac:(rewrite median_variables_shape;cbn;auto 10))as[bs[ES _]].
 destruct(SLOT Source._temp tfloat ltac:(rewrite median_variables_shape;cbn;auto 10))as[bt[ET _]].
 destruct(SLOT Source._i tint ltac:(rewrite median_variables_shape;cbn;auto 10))as[bi[EI _]].
 destruct(SLOT Source._j tint ltac:(rewrite median_variables_shape;cbn;auto 10))as[bj[EJ _]].
 exists e,ma,bp,bs,bt,bi,bj;constructor;try assumption.
 - unfold e;rewrite allocation_keeps_binding;[reflexivity|rewrite median_variables_shape;vm_compute;intuition congruence].
 - unfold e;apply allocation_env_separated.
   + intros id bx ty BAD;discriminate BAD.
   + intros id1 id2 bx ty1 ty2 BAD;discriminate BAD.
 - intros id bx ty LOOK;destruct(SLOT id ty(ORIGIN id bx ty LOOK))as[bb[LOOK'[FR FREE]]].
   rewrite LOOK in LOOK';injection LOOK' as EQ;subst;exact FR.
 - intros id bx ty LOOK;destruct(SLOT id ty(ORIGIN id bx ty LOOK))as[bb[LOOK'[FR FREE]]].
   rewrite LOOK in LOOK';injection LOOK' as EQ;subst;exact FREE.
 - unfold ma;apply allocation_perm.
 - unfold ma;apply allocation_load_frame.
Qed.

Lemma frame_pointer_sample_distinct:forall old e ma bp bs bt bi bj,
 AllocatedFrame old e ma bp bs bt bi bj -> bp<>bs.
Proof.
 intros old e ma bp bs bt bi bj FR EQ;subst bs.
 pose proof(frame_separated _ _ _ _ _ _ _ _ FR Source._filter Source._new_data bp
  (tptr FilterTy)tfloat(frame_filter _ _ _ _ _ _ _ _ FR)(frame_sample _ _ _ _ _ _ _ _ FR))as BAD.
 discriminate BAD.
Qed.

Record BoundFrame(old:mem)(e:env)(m0:mem)(bp bs bt bi bj:block)(b:block)(ofs:ptrofs)(sample:float32):Prop:={
 bound_filter:e!Source._filter=Some(bp,tptr FilterTy);
 bound_sample:e!Source._new_data=Some(bs,tfloat);
 bound_temp:e!Source._temp=Some(bt,tfloat);
 bound_i:e!Source._i=Some(bi,tint);
 bound_j:e!Source._j=Some(bj,tint);
 bound_no_memcpy:e!Source._memcpy=None;
 bound_separated:env_separated e;
 bound_fresh:forall id bx ty,e!id=Some(bx,ty)->~Mem.valid_block old bx;
 bound_free:forall id bx ty,e!id=Some(bx,ty)->Mem.range_perm m0 bx 0(sizeof ge ty)Cur Freeable;
 bound_perm:forall bb z k p,Mem.perm old bb z k p->Mem.perm m0 bb z k p;
 bound_load:forall ch bb z,Mem.valid_block old bb->Mem.load ch m0 bb z=Mem.load ch old bb z;
 bound_pointer:Mem.load Mint64 m0 bp 0=Some(Vptr b ofs);
 bound_incoming:Mem.load Mfloat32 m0 bs 0=Some(Vsingle sample)
}.

Theorem median_bind:forall old e ma bp bs bt bi bj b ofs sample,
 AllocatedFrame old e ma bp bs bt bi bj ->
 exists m0,bind_parameters ge e ma(fn_params Source.f_update_median_filter_f)
 [Vptr b ofs;Vsingle sample]m0 /\ BoundFrame old e m0 bp bs bt bi bj b ofs sample.
Proof.
 intros old e ma bp bs bt bi bj b ofs sample FR.
 assert(BP:Mem.valid_access ma Mint64 bp 0 Writable).
 { split;[|change(8|0);exists 0;lia].
   intros z Z;eapply Mem.perm_implies;[eapply frame_free;[exact FR|apply(frame_filter _ _ _ _ _ _ _ _ FR)|];change(0<=z<8);cbn[size_chunk]in Z;exact Z|constructor]. }
 destruct(Mem.valid_access_store ma Mint64 bp 0(Vptr b ofs)BP)as[mp SP].
 assert(BS:Mem.valid_access mp Mfloat32 bs 0 Writable).
 { eapply Mem.store_valid_access_1;[exact SP|];split;[|change(4|0);exists 0;lia].
   intros z Z;eapply Mem.perm_implies;[eapply frame_free;[exact FR|apply(frame_sample _ _ _ _ _ _ _ _ FR)|];change(0<=z<4);cbn[size_chunk]in Z;exact Z|constructor]. }
 destruct(Mem.valid_access_store mp Mfloat32 bs 0(Vsingle sample)BS)as[m0 SS].
 assert(NE:bp<>bs)by(eapply frame_pointer_sample_distinct;exact FR).
 exists m0;split.
 - change(bind_parameters ge e ma[(Source._filter,tptr FilterTy);(Source._new_data,tfloat)]
 [Vptr b ofs;Vsingle sample]m0).
   eapply bind_parameters_cons with(m1:=mp);[exact(frame_filter _ _ _ _ _ _ _ _ FR)| |].
   + eapply assign_loc_value;[reflexivity|reflexivity|].
     unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact SP|change(0+8<=18446744073709551616);lia].
   + eapply bind_parameters_cons with(m1:=m0);[exact(frame_sample _ _ _ _ _ _ _ _ FR)| |constructor].
     eapply assign_loc_value;[reflexivity|reflexivity|].
     unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact SS|change(0+4<=18446744073709551616);lia].
 - constructor;try solve[eapply frame_filter;exact FR|eapply frame_sample;exact FR|eapply frame_temp;exact FR|
 eapply frame_i;exact FR|eapply frame_j;exact FR|eapply frame_no_memcpy;exact FR|eapply frame_separated;exact FR|
 eapply frame_fresh;exact FR].
   + intros id bx ty LOOK z Z;eapply Mem.perm_store_1;[exact SS|].
     eapply Mem.perm_store_1;[exact SP|];eapply frame_free;[exact FR|exact LOOK|exact Z].
   + intros bb z k p P;eapply Mem.perm_store_1;[exact SS|].
     eapply Mem.perm_store_1;[exact SP|];eapply frame_perm;[exact FR|exact P].
   + intros ch bb z VALID.
     assert(NP:bb<>bp)by(intro EQ;subst bb;eapply frame_fresh;[exact FR|exact(frame_filter _ _ _ _ _ _ _ _ FR)|exact VALID]).
     assert(NS:bb<>bs)by(intro EQ;subst bb;eapply frame_fresh;[exact FR|exact(frame_sample _ _ _ _ _ _ _ _ FR)|exact VALID]).
     rewrite(Mem.load_store_other _ _ _ _ _ _ SS ch bb z(or_introl NS)).
     rewrite(Mem.load_store_other _ _ _ _ _ _ SP ch bb z(or_introl NP)).
     eapply frame_load;[exact FR|exact VALID].
   + rewrite(Mem.load_store_other _ _ _ _ _ _ SS Mint64 bp 0(or_introl NE)).
     exact(Mem.load_store_same _ _ _ _ _ _ SP).
   + exact(Mem.load_store_same _ _ _ _ _ _ SS).
Qed.
Print Assumptions median_allocate.
Print Assumptions median_bind.

Lemma separated_slots:forall e id1 id2 b1 b2 ty1 ty2,
 env_separated e ->e!id1=Some(b1,ty1)->e!id2=Some(b2,ty2)->
 id1<>id2->b1<>b2.
Proof. intros e id1 id2 b1 b2 ty1 ty2 SEP E1 E2 NE EQ;subst b2;apply NE;eapply SEP;eauto. Qed.

Lemma bound_sort_context:forall old e m0 bp bs bt bi bj b ofs sample n,
 BoundFrame old e m0 bp bs bt bi bj b ofs sample ->
 Mem.valid_block old b ->Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 (4|Ptrofs.unsigned ofs)->1<=n<=13 ->
 SortContext e b ofs n bp bi bj bt.
Proof.
 intros old e m0 bp bs bt bi bj b ofs sample n BF VALID B AL N.
 pose proof(bound_filter _ _ _ _ _ _ _ _ _ _ _ BF)as EP.
 pose proof(bound_temp _ _ _ _ _ _ _ _ _ _ _ BF)as ET.
 pose proof(bound_i _ _ _ _ _ _ _ _ _ _ _ BF)as EI.
 pose proof(bound_j _ _ _ _ _ _ _ _ _ _ _ BF)as EJ.
 pose proof(bound_separated _ _ _ _ _ _ _ _ _ _ _ BF)as SEP.
 assert(OLD:forall id bx ty,e!id=Some(bx,ty)->b<>bx).
 { intros id bx ty LOOK EQ;subst bx;eapply bound_fresh;[exact BF|exact LOOK|exact VALID]. }
 constructor;try assumption.
 - repeat split;eapply OLD;eauto.
 - repeat split.
   + eapply separated_slots;[exact SEP|exact EP|exact EI|discriminate].
   + eapply separated_slots;[exact SEP|exact EP|exact EJ|discriminate].
   + eapply separated_slots;[exact SEP|exact EP|exact ET|discriminate].
   + eapply separated_slots;[exact SEP|exact EI|exact EJ|discriminate].
   + eapply separated_slots;[exact SEP|exact EI|exact ET|discriminate].
   + eapply separated_slots;[exact SEP|exact EJ|exact ET|discriminate].
Qed.

Definition PrefixThree:statement:=Ssequence(Sdo SourceShape.RawInsert)
 (Ssequence(Sdo SourceShape.AdvanceIndex)(Sdo MedianMemcpy.memcpy_call)).

Lemma total_do_then:forall ge0 f e a suffix k m v mf,
 value_certificate ge0 f e a m v mf ->
 total ge0(State f suffix k e mf) ->
 total ge0(State f(Ssequence(Sdo a)suffix)k e m).
Proof.
 intros ge0 f e a suffix k m v mf VC NEXT.
 apply total_sequence.
 assert(DO:statement_total ge0 f e(Sdo a)(fun mm=>mm=m)(fun mm=>mm=mf)).
 { apply statement_do;intros mm EQ;subst mm;exists v,mf;auto. }
 apply DO;[reflexivity|intros mm EQ;subst mm;apply total_skip_seq;exact NEXT].
Qed.
Section Prefix.
Context {Henv:Library.environment}.
Theorem bound_prefix_to_sort:forall old e m0 bp bs bt bi bj b ofs sample index size,
 BoundFrame old e m0 bp bs bt bi bj b ofs sample ->
 Mem.valid_block old b ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->(4|Ptrofs.unsigned ofs)->
 Mem.range_perm m0 b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+108)Cur Writable ->
 Mem.load Mint8unsigned m0 b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m0 b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->0<=Int.unsigned index<Int.unsigned size ->
 (forall k,0<=k<Int.unsigned size->k<>Int.unsigned index->
 exists f:float32,Mem.load Mfloat32 m0 b(Ptrofs.unsigned ofs+4*k)=Some(Vsingle f)) ->
 statement_total ge Source.f_update_median_filter_f e PrefixThree
 (fun mm=>mm=m0)(SortMemory e b ofs(Int.unsigned size)bp).
Proof.
 intros old e m0 bp bs bt bi bj b ofs sample index size BF VALID B AL WR IX SZ N K INIT.
 pose proof(bound_filter _ _ _ _ _ _ _ _ _ _ _ BF)as EP.
 pose proof(bound_sample _ _ _ _ _ _ _ _ _ _ _ BF)as ES.
 pose proof(bound_pointer _ _ _ _ _ _ _ _ _ _ _ BF)as PTR.
 pose proof(bound_incoming _ _ _ _ _ _ _ _ _ _ _ BF)as SAMPLE.
 assert(BPB:bp<>b).
 { intro EQ;subst bp;eapply bound_fresh;[exact BF|exact EP|exact VALID]. }
 destruct(median_memory_prefix m0 b(Ptrofs.unsigned ofs)index size sample AL WR IX SZ N K INIT)
 as[mr[mi[mf[RAW[IDX[CP[ARRI[ARRF[IXF[SZF WRF]]]]]]]]]].
 destruct(float_store_preserves_control m0 mr b(Ptrofs.unsigned ofs)(Int.unsigned index)sample ltac:(lia)RAW)as[IXR SZR].
 assert(PTRR:Mem.load Mint64 mr bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ RAW Mint64 bp 0(or_introl BPB));exact PTR. }
 assert(PTRI:Mem.load Mint64 mi bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ IDX Mint64 bp 0(or_introl BPB));exact PTRR. }
 assert(SZI:Mem.load Mint8unsigned mi b(Ptrofs.unsigned ofs+105)=Some(Vint size)).
 { rewrite(index_store_preserves_size _ _ _ _ _ IDX),SZR;exact SZ. }
 assert(SORT:SortMemory e b ofs(Int.unsigned size)bp mf).
 { constructor.
   - intros id bx ty LOOK;eapply bytecopy_range;[exact CP|].
     eapply range_store;[exact IDX|];eapply range_store;[exact RAW|].
     eapply bound_free;[exact BF|exact LOOK].
   - exact WRF.
   - rewrite(bytecopy_frame mi b(Ptrofs.unsigned ofs+52)b(Ptrofs.unsigned ofs)(4*Int.unsigned size)mf ltac:(lia)CP Mint64 bp 0(or_introl BPB));exact PTRI.
   - rewrite Int.repr_unsigned;exact SZF.
   - exact ARRF. }
 unfold PrefixThree;eapply statement_sequence with(M:=fun mm=>mm=mr).
 - apply statement_do;intros mm EQ;subst mm;exists(Vsingle sample),mr;split;[|reflexivity].
   rewrite <-raw_assignment_alias;eapply raw_assignment_certificate;eauto;lia.
 - eapply statement_sequence with(M:=fun mm=>mm=mi).
   + apply statement_do;intros mm EQ;subst mm.
     exists(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size))),mi;split;[|reflexivity].
     rewrite <-advance_assignment_alias;eapply advance_assignment_certificate;eauto;[rewrite IXR;exact IX|rewrite SZR;exact SZ].
   + apply statement_do;intros mm EQ;subst mm;exists(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52))),mf;split;[|exact SORT].
     eapply memcpy_value_certificate;eauto;exact(bound_no_memcpy _ _ _ _ _ _ _ _ _ _ _ BF).
Qed.
Theorem bound_prefix_then:forall old e m0 bp bs bt bi bj b ofs sample index size suffix (Q:mem->Prop),
 BoundFrame old e m0 bp bs bt bi bj b ofs sample ->
 Mem.valid_block old b ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->(4|Ptrofs.unsigned ofs)->
 Mem.range_perm m0 b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+108)Cur Writable ->
 Mem.load Mint8unsigned m0 b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m0 b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->0<=Int.unsigned index<Int.unsigned size ->
 (forall k,0<=k<Int.unsigned size->k<>Int.unsigned index->
 exists f:float32,Mem.load Mfloat32 m0 b(Ptrofs.unsigned ofs+4*k)=Some(Vsingle f)) ->
 statement_total ge Source.f_update_median_filter_f e suffix(SortMemory e b ofs(Int.unsigned size)bp)Q ->
 statement_total ge Source.f_update_median_filter_f e
 (Ssequence(Sdo SourceShape.RawInsert)(Ssequence(Sdo SourceShape.AdvanceIndex)(Ssequence(Sdo MedianMemcpy.memcpy_call)suffix)))
 (fun mm=>mm=m0)Q.
Proof.
 intros old e m0 bp bs bt bi bj b ofs sample index size suffix Q BF VALID B AL WR IX SZ N K INIT SUFFIX.
 pose proof(bound_filter _ _ _ _ _ _ _ _ _ _ _ BF)as EP.
 pose proof(bound_sample _ _ _ _ _ _ _ _ _ _ _ BF)as ES.
 pose proof(bound_pointer _ _ _ _ _ _ _ _ _ _ _ BF)as PTR.
 pose proof(bound_incoming _ _ _ _ _ _ _ _ _ _ _ BF)as SAMPLE.
 assert(BPB:bp<>b).
 { intro EQ;subst bp;eapply bound_fresh;[exact BF|exact EP|exact VALID]. }
 destruct(median_memory_prefix m0 b(Ptrofs.unsigned ofs)index size sample AL WR IX SZ N K INIT)
 as[mr[mi[mf[RAW[IDX[CP[ARRI[ARRF[IXF[SZF WRF]]]]]]]]]].
 destruct(float_store_preserves_control m0 mr b(Ptrofs.unsigned ofs)(Int.unsigned index)sample ltac:(lia)RAW)as[IXR SZR].
 assert(PTRR:Mem.load Mint64 mr bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ RAW Mint64 bp 0(or_introl BPB));exact PTR. }
 assert(PTRI:Mem.load Mint64 mi bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ IDX Mint64 bp 0(or_introl BPB));exact PTRR. }
 assert(SZI:Mem.load Mint8unsigned mi b(Ptrofs.unsigned ofs+105)=Some(Vint size)).
 { rewrite(index_store_preserves_size _ _ _ _ _ IDX),SZR;exact SZ. }
 assert(SORT:SortMemory e b ofs(Int.unsigned size)bp mf).
 { constructor.
   - intros id bx ty LOOK;eapply bytecopy_range;[exact CP|].
     eapply range_store;[exact IDX|];eapply range_store;[exact RAW|].
     eapply bound_free;[exact BF|exact LOOK].
   - exact WRF.
   - rewrite(bytecopy_frame mi b(Ptrofs.unsigned ofs+52)b(Ptrofs.unsigned ofs)(4*Int.unsigned size)mf ltac:(lia)CP Mint64 bp 0(or_introl BPB));exact PTRI.
   - rewrite Int.repr_unsigned;exact SZF.
   - exact ARRF. }
 eapply statement_sequence with(M:=fun mm=>mm=mr).
 - apply statement_do;intros mm EQ;subst mm;exists(Vsingle sample),mr;split;[|reflexivity].
   rewrite <-raw_assignment_alias;eapply raw_assignment_certificate;eauto;lia.
 - eapply statement_sequence with(M:=fun mm=>mm=mi).
   + apply statement_do;intros mm EQ;subst mm.
     exists(Vint(Int.repr((Int.unsigned index+1)mod Int.unsigned size))),mi;split;[|reflexivity].
     rewrite <-advance_assignment_alias;eapply advance_assignment_certificate;eauto;[rewrite IXR;exact IX|rewrite SZR;exact SZ].
   + eapply statement_sequence with(M:=SortMemory e b ofs(Int.unsigned size)bp);[|exact SUFFIX].
     apply statement_do;intros mm EQ;subst mm;exists(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52))),mf;split;[|exact SORT].
     eapply memcpy_value_certificate;eauto;exact(bound_no_memcpy _ _ _ _ _ _ _ _ _ _ _ BF).
Qed.
Theorem bound_prefix_total:forall old e m0 bp bs bt bi bj b ofs sample index size suffix k,
 BoundFrame old e m0 bp bs bt bi bj b ofs sample ->
 Mem.valid_block old b ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->(4|Ptrofs.unsigned ofs)->
 Mem.range_perm m0 b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+108)Cur Writable ->
 Mem.load Mint8unsigned m0 b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m0 b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->0<=Int.unsigned index<Int.unsigned size ->
 (forall k,0<=k<Int.unsigned size->k<>Int.unsigned index->
 exists f:float32,Mem.load Mfloat32 m0 b(Ptrofs.unsigned ofs+4*k)=Some(Vsingle f)) ->
 (forall ms,SortMemory e b ofs(Int.unsigned size)bp ms -> total ge(State Source.f_update_median_filter_f suffix k e ms)) ->
 total ge(State Source.f_update_median_filter_f
 (Ssequence(Sdo SourceShape.RawInsert)(Ssequence(Sdo SourceShape.AdvanceIndex)(Ssequence(Sdo MedianMemcpy.memcpy_call)suffix)))k e m0).
Proof.
 intros old e m0 bp bs bt bi bj b ofs sample index size suffix k BF VALID B AL WR IX SZ N K INIT SUFFIX.
 pose proof(bound_filter _ _ _ _ _ _ _ _ _ _ _ BF)as EP.
 pose proof(bound_sample _ _ _ _ _ _ _ _ _ _ _ BF)as ES.
 pose proof(bound_pointer _ _ _ _ _ _ _ _ _ _ _ BF)as PTR.
 pose proof(bound_incoming _ _ _ _ _ _ _ _ _ _ _ BF)as SAMPLE.
 assert(BPB:bp<>b).
 { intro EQ;subst bp;eapply bound_fresh;[exact BF|exact EP|exact VALID]. }
 destruct(median_memory_prefix m0 b(Ptrofs.unsigned ofs)index size sample AL WR IX SZ N K INIT)
 as[mr[mi[mf[RAW[IDX[CP[ARRI[ARRF[IXF[SZF WRF]]]]]]]]]].
 destruct(float_store_preserves_control m0 mr b(Ptrofs.unsigned ofs)(Int.unsigned index)sample ltac:(lia)RAW)as[IXR SZR].
 assert(PTRR:Mem.load Mint64 mr bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ RAW Mint64 bp 0(or_introl BPB));exact PTR. }
 assert(PTRI:Mem.load Mint64 mi bp 0=Some(Vptr b ofs)).
 { rewrite(Mem.load_store_other _ _ _ _ _ _ IDX Mint64 bp 0(or_introl BPB));exact PTRR. }
 assert(SZI:Mem.load Mint8unsigned mi b(Ptrofs.unsigned ofs+105)=Some(Vint size)).
 { rewrite(index_store_preserves_size _ _ _ _ _ IDX),SZR;exact SZ. }
 assert(SORT:SortMemory e b ofs(Int.unsigned size)bp mf).
 { constructor.
   - intros id bx ty LOOK;eapply bytecopy_range;[exact CP|].
     eapply range_store;[exact IDX|];eapply range_store;[exact RAW|].
     eapply bound_free;[exact BF|exact LOOK].
   - exact WRF.
   - rewrite(bytecopy_frame mi b(Ptrofs.unsigned ofs+52)b(Ptrofs.unsigned ofs)(4*Int.unsigned size)mf ltac:(lia)CP Mint64 bp 0(or_introl BPB));exact PTRI.
   - rewrite Int.repr_unsigned;exact SZF.
   - exact ARRF. }
 eapply total_do_then.
 - rewrite <-raw_assignment_alias;eapply raw_assignment_certificate;eauto;lia.
 - eapply total_do_then.
   + rewrite <-advance_assignment_alias;eapply advance_assignment_certificate;eauto;[rewrite IXR;exact IX|rewrite SZR;exact SZ].
   + eapply total_do_then.
     * eapply memcpy_value_certificate;eauto;exact(bound_no_memcpy _ _ _ _ _ _ _ _ _ _ _ BF).
     * apply SUFFIX;exact SORT.
Qed.
End Prefix.
Print Assumptions bound_sort_context.
Print Assumptions bound_prefix_to_sort.

Section Setup.
Context {Henv:Library.environment}.
Theorem median_entry_setup:forall m b ofs sample index size,
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->(4|Ptrofs.unsigned ofs)->
 Mem.range_perm m b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+108)Cur Writable ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->0<=Int.unsigned index<Int.unsigned size ->
 (forall k,0<=k<Int.unsigned size->k<>Int.unsigned index->
 exists f:float32,Mem.load Mfloat32 m b(Ptrofs.unsigned ofs+4*k)=Some(Vsingle f)) ->
 exists e ma m0 bp bs bt bi bj,
 alloc_variables ge empty_env m median_variables e ma /\
 bind_parameters ge e ma(fn_params Source.f_update_median_filter_f)[Vptr b ofs;Vsingle sample]m0 /\
 BoundFrame m e m0 bp bs bt bi bj b ofs sample /\
 SortContext e b ofs(Int.unsigned size)bp bi bj bt /\
 statement_total ge Source.f_update_median_filter_f e PrefixThree
 (fun mm=>mm=m0)(SortMemory e b ofs(Int.unsigned size)bp).
Proof.
 intros m b ofs sample index size B AL WR IX SZ N K INIT.
 assert(VALID:Mem.valid_block m b).
 { eapply Mem.perm_valid_block;apply(WR(Ptrofs.unsigned ofs));lia. }
 destruct(median_allocate m)as[e[ma[bp[bs[bt[bi[bj FR]]]]]]].
 destruct(median_bind m e ma bp bs bt bi bj b ofs sample FR)as[m0[BIND BF]].
 exists e,ma,m0,bp,bs,bt,bi,bj;split;[exact(frame_allocate _ _ _ _ _ _ _ _ FR)|].
 split;[exact BIND|]. split;[exact BF|]. split.
 - eapply bound_sort_context;eauto.
 - eapply bound_prefix_to_sort;[exact BF|exact VALID|exact B|exact AL| | | |exact N|exact K|].
   + intros z Z;eapply bound_perm;[exact BF|apply WR;exact Z].
   + rewrite(bound_load _ _ _ _ _ _ _ _ _ _ _ BF Mint8unsigned b(Ptrofs.unsigned ofs+104)VALID);exact IX.
   + rewrite(bound_load _ _ _ _ _ _ _ _ _ _ _ BF Mint8unsigned b(Ptrofs.unsigned ofs+105)VALID);exact SZ.
   + intros k RANGE NE;destruct(INIT k RANGE NE)as[f LD];exists f.
     rewrite(bound_load _ _ _ _ _ _ _ _ _ _ _ BF Mfloat32 b(Ptrofs.unsigned ofs+4*k)VALID);exact LD.
Qed.
End Setup.
Print Assumptions median_entry_setup.
