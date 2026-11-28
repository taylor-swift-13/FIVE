From Stdlib Require Import List String ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveShared.compcert_libc Require Import Library.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import MedianMemory MedianPrefix Certified RootCall SourceShape.
Import ListNotations.
Local Open Scope Z_scope.
Local Open Scope string_scope.

Definition memcpy_type:=Tfunction[tptr tvoid;tptr tvoid;tulong](tptr tvoid)cc_default.
Definition memcpy_fn:=Evalof(Evar Source._memcpy memcpy_type)memcpy_type.
Definition memcpy_length:=Ebinop Omul(Esizeof tfloat tulong)(filter_read Source._size tuchar)tulong.
Definition memcpy_call:expr:=
 match fn_body Source.f_update_median_filter_f with
 |Ssequence _(Ssequence _(Ssequence(Sdo a)_))=>a|_=>Eval Vundef tvoid end.
Definition memcpy_fd:fundef:=
 External(EF_external "memcpy" Library.memcpy_signature)
 [tptr tvoid;tptr tvoid;tulong](tptr tvoid)cc_default.
Definition memcpy_block:block:=
 match Genv.find_symbol ge Source._memcpy with Some b=>b|None=>1%positive end.

Lemma memcpy_call_source:
 memcpy_call=Ecall memcpy_fn(Econs(filter_read Source._sortData(tarray tfloat 13))
 (Econs(filter_read Source._data(tarray tfloat 13))(Econs memcpy_length Enil)))(tptr tvoid).
Proof. reflexivity. Qed.
Lemma memcpy_symbol:Genv.find_symbol ge Source._memcpy=Some memcpy_block.
Proof. vm_compute;reflexivity. Qed.
Lemma memcpy_funct:Genv.find_funct ge(Vptr memcpy_block Ptrofs.zero)=Some memcpy_fd.
Proof. vm_compute;reflexivity. Qed.

Lemma memcpy_fn_read:forall e m,
 e!Source._memcpy=None ->
 pure_rval ge e m memcpy_fn=Some(Vptr memcpy_block Ptrofs.zero).
Proof.
 intros e m NO;unfold memcpy_fn;cbn[pure_rval pure_lval].
 rewrite NO;repeat rewrite dec_eq_true;rewrite memcpy_symbol;reflexivity.
Qed.

Lemma sort_field_location:forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_lval ge e m(filter_field Source._sortData(tarray tfloat 13))=
 Some(b,Ptrofs.add ofs(Ptrofs.repr 52),Full).
Proof.
 intros e m bp b ofs E PTR.
 change((match pure_rval ge e m filter_object with
 |Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 52),Full)|_=>None end)=
 Some(b,Ptrofs.add ofs(Ptrofs.repr 52),Full)).
 rewrite(filter_object_read e m bp b ofs E PTR);reflexivity.
Qed.

Lemma sort_field_read:forall e m bp b ofs,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m(filter_read Source._sortData(tarray tfloat 13))=
 Some(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52))).
Proof.
 intros e m bp b ofs E PTR.
 change((match pure_lval ge e m(filter_field Source._sortData(tarray tfloat 13))with
 |Some(bb,p,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world(tarray tfloat 13)m bb p bf with
 |Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52)))).
 rewrite(sort_field_location e m bp b ofs E PTR);reflexivity.
Qed.

Lemma memcpy_length_read:forall e m bp b ofs size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->
 pure_rval ge e m memcpy_length=Some(Vlong(Int64.repr(4*Int.unsigned size))).
Proof.
 intros e m bp b ofs size E PTR B SZ N.
 change((match Some(Vlong(Int64.repr 4)),pure_rval ge e m(filter_read Source._size tuchar)with
 |Some v,Some w=>sem_binary_operation ge Omul v tulong w tuchar m|_,_=>None end)=
 Some(Vlong(Int64.repr(4*Int.unsigned size)))).
 rewrite(size_field_read e m bp b ofs size E PTR B SZ).
 change(Some(Vlong(Int64.mul(Int64.repr 4)(Int64.repr(Int.unsigned size))))=
 Some(Vlong(Int64.repr(4*Int.unsigned size)))).
 unfold Int64.mul.
 rewrite(Int64.unsigned_repr(Int.unsigned size)ltac:(change(0<=Int.unsigned size<=18446744073709551615);lia)).
 reflexivity.
Qed.

Theorem memcpy_call_prepared:forall e m bp b ofs size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 e!Source._memcpy=None ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->
 prepared ge e m memcpy_call memcpy_fd
 [Vptr b(Ptrofs.add ofs(Ptrofs.repr 52));Vptr b ofs;Vlong(Int64.repr(4*Int.unsigned size))](tptr tvoid).
Proof.
 intros e m bp b ofs size E NO PTR B SZ N;rewrite memcpy_call_source.
 eapply prepared_call with(vf:=Vptr memcpy_block Ptrofs.zero)
 (tys:=[tptr tvoid;tptr tvoid;tulong])(res:=tptr tvoid)(cc:=cc_default).
 - reflexivity.
 - apply memcpy_fn_read;exact NO.
 - econstructor;[reflexivity|eapply sort_field_read;eauto|reflexivity|].
   econstructor;[reflexivity|eapply data_field_read;eauto|reflexivity|].
   econstructor;[reflexivity|eapply memcpy_length_read;eauto|reflexivity|constructor].
 - exact memcpy_funct.
 - reflexivity.
 - reflexivity.
Qed.
Print Assumptions memcpy_call_prepared.

Lemma memcpy_sem_determinate:forall args m t v mf t' v' mf',
 Library.memcpy_sem args m t v mf ->
 Library.memcpy_sem args m t' v' mf' ->
 t'=t /\ v'=v /\ mf'=mf.
Proof.
 intros args m t v mf t' v' mf' A B;inversion A;subst;inversion B;subst.
 repeat match goal with H:Some _=Some _|-_=>inversion H;clear H;subst end.
 repeat split;try reflexivity;congruence.
Qed.

Section ExternalEnvironment.
Context {Henv:Library.environment}.

Lemma memcpy_external_determinate:forall args m t v mf t' v' mf',
 Events.external_call(EF_external "memcpy" Library.memcpy_signature)ge args m t v mf ->
 Events.external_call(EF_external "memcpy" Library.memcpy_signature)ge args m t' v' mf' ->
 t'=t /\ v'=v /\ mf'=mf.
Proof.
 intros args m t v mf t' v' mf' A B.
 change(Events.external_functions_sem "memcpy" Library.memcpy_signature
  (Genv.to_senv(Csem.genv_genv ge))args m t v mf)in A.
 change(Events.external_functions_sem "memcpy" Library.memcpy_signature
  (Genv.to_senv(Csem.genv_genv ge))args m t' v' mf')in B.
 apply Library.external_model in A;apply Library.external_model in B.
 destruct A as[_[_ A]];destruct B as[_[_ B]].
 apply(proj2(Library.memcpy_spec_is_official _ _ _ _ _ _))in A.
 apply(proj2(Library.memcpy_spec_is_official _ _ _ _ _ _))in B.
 eapply memcpy_sem_determinate;eauto.
Qed.

Lemma memcpy_external_call:forall m mf b ofs n,
 1<=n<=13 -> Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 ByteCopy m b(Ptrofs.unsigned ofs+52)b(Ptrofs.unsigned ofs)(4*n)mf ->
 Events.external_call(EF_external "memcpy" Library.memcpy_signature)ge
 [Vptr b(Ptrofs.add ofs(Ptrofs.repr 52));Vptr b ofs;Vlong(Int64.repr(4*n))]
 m E0(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52)))mf.
Proof.
 intros m mf b ofs n N B CP.
 change(Events.external_functions_sem "memcpy" Library.memcpy_signature
  (Genv.to_senv(Csem.genv_genv ge))
 [Vptr b(Ptrofs.add ofs(Ptrofs.repr 52));Vptr b ofs;Vlong(Int64.repr(4*n))]
 m E0(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52)))mf).
 apply Library.external_model;split;[reflexivity|split;[reflexivity|]].
 eapply median_copy_official.
 - rewrite(offset_address ofs 52 ltac:(lia)B).
   rewrite(Int64.unsigned_repr(4*n)ltac:(change(0<=4*n<=18446744073709551615);lia)).
   unfold Library.disjoint;right;left;lia.
 - rewrite(offset_address ofs 52 ltac:(lia)B).
   rewrite(Int64.unsigned_repr(4*n)ltac:(change(0<=4*n<=18446744073709551615);lia)).
   exact CP.
Qed.

Lemma memcpy_external_total:forall m mf b ofs n f e k ty,
 1<=n<=13 -> Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 ByteCopy m b(Ptrofs.unsigned ofs+52)b(Ptrofs.unsigned ofs)(4*n)mf ->
 total ge(ExprState f(Eval(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52)))ty)k e mf) ->
 total ge(Callstate memcpy_fd
 [Vptr b(Ptrofs.add ofs(Ptrofs.repr 52));Vptr b ofs;Vlong(Int64.repr(4*n))]
 (Kcall f e(fun x=>x)ty k)m).
Proof.
 intros m mf b ofs n f e k ty N B CP NEXT.
 pose proof(memcpy_external_call m mf b ofs n N B CP)as EXT.
 apply total_advance.
 - eexists;eexists;right;apply step_external_function;exact EXT.
 - intros tr other[ES|SS];[inversion ES|].
   unfold memcpy_fd in SS;inversion SS;subst.
   match goal with CALL:Events.external_call _ _ _ _ _ _ _|-_=>
     destruct(memcpy_external_determinate _ _ _ _ _ _ _ _ EXT CALL)as[TT[VV MM]];subst end.
   eapply total_unique;[right;apply step_returnstate| |exact NEXT].
   intros tr2 other2[ES2|SS2];[inversion ES2|inversion SS2;reflexivity].
Qed.

Theorem memcpy_value_certificate:forall e m mf bp b ofs size,
 e!Source._filter=Some(bp,filter_ptr_type) ->
 e!Source._memcpy=None ->
 Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint size) ->
 1<=Int.unsigned size<=13 ->
 ByteCopy m b(Ptrofs.unsigned ofs+52)b(Ptrofs.unsigned ofs)(4*Int.unsigned size)mf ->
 value_certificate ge Source.f_update_median_filter_f e memcpy_call m
 (Vptr b(Ptrofs.add ofs(Ptrofs.repr 52)))mf.
Proof.
 intros e m mf bp b ofs size E NO PTR B SZ N CP k NEXT.
 eapply prepared_total.
 - eapply memcpy_call_prepared;eauto.
 - eapply memcpy_external_total;[exact N|exact B|exact CP|].
   change(typeof memcpy_call)with(tptr tvoid)in NEXT;exact NEXT.
Qed.
End ExternalEnvironment.
Print Assumptions memcpy_external_call.
Print Assumptions memcpy_value_certificate.
