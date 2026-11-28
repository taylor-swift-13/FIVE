From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Cstrategy Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified MedianMemory MedianPrefix SourceShape SortMemory SortExpressions InternalCall.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque Float32.add Float32.div Float32.of_int Float32.of_intu.

Definition getter_test : expr :=
 match fn_body Source.f_get_median_filter_f with Sifthenelse a _ _=>a|_=>Eval Vundef tvoid end.
Definition getter_odd : expr :=
 match fn_body Source.f_get_median_filter_f with Sifthenelse _(Sreturn(Some a))_=>a|_=>Eval Vundef tvoid end.
Definition getter_even : expr :=
 match fn_body Source.f_get_median_filter_f with Sifthenelse _ _(Sreturn(Some a))=>a|_=>Eval Vundef tvoid end.
Definition half_expr := Ebinop Odiv Size(Lit 2)tint.
Definition low_half_expr := Ebinop Osub half_expr(Lit 1)tint.
Definition shift_half_expr := Ebinop Oshr Size(Lit 1)tint.
Lemma getter_source : fn_body Source.f_get_median_filter_f =
 Sifthenelse getter_test(Sreturn(Some getter_odd))(Sreturn(Some getter_even)).
Proof. reflexivity. Qed.
Lemma getter_test_source : getter_test=Ebinop Omod Size(Lit 2)tint.
Proof. reflexivity. Qed.
Lemma getter_odd_source : getter_odd=Read Sort shift_half_expr.
Proof. reflexivity. Qed.
Lemma getter_even_source : getter_even=Ebinop Odiv
 (Ebinop Oadd(Read Sort half_expr)(Read Sort low_half_expr)tfloat)(Lit 2)tfloat.
Proof. reflexivity. Qed.

Lemma window_cases : forall n:Z,1<=n<=13 ->
 n=1 \/ n=2 \/ n=3 \/ n=4 \/ n=5 \/ n=6 \/ n=7 \/ n=8 \/ n=9 \/ n=10 \/ n=11 \/ n=12 \/ n=13.
Proof. intros;lia. Qed.
Ltac split_window n N :=
 let CASES:=fresh "CASES" in pose proof(window_cases n N)as CASES;
 repeat match goal with H:_ \/ _|-_=>destruct H end;subst n.

Lemma half_expr_eval : forall e m n,
 1<=n<=13 -> pure_rval ge e m Size=Some(Vint(Int.repr n)) ->
 pure_rval ge e m half_expr=Some(Vint(Int.repr(n/2))).
Proof.
 intros e m n N SZ.
 change((match pure_rval ge e m Size with Some v=>sem_binary_operation ge Odiv v tuchar(Vint(Int.repr 2))tint m|_=>None end)=Some(Vint(Int.repr(n/2)))).
 rewrite SZ;split_window n N;vm_compute;reflexivity.
Qed.
Lemma shift_half_expr_eval : forall e m n,
 1<=n<=13 -> pure_rval ge e m Size=Some(Vint(Int.repr n)) ->
 pure_rval ge e m shift_half_expr=Some(Vint(Int.repr(n/2))).
Proof.
 intros e m n N SZ.
 change((match pure_rval ge e m Size with Some v=>sem_binary_operation ge Oshr v tuchar(Vint(Int.repr 1))tint m|_=>None end)=Some(Vint(Int.repr(n/2)))).
 rewrite SZ;split_window n N;vm_compute;reflexivity.
Qed.
Lemma low_half_expr_eval : forall e m n,
 1<=n<=13 -> pure_rval ge e m Size=Some(Vint(Int.repr n)) ->
 pure_rval ge e m low_half_expr=Some(Vint(Int.repr(n/2-1))).
Proof.
 intros e m n N SZ.
 change((match pure_rval ge e m half_expr with Some v=>sem_binary_operation ge Osub v tint(Vint(Int.repr 1))tint m|_=>None end)=Some(Vint(Int.repr(n/2-1)))).
 rewrite(half_expr_eval e m n N SZ);split_window n N;vm_compute;reflexivity.
Qed.
Lemma getter_test_eval : forall e m n,
 1<=n<=13 -> pure_rval ge e m Size=Some(Vint(Int.repr n)) ->
 pure_rval ge e m getter_test=Some(Vint(Int.repr(n mod 2))).
Proof.
 intros e m n N SZ.
 change((match pure_rval ge e m Size with Some v=>sem_binary_operation ge Omod v tuchar(Vint(Int.repr 2))tint m|_=>None end)=Some(Vint(Int.repr(n mod 2)))).
 rewrite SZ;split_window n N;vm_compute;reflexivity.
Qed.
Lemma getter_test_bool : forall m n,
 1<=n<=13 -> bool_val(Vint(Int.repr(n mod 2)))tint m=Some(negb(Z.eqb(n mod 2)0)).
Proof. intros m n N;split_window n N;vm_compute;reflexivity. Qed.

Lemma middle_in_window : forall n,1<=n<=13 ->0<=n/2<n.
Proof. intros n N;split_window n N;vm_compute;intuition discriminate. Qed.
Lemma lower_middle_in_window : forall n,1<=n<=13 ->n mod 2=0 ->0<=n/2-1<n.
Proof. intros n N EVEN;split_window n N;vm_compute in *;intuition discriminate. Qed.

Lemma pure_add_single : forall e m a b x y,
 typeof a=tfloat -> typeof b=tfloat ->
 pure_rval ge e m a=Some(Vsingle x) -> pure_rval ge e m b=Some(Vsingle y) ->
 pure_rval ge e m(Ebinop Oadd a b tfloat)=Some(Vsingle(Float32.add x y)).
Proof.
 intros e m a b x y TA TB A B.
 change((match pure_rval ge e m a,pure_rval ge e m b with
 |Some v,Some w=>sem_binary_operation ge Oadd v(typeof a)w(typeof b)m|_,_=>None end)=Some(Vsingle(Float32.add x y))).
 rewrite A,B,TA,TB;reflexivity.
Qed.
Lemma pure_divide_two : forall e m a x,
 typeof a=tfloat -> pure_rval ge e m a=Some(Vsingle x) ->
 pure_rval ge e m(Ebinop Odiv a(Lit 2)tfloat)=
 Some(Vsingle(Float32.div x(Float32.of_int(Int.repr 2)))).
Proof.
 intros e m a x TA A.
 change((match pure_rval ge e m a with
 |Some v=>sem_binary_operation ge Odiv v(typeof a)(Vint(Int.repr 2))tint m|_=>None end)=
 Some(Vsingle(Float32.div x(Float32.of_int(Int.repr 2))))).
 rewrite A,TA;reflexivity.
Qed.

Theorem getter_return_defined : forall e m bp b ofs n,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus -> 1<=n<=13 ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint(Int.repr n)) ->
 FloatArray m b(Ptrofs.unsigned ofs+52)n ->
 exists result:float32,
 pure_rval ge e m(if negb(Z.eqb(n mod 2)0)then getter_odd else getter_even)=Some(Vsingle result).
Proof.
 intros e m bp b ofs n E PTR B N SIZE ARR.
 assert(SZ:pure_rval ge e m Size=Some(Vint(Int.repr n)))by(eapply size_field_read;eauto).
 pose proof(middle_in_window n N)as MID.
 destruct(ARR(n/2)MID)as[hi HI].
 destruct(Z.eqb(n mod 2)0)eqn:EVEN.
 - change(exists result:float32,pure_rval ge e m getter_even=Some(Vsingle result)).
   apply Z.eqb_eq in EVEN;pose proof(lower_middle_in_window n N EVEN)as LOW.
   destruct(ARR(n/2-1)LOW)as[lo LO].
   assert(H:pure_rval ge e m(Read Sort half_expr)=Some(Vsingle hi)).
   { eapply SortExpressions.sort_read;[exact E|exact PTR|exact B|reflexivity|exact(half_expr_eval e m n N SZ)|lia|exact HI]. }
   assert(L:pure_rval ge e m(Read Sort low_half_expr)=Some(Vsingle lo)).
   { eapply SortExpressions.sort_read;[exact E|exact PTR|exact B|reflexivity|exact(low_half_expr_eval e m n N SZ)|lia|exact LO]. }
   exists(Float32.div(Float32.add hi lo)(Float32.of_int(Int.repr 2))).
   rewrite getter_even_source;apply pure_divide_two;[reflexivity|].
   eapply pure_add_single;[reflexivity|reflexivity|exact H|exact L].
 - change(exists result:float32,pure_rval ge e m getter_odd=Some(Vsingle result)).
   exists hi;rewrite getter_odd_source.
   eapply SortExpressions.sort_read;[exact E|exact PTR|exact B|reflexivity|exact(shift_half_expr_eval e m n N SZ)|lia|exact HI].
Qed.
Print Assumptions getter_return_defined.

Lemma total_pure_return : forall ge f e a k m result mf,
 simple a=true -> pure_rval ge e m a=Some(Vsingle result) -> typeof a=tfloat -> fn_return f=tfloat ->
 Mem.free_list m(blocks_of_env ge e)=Some mf ->
 total ge(Returnstate(Vsingle result)(call_cont k)mf) ->
 total ge(State f(Sreturn(Some a))k e m).
Proof.
 intros ge0 f e a k m result mf SI EV TY RET FREE DONE.
 eapply total_unique;[right;apply step_return_1| |].
 { intros t other[ES|SS];[inversion ES|inversion SS;subst;
   repeat match goal with H:_ \/ _|-_=>destruct H end;try discriminate;reflexivity]. }
 eapply pure_value_certificate;[exact SI|exact EV|].
 rewrite TY;eapply total_unique.
 - right;eapply step_return_2;[rewrite RET;reflexivity|exact FREE].
 - intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|].
   inversion SS;subst.
   match goal with CS:sem_cast _ _ _ _=Some ?v|-_=>
     rewrite RET in CS;change(Some(Vsingle result)=Some v)in CS;injection CS as VE;subst v end.
   match goal with FR:Mem.free_list _ _=Some ?memout|-_=>rewrite FREE in FR;injection FR as ME;subst memout end.
   reflexivity.
 - exact DONE.
Qed.

Lemma total_pure_if : forall ge f e a yes no k m v branch,
 simple a=true -> pure_rval ge e m a=Some v -> bool_val v(typeof a)m=Some branch ->
 total ge(State f(if branch then yes else no)k e m) ->
 total ge(State f(Sifthenelse a yes no)k e m).
Proof.
 intros ge0 f e a yes no k m v branch SI EV BV DONE.
 eapply total_unique;[right;apply step_ifthenelse_1| |].
 { intros t other[ES|SS];[inversion ES|inversion SS;subst;
   repeat match goal with H:_ \/ _|-_=>destruct H end;try discriminate;reflexivity]. }
 eapply pure_value_certificate;[exact SI|exact EV|].
 eapply total_unique;[right;eapply step_ifthenelse_2;exact BV| |exact DONE].
 intros t other[ES|SS];[exfalso;eapply value_no_estep;eauto|].
 inversion SS;subst.
 match goal with BS:bool_val _ _ _=Some ?bb|-_=>rewrite BV in BS;injection BS as BE;subst bb end.
 reflexivity.
Qed.

Theorem getter_body_total : forall e m bp b ofs n k mf,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus -> 1<=n<=13 ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint(Int.repr n)) ->
 FloatArray m b(Ptrofs.unsigned ofs+52)n ->
 Mem.free_list m(blocks_of_env ge e)=Some mf ->
 (forall result:float32,total ge(Returnstate(Vsingle result)(call_cont k)mf)) ->
 total ge(State Source.f_get_median_filter_f(fn_body Source.f_get_median_filter_f)k e m).
Proof.
 intros e m bp b ofs n k mf E PTR B N SIZE ARR FREE DONE.
 assert(SZ:pure_rval ge e m Size=Some(Vint(Int.repr n)))by(eapply size_field_read;eauto).
 destruct(getter_return_defined e m bp b ofs n E PTR B N SIZE ARR)as[result VALUE].
 rewrite getter_source.
 eapply total_pure_if;[reflexivity|exact(getter_test_eval e m n N SZ)|exact(getter_test_bool m n N)|].
 destruct(negb(Z.eqb(n mod 2)0));cbn in VALUE|-*.
 all: eapply total_pure_return;[reflexivity|exact VALUE|reflexivity|reflexivity|exact FREE|apply DONE].
Qed.
Print Assumptions getter_body_total.

Definition getter_env(bg:block):env:=PTree.set Source._filter(bg,tptr FilterTy)empty_env.
Lemma getter_env_lookup : forall bg,(getter_env bg)!Source._filter=Some(bg,tptr FilterTy).
Proof. reflexivity. Qed.
Lemma getter_env_blocks : forall bg,blocks_of_env ge(getter_env bg)=[(bg,0,8)].
Proof. reflexivity. Qed.
Lemma call_cont_fixed : forall k,is_call_cont k -> call_cont k=k.
Proof. destruct k;cbn;intros;try contradiction;reflexivity. Qed.

Lemma old_load_valid : forall m ch bx z v,
 Mem.load ch m bx z=Some v -> Mem.valid_block m bx.
Proof.
 intros m ch bx z v LD;apply Mem.valid_access_valid_block with(chunk:=ch)(ofs:=z).
 eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LD|constructor].
Qed.
Lemma transport_sortmemory : forall e b ofs n bp m mf,
 SortMemory e b ofs n bp m ->
 (forall bx z p,Mem.perm m bx z Cur p->Mem.perm mf bx z Cur p) ->
 (forall ch bx z v,Mem.load ch m bx z=Some v->Mem.load ch mf bx z=Some v) ->
 SortMemory e b ofs n bp mf.
Proof.
 intros e b ofs n bp m mf SM PERM LOAD;destruct SM as[FREE WR PTR SZ ARR];constructor.
 - intros id bx ty LOOK z Z;apply PERM;apply(FREE id bx ty LOOK);exact Z.
 - intros z Z;apply PERM;apply WR;exact Z.
 - apply LOAD;exact PTR.
 - apply LOAD;exact SZ.
 - intros z Z;destruct(ARR z Z)as[f LD];exists f;apply LOAD;exact LD.
Qed.

(** The actual internal getter call allocates one fresh pointer slot. Its
    allocation, binding and cleanup preserve every caller load and permission;
    all source branch/evaluation successors are covered by getter_body_total. *)
Theorem getter_call_total : forall e b ofs n bp bi bj bt m k,
 SortContext e b ofs n bp bi bj bt -> SortMemory e b ofs n bp m -> is_call_cont k ->
 (forall result:float32,forall mf,SortMemory e b ofs n bp mf ->
   total ge(Returnstate(Vsingle result)k mf)) ->
 total ge(Callstate(Internal Source.f_get_median_filter_f)[Vptr b ofs]k m).
Proof.
 intros e b ofs n bp bi bj bt m k CT SM KC DONE.
 destruct(Mem.alloc m 0 8)as[ma bg]eqn:ALLOC.
 assert(FRESH:forall bx,Mem.valid_block m bx ->bx<>bg).
 { intros bx VALID EQ;subst bx;exact(Mem.fresh_block_alloc _ _ _ _ _ ALLOC VALID). }
 assert(VA:Mem.valid_access ma Mint64 bg 0 Freeable).
 { eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|change(0+8<=8);lia|exists 0;reflexivity]. }
 assert(VW:Mem.valid_access ma Mint64 bg 0 Writable)by(eapply Mem.valid_access_freeable_any;exact VA).
 destruct(Mem.valid_access_store ma Mint64 bg 0(Vptr b ofs)VW)as[mb STORE].
 assert(PERMB:forall bx z p,Mem.perm m bx z Cur p->Mem.perm mb bx z Cur p).
 { intros bx z p P;eapply Mem.perm_store_1;[exact STORE|eapply Mem.perm_alloc_1;eauto]. }
 assert(LOADB:forall ch bx z v,Mem.load ch m bx z=Some v->Mem.load ch mb bx z=Some v).
 { intros ch bx z v LD;rewrite(Mem.load_store_other _ _ _ _ _ _ STORE ch bx z).
   - eapply Mem.load_alloc_other;eauto.
   - left;apply FRESH;eapply old_load_valid;exact LD. }
 assert(FREEABLE:Mem.range_perm mb bg 0 8 Cur Freeable).
 { intros z Z;eapply Mem.perm_store_1;[exact STORE|apply(proj1 VA);exact Z]. }
 destruct(Mem.range_perm_free mb bg 0 8 FREEABLE)as[mf FREE].
 assert(PERMF:forall bx z p,Mem.perm m bx z Cur p->Mem.perm mf bx z Cur p).
 { intros bx z p P;eapply Mem.perm_free_1;[exact FREE| |apply PERMB;exact P].
   left;apply FRESH;eapply Mem.perm_valid_block;exact P. }
 assert(LOADF:forall ch bx z v,Mem.load ch m bx z=Some v->Mem.load ch mf bx z=Some v).
 { intros ch bx z v LD;rewrite(Mem.load_free _ _ _ _ _ FREE ch bx z).
   - apply LOADB;exact LD.
   - left;apply FRESH;eapply old_load_valid;exact LD. }
 assert(SMF:SortMemory e b ofs n bp mf)by(eapply transport_sortmemory;eauto).
 assert(EG:(getter_env bg)!Source._filter=Some(bg,tptr FilterTy))by reflexivity.
 assert(PTR:Mem.load Mint64 mb bg 0=Some(Vptr b ofs))by(exact(Mem.load_store_same _ _ _ _ _ _ STORE)).
 assert(AL:alloc_variables ge empty_env m
   (fn_params Source.f_get_median_filter_f++fn_vars Source.f_get_median_filter_f)(getter_env bg)ma).
 { eapply alloc_variables_cons;[exact ALLOC|constructor]. }
 assert(BIND:bind_parameters ge(getter_env bg)ma(fn_params Source.f_get_median_filter_f)[Vptr b ofs]mb).
 { eapply bind_parameters_cons with(m1:=mb);[exact EG| |constructor].
   eapply assign_loc_value;[reflexivity|reflexivity|exact STORE]. }
 eapply internal_call_total;[repeat constructor;cbn;tauto|exact AL|exact BIND|].
 eapply getter_body_total with(bp:=bg)(b:=b)(ofs:=ofs)(n:=n)(mf:=mf).
 - exact EG.
 - exact PTR.
 - exact(ctx_nowrap _ _ _ _ _ _ _ _ CT).
 - exact(ctx_window _ _ _ _ _ _ _ _ CT).
 - apply LOADB;exact(sort_size _ _ _ _ _ _ SM).
 - intros z Z;destruct(sort_samples _ _ _ _ _ _ SM z Z)as[f LD];exists f;apply LOADB;exact LD.
 - rewrite getter_env_blocks;cbn[Mem.free_list];rewrite FREE;reflexivity.
 - intros result;rewrite(call_cont_fixed k KC);apply DONE;exact SMF.
Qed.
Print Assumptions getter_call_total.
