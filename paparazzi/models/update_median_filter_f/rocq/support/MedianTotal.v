From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Ctypes Csyntax Csem Cexec.
From FiveShared.compcert_libc Require Import Library.
From FiveGuidanceAllocation Require Import StackAllocation.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFNoErrorV2 Require Import Spec.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified SourceShape MedianMemory MedianPrefix MedianMemcpy MedianEntry MedianReturn SortMemory SortProof InternalCall.
Import ListNotations.
Local Open Scope Z_scope.

Lemma update_variables_norepet:
 list_norepet(var_names(fn_params Source.f_update_median_filter_f)++
 var_names(fn_vars Source.f_update_median_filter_f)).
Proof.
 change(list_norepet[Source._filter;Source._new_data;Source._temp;Source._i;Source._j]).
 repeat(apply list_norepet_cons;[vm_compute;intuition congruence|]);apply list_norepet_nil.
Qed.

Lemma allocated_global_absent:forall m e ma id,
 alloc_variables ge empty_env m median_variables e ma ->
 ~In id(map fst median_variables) -> e!id=None.
Proof.
 intros m e ma id ALLOC NOT.
 pose proof(Cexec.do_alloc_variables_complete _ _ _ _ _ _ ALLOC)as A.
 pose proof(allocation_keeps_binding ge median_variables empty_env m id NOT)as KEEP.
 rewrite A in KEEP;exact KEEP.
Qed.

Theorem median_caller_total:forall {Henv:Library.environment} m b ofs sample index size,
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->(4|Ptrofs.unsigned ofs)->
 Mem.range_perm m b(Ptrofs.unsigned ofs)(Ptrofs.unsigned ofs+108)Cur Writable ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+104)=Some(Vint index) ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->0<=Int.unsigned index<Int.unsigned size ->
 (forall k,0<=k<Int.unsigned size->k<>Int.unsigned index->
 exists f:float32,Mem.load Mfloat32 m b(Ptrofs.unsigned ofs+4*k)=Some(Vsingle f)) ->
 total ge(Callstate(Internal Source.f_update_median_filter_f)[Vptr b ofs;Vsingle sample]Kstop m).
Proof.
 intros Henv m b ofs sample index size B AL WR IX SZ N K INIT.
 assert(VALID:Mem.valid_block m b).
 { eapply Mem.perm_valid_block;apply(WR(Ptrofs.unsigned ofs));lia. }
 destruct(median_entry_setup m b ofs sample index size B AL WR IX SZ N K INIT)
 as[e[ma[m0[bp[bs[bt[bi[bj[ALLOC[BIND[BF[CTX PREFIX]]]]]]]]]]]].
 assert(NO:e!Source._get_median_filter_f=None).
 { eapply allocated_global_absent;[exact ALLOC|rewrite median_variables_shape;vm_compute;intuition congruence]. }
 eapply internal_call_total;[exact update_variables_norepet|exact ALLOC|exact BIND|].
 rewrite update_body_source.
 eapply bound_prefix_total with(old:=m)(bp:=bp)(bs:=bs)(bt:=bt)(bi:=bi)(bj:=bj)(index:=index)(size:=size)(sample:=sample);
 [exact BF|exact VALID|exact B|exact AL| | | |exact N|exact K| |].
 - intros z Z;eapply bound_perm;[exact BF|apply WR;exact Z].
 - rewrite(bound_load _ _ _ _ _ _ _ _ _ _ _ BF Mint8unsigned b(Ptrofs.unsigned ofs+104)VALID);exact IX.
 - rewrite(bound_load _ _ _ _ _ _ _ _ _ _ _ BF Mint8unsigned b(Ptrofs.unsigned ofs+105)VALID);exact SZ.
 - intros k RANGE NE;destruct(INIT k RANGE NE)as[f LD];exists f.
   rewrite(bound_load _ _ _ _ _ _ _ _ _ _ _ BF Mfloat32 b(Ptrofs.unsigned ofs+4*k)VALID);exact LD.
 - intros ms SORT;apply total_sequence.
   apply(sort_loop_wp e b ofs(Int.unsigned size)bp bi bj bt CTX);[exact SORT|].
   intros mf SORTF;apply total_skip_seq.
   eapply update_return_total;[exact CTX|exact(bound_separated _ _ _ _ _ _ _ _ _ _ _ BF)|exact NO|exact SORTF].
Qed.

Theorem median_entry_total:forall {Henv:Library.environment} args m,
 FivePaparazziUpdateMedianFilterFNoErrorV2.Spec.typed_arguments args m ->
 total ge(Callstate(Internal Source.f_update_median_filter_f)args Kstop m).
Proof.
 intros Henv args m PRE.
 destruct PRE as(b&ofs&sample&index&size&ARGS&ALMOD&B&WR&IX&SZ&N&K&INIT);subst args.
 assert(AL:(4|Ptrofs.unsigned ofs)).
 { exists(Ptrofs.unsigned ofs/4);pose proof(Z.div_mod(Ptrofs.unsigned ofs)4 ltac:(lia)).
   rewrite ALMOD in H;lia. }
 eapply median_caller_total;eauto.
Qed.
Print Assumptions median_caller_total.
Print Assumptions median_entry_total.
