From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation.
From FivePaparazziUpdateMedianFilterF Require Import Source Execution.
From FivePaparazziUpdateMedianFilterFSupport Require Import SourceShape MedianMemory MedianPrefix SortMemory Certified ShortCircuit.
Import ListNotations.
Local Open Scope Z_scope.

Lemma local_int_read : forall e m id bx z,
 e!id=Some(bx,tint) -> IntSlot m bx z -> pure_rval ge e m(Local id tint)=Some(Vint(Int.repr z)).
Proof. intros;eapply local_scalar_read;[exact H|reflexivity|reflexivity|exact H0]. Qed.
Lemma local_float_read : forall e m id bx f,
 e!id=Some(bx,tfloat) -> FloatSlot m bx f -> pure_rval ge e m(Local id tfloat)=Some(Vsingle f).
Proof. intros;eapply local_scalar_read;[exact H|reflexivity|reflexivity|exact H0]. Qed.
Lemma sort_base_read : forall e m bp b ofs,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 pure_rval ge e m Sort=Some(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52))).
Proof.
 intros e m bp b ofs E PTR.
 assert(L:pure_lval ge e m(Field Source._sortData(tarray tfloat 13))=Some(b,Ptrofs.add ofs(Ptrofs.repr 52),Full)).
 { change((match pure_rval ge e m filter_object with Some(Vptr bb p)=>Some(bb,Ptrofs.add p(Ptrofs.repr 52),Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr 52),Full)).
   rewrite(filter_object_read e m bp b ofs E PTR);reflexivity. }
 change((match pure_lval ge e m(Field Source._sortData(tarray tfloat 13))with Some(bb,p,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world(tarray tfloat 13)m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vptr b(Ptrofs.add ofs(Ptrofs.repr 52)))).
 rewrite L;reflexivity.
Qed.

Lemma sort_pointer_scale : forall z,
 0<=z<13 -> Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z))=Ptrofs.repr(4*z).
Proof.
 intros z Z;unfold Ptrofs.of_ints;rewrite Int.signed_repr by(change(-2147483648<=z<=2147483647);lia).
 unfold Ptrofs.mul;rewrite(Ptrofs.unsigned_repr z ltac:(change(0<=z<=18446744073709551615);lia));reflexivity.
Qed.
Lemma sort_pointer_add : forall ofs z,
 0<=z<13 -> Ptrofs.add(Ptrofs.add ofs(Ptrofs.repr 52))
 (Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z)))=
 Ptrofs.add ofs(Ptrofs.repr(52+4*z)).
Proof.
 intros;rewrite(sort_pointer_scale z H),Ptrofs.add_assoc.
 f_equal;unfold Ptrofs.add.
 rewrite(Ptrofs.unsigned_repr(4*z)ltac:(change(0<=4*z<=18446744073709551615);lia));reflexivity.
Qed.
Lemma sort_lvalue_location : forall e m bp b ofs idx z,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 typeof idx=tint -> pure_rval ge e m idx=Some(Vint(Int.repr z)) -> 0<=z<13 ->
 pure_lval ge e m(At Sort idx)=Some(b,Ptrofs.add ofs(Ptrofs.repr(52+4*z)),Full).
Proof.
 intros e m bp b ofs idx z E PTR TY IDX Z.
 change((match(match pure_rval ge e m Sort,pure_rval ge e m idx with
 |Some v,Some w=>sem_binary_operation ge Oadd v(tarray tfloat 13)w(typeof idx)m|_,_=>None end)with
 Some(Vptr bb p)=>Some(bb,p,Full)|_=>None end)=Some(b,Ptrofs.add ofs(Ptrofs.repr(52+4*z)),Full)).
 rewrite(sort_base_read e m bp b ofs E PTR),TY,IDX.
 change(Some(b,Ptrofs.add(Ptrofs.add ofs(Ptrofs.repr 52))(Ptrofs.mul(Ptrofs.repr 4)(Ptrofs.of_ints(Int.repr z))),Full)=Some(b,Ptrofs.add ofs(Ptrofs.repr(52+4*z)),Full)).
 rewrite sort_pointer_add by exact Z;reflexivity.
Qed.
Lemma sort_read : forall e m bp b ofs idx z f,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 typeof idx=tint -> pure_rval ge e m idx=Some(Vint(Int.repr z)) -> 0<=z<13 ->
 Mem.load Mfloat32 m b(Ptrofs.unsigned ofs+52+4*z)=Some(Vsingle f) ->
 pure_rval ge e m(Read Sort idx)=Some(Vsingle f).
Proof.
 intros e m bp b ofs idx z f E PTR B TY IDX Z LD.
 change((match pure_lval ge e m(At Sort idx)with Some(bb,p,bf)=>match Cexec.do_deref_loc ge PureDenotation.quiet_world tfloat m bb p bf with Some(_,_,v)=>Some v|_=>None end|_=>None end)=Some(Vsingle f)).
 rewrite(sort_lvalue_location e m bp b ofs idx z E PTR TY IDX Z).
 cbn[Cexec.do_deref_loc Mem.loadv access_mode type_is_volatile tfloat noattr].
 rewrite(offset_address ofs(52+4*z)ltac:(lia)B),zle_true.
 - replace(Ptrofs.unsigned ofs+(52+4*z))with(Ptrofs.unsigned ofs+52+4*z)by lia;rewrite LD;reflexivity.
 - change(Ptrofs.unsigned ofs+(52+4*z)+4<=18446744073709551616);change Ptrofs.modulus with 18446744073709551616 in B;lia.
Qed.

Lemma local_int_assignment : forall e m mf id bx rhs z,
 e!id=Some(bx,tint) -> typeof rhs=tint -> pure_rval ge e m rhs=Some(Vint(Int.repr z)) ->
 Mem.store Mint32 m bx 0(Vint(Int.repr z))=Some mf ->
 atomic_eval ge e m(Eassign(Evar id tint)rhs tint)=Some(Vint(Int.repr z),mf).
Proof.
 intros e m mf id bx rhs z E TY RHS ST;cbn[atomic_eval pure_lval];rewrite E;rewrite !dec_eq_true;rewrite RHS.
 unfold commit;rewrite TY;cbn[typeof sem_cast classify_cast].
 change((match Cexec.do_assign_loc ge PureDenotation.quiet_world tint m bx Ptrofs.zero Full(Vint(Int.repr z))with Some(_,_,mm,vv)=>Some(vv,mm)|_=>None end)=Some(Vint(Int.repr z),mf)).
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world tint m bx Ptrofs.zero Full(Vint(Int.repr z))=Some(PureDenotation.quiet_world,E0,mf,Vint(Int.repr z))).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(4<=18446744073709551616);lia]. }
 rewrite A;reflexivity.
Qed.
Lemma local_float_assignment : forall e m mf id bx rhs f,
 e!id=Some(bx,tfloat) -> typeof rhs=tfloat -> pure_rval ge e m rhs=Some(Vsingle f) ->
 Mem.store Mfloat32 m bx 0(Vsingle f)=Some mf ->
 atomic_eval ge e m(Eassign(Evar id tfloat)rhs tfloat)=Some(Vsingle f,mf).
Proof.
 intros e m mf id bx rhs f E TY RHS ST;cbn[atomic_eval pure_lval];rewrite E;rewrite !dec_eq_true;rewrite RHS.
 unfold commit;rewrite TY;cbn[typeof sem_cast classify_cast].
 change((match Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m bx Ptrofs.zero Full(Vsingle f)with Some(_,_,mm,vv)=>Some(vv,mm)|_=>None end)=Some(Vsingle f,mf)).
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m bx Ptrofs.zero Full(Vsingle f)=Some(PureDenotation.quiet_world,E0,mf,Vsingle f)).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact ST|change(4<=18446744073709551616);lia]. }
 rewrite A;reflexivity.
Qed.
Lemma sort_assignment : forall e m mf bp b ofs idx z rhs f,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 typeof idx=tint -> pure_rval ge e m idx=Some(Vint(Int.repr z)) -> 0<=z<13 ->
 typeof rhs=tfloat -> pure_rval ge e m rhs=Some(Vsingle f) ->
 Mem.store Mfloat32 m b(Ptrofs.unsigned ofs+52+4*z)(Vsingle f)=Some mf ->
 atomic_eval ge e m(Eassign(At Sort idx)rhs tfloat)=Some(Vsingle f,mf).
Proof.
 intros e m mf bp b ofs idx z rhs f E PTR B TY IDX Z RT RHS ST.
 change((match pure_lval ge e m(At Sort idx),pure_rval ge e m rhs with
 |Some loc,Some v=>commit ge m tfloat loc v(typeof rhs)|_,_=>None end)=Some(Vsingle f,mf)).
 rewrite(sort_lvalue_location e m bp b ofs idx z E PTR TY IDX Z),RHS,RT.
 unfold commit;cbn[typeof sem_cast classify_cast].
 change((match Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m b(Ptrofs.add ofs(Ptrofs.repr(52+4*z)))Full(Vsingle f)with Some(_,_,mm,vv)=>Some(vv,mm)|_=>None end)=Some(Vsingle f,mf)).
 assert(A:Cexec.do_assign_loc ge PureDenotation.quiet_world tfloat m b(Ptrofs.add ofs(Ptrofs.repr(52+4*z)))Full(Vsingle f)=Some(PureDenotation.quiet_world,E0,mf,Vsingle f)).
 { apply Cexec.do_assign_loc_complete;[|constructor];eapply assign_loc_value;[reflexivity|reflexivity|].
   unfold Mem.storev;rewrite(offset_address ofs(52+4*z)ltac:(lia)B),zle_true.
   - replace(Ptrofs.unsigned ofs+(52+4*z))with(Ptrofs.unsigned ofs+52+4*z)by lia;exact ST.
   - change(Ptrofs.unsigned ofs+(52+4*z)+4<=18446744073709551616);change Ptrofs.modulus with 18446744073709551616 in B;lia. }
 rewrite A;reflexivity.
Qed.
Print Assumptions sort_read.
Print Assumptions sort_assignment.

Definition zltb(x y:Z):bool:=if zlt x y then true else false.
Lemma zltb_true : forall x y,zltb x y=true <-> x<y.
Proof. intros;unfold zltb;destruct(zlt x y);split;intros;auto;try discriminate;lia. Qed.
Lemma zltb_false : forall x y,zltb x y=false <-> y<=x.
Proof. intros;unfold zltb;destruct(zlt x y);split;intros;auto;try discriminate;lia. Qed.
Lemma small_signed : forall z,-1<=z<=13 -> Int.signed(Int.repr z)=z.
Proof. intros;apply Int.signed_repr;change(-2147483648<=z<=2147483647);lia. Qed.
Lemma bool_value : forall b m,bool_val(Val.of_bool b)tint m=Some b.
Proof. destruct b;reflexivity. Qed.
Lemma bool_cast : forall b m,sem_cast(Val.of_bool b)tint type_bool m=Some(Val.of_bool b).
Proof. destruct b;reflexivity. Qed.
Lemma plus_one_read : forall e m a z,
 typeof a=tint -> pure_rval ge e m a=Some(Vint(Int.repr z)) -> -1<=z<=13 ->
 pure_rval ge e m(Ebinop Oadd a(Lit 1)tint)=Some(Vint(Int.repr(z+1))).
Proof.
 intros e m a z TY EV Z.
 change((match pure_rval ge e m a with Some v=>sem_binary_operation ge Oadd v(typeof a)(Vint(Int.repr 1))tint m|_=>None end)=Some(Vint(Int.repr(z+1)))).
 rewrite TY,EV;change(Some(Vint(Int.add(Int.repr z)(Int.repr 1)))=Some(Vint(Int.repr(z+1)))).
 rewrite Int.add_signed,(small_signed z Z);reflexivity.
Qed.
Lemma minus_one_read : forall e m a z,
 typeof a=tint -> pure_rval ge e m a=Some(Vint(Int.repr z)) -> -1<=z<=13 ->
 pure_rval ge e m(Ebinop Osub a(Lit 1)tint)=Some(Vint(Int.repr(z-1))).
Proof.
 intros e m a z TY EV Z.
 change((match pure_rval ge e m a with Some v=>sem_binary_operation ge Osub v(typeof a)(Vint(Int.repr 1))tint m|_=>None end)=Some(Vint(Int.repr(z-1)))).
 rewrite TY,EV;change(Some(Vint(Int.sub(Int.repr z)(Int.repr 1)))=Some(Vint(Int.repr(z-1)))).
 rewrite Int.sub_signed,(small_signed z Z);reflexivity.
Qed.
Lemma outer_test_read : forall e m b ofs n bp bi i,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 Mem.load Mint8unsigned m b(Ptrofs.unsigned ofs+105)=Some(Vint(Int.repr n)) ->
 e!Source._i=Some(bi,tint) -> IntSlot m bi i -> 1<=i<=13 -> 1<=n<=13 ->
 pure_rval ge e m OuterTest=Some(Val.of_bool(zltb i n)).
Proof.
 intros e m b ofs n bp bi i E PTR B SZ EI LI HI HN.
 change((match pure_rval ge e m I,pure_rval ge e m Size with Some v,Some w=>sem_binary_operation ge Olt v tint w tuchar m|_,_=>None end)=Some(Val.of_bool(zltb i n))).
 assert(RI:pure_rval ge e m I=Some(Vint(Int.repr i)))by(eapply local_int_read;eauto).
 assert(RN:pure_rval ge e m Size=Some(Vint(Int.repr n)))by(eapply size_field_read;eauto).
 rewrite RI,RN.
 change(Some(Val.of_bool(Int.lt(Int.repr i)(Int.repr n)))=Some(Val.of_bool(zltb i n))).
 unfold Int.lt;rewrite(small_signed i ltac:(lia)),(small_signed n ltac:(lia));reflexivity.
Qed.
Lemma inner_left_read : forall e m bj j,
 e!Source._j=Some(bj,tint) -> IntSlot m bj j -> -1<=j<=13 ->
 pure_rval ge e m InnerLeft=Some(Val.of_bool(negb(zltb j 0))).
Proof.
 intros e m bj j EJ LJ HJ.
 change((match pure_rval ge e m J with Some v=>sem_binary_operation ge Oge v tint(Vint(Int.repr 0))tint m|_=>None end)=Some(Val.of_bool(negb(zltb j 0)))).
 assert(RJ:pure_rval ge e m J=Some(Vint(Int.repr j)))by(eapply local_int_read;eauto).
 rewrite RJ.
 change(Some(Val.of_bool(negb(Int.lt(Int.repr j)(Int.repr 0))))=Some(Val.of_bool(negb(zltb j 0)))).
 unfold Int.lt;rewrite(small_signed j HJ);reflexivity.
Qed.
Lemma inner_right_read : forall e m bp b ofs bj bt j temp sample,
 e!Source._filter=Some(bp,tptr FilterTy) -> Mem.load Mint64 m bp 0=Some(Vptr b ofs) ->
 Ptrofs.unsigned ofs+108<=Ptrofs.modulus ->
 e!Source._j=Some(bj,tint) -> IntSlot m bj j -> 0<=j<13 ->
 e!Source._temp=Some(bt,tfloat) -> FloatSlot m bt temp ->
 Mem.load Mfloat32 m b(Ptrofs.unsigned ofs+52+4*j)=Some(Vsingle sample) ->
 pure_rval ge e m InnerRight=Some(Val.of_bool(Float32.cmp Clt temp sample)).
Proof.
 intros e m bp b ofs bj bt j temp sample E PTR B EJ LJ HJ ET LT LD.
 change((match pure_rval ge e m Temp,pure_rval ge e m(Read Sort J)with Some v,Some w=>sem_binary_operation ge Olt v tfloat w tfloat m|_,_=>None end)=Some(Val.of_bool(Float32.cmp Clt temp sample))).
 assert(RT:pure_rval ge e m Temp=Some(Vsingle temp))by(eapply local_float_read;eauto).
 assert(RJ:pure_rval ge e m J=Some(Vint(Int.repr j)))by(eapply local_int_read;eauto).
 rewrite RT,(sort_read e m bp b ofs J j sample E PTR B eq_refl RJ HJ LD);reflexivity.
Qed.
Print Assumptions outer_test_read.
Print Assumptions inner_right_read.
