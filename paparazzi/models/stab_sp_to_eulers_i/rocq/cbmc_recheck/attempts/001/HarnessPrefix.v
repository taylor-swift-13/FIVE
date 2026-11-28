From Stdlib Require Import List ZArith Lia Bool.
From compcert Require Import Coqlib Maps AST Integers Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveGuidanceEntry Require Import BigstepSupport FunctionAllocation StackCleanup.
From PprzTrigRelationSupport Require Import PlainCore PureEval Total.
From PidTotalTiltSupport Require Import AttitudeInitialMemory AttitudeEntry AttitudeRotate.
From StabWarmSupport Require Import WarmMemory WarmFrame EntryTotal.
From StabCbmcAttempt001 Require Import StackPermissions ByteCopy RecheckArithmetic HarnessCopies ObservationLoads ObserverExpressions LookupPrefix.
Require StabHarness.Source.
Import ListNotations.
Open Scope Z_scope.
Module H:=StabHarness.Source.
Module P:=PidTiltAttitude.Source.
Module X:=PidTiltAttitude.Execution.
Local Opaque X.ge P.prog.

(** A typed resource interpretation of the unchanged harness in the production
 global environment. It does not identify observer and production symbol blocks
 or execute the declaration-only nondet/assume/assert interfaces. *)
Definition harness_env(bx b_y bs bo ba bw br br1:block):env:=
 PTree.set H._x(bx,tint)(PTree.set H._y(b_y,tint)
 (PTree.set H._input(bs,sp_ty)(PTree.set H._output(bo,eu_ty)
 (PTree.set H._actual(ba,eu_ty)(PTree.set H._words(bw,tarray tuint 3)
 (PTree.set H.__res(br,eu_ty)(PTree.set H.__res__1(br1,eu_ty)empty_env))))))).
Lemma harness_declared_types:
 fn_vars H.f_main=[(H._x,tint);(H._y,tint);(H._input,sp_ty);(H._output,eu_ty);
 (H._actual,eu_ty);(H._words,tarray tuint 3);(H.__res,eu_ty);(H.__res__1,eu_ty)].
Proof. reflexivity. Qed.
Lemma harness_lookups bx b_y bs bo ba bw br br1:
 let e:=harness_env bx b_y bs bo ba bw br br1 in
 e!H._x=Some(bx,tint)/\e!H._y=Some(b_y,tint)/\e!H._input=Some(bs,sp_ty)/\
 e!H._output=Some(bo,eu_ty)/\e!H._actual=Some(ba,eu_ty)/\e!H._words=Some(bw,tarray tuint 3)/\
 e!H.__res=Some(br,eu_ty)/\e!H.__res__1=Some(br1,eu_ty)/\
 e!P._state=None/\e!P._pprz_itrig_sin=None/\e!P._pprz_itrig_cos=None.
Proof. repeat split;reflexivity. Qed.

Definition harness_bindings(bx b_y bs bo ba bw br br1:block):list(ident*(block*type)):=
 [(H._x,(bx,tint));(H._y,(b_y,tint));(H._input,(bs,sp_ty));(H._output,(bo,eu_ty));
 (H._actual,(ba,eu_ty));(H._words,(bw,tarray tuint 3));(H.__res,(br,eu_ty));(H.__res__1,(br1,eu_ty))].
Lemma env_list_origin xs id v:
 (fold_right(fun p e=>PTree.set(fst p)(snd p)e)empty_env xs)!id=Some v ->In(id,v)xs.
Proof.
 induction xs as[|[key value]xs IH];cbn;intros L;[discriminate|].
 rewrite PTree.gsspec in L;destruct(peq id key).
 - subst;inversion L;subst;left;reflexivity.
 - right;apply IH;exact L.
Qed.
Lemma harness_env_origin bx b_y bs bo ba bw br br1 id b ty:
 (harness_env bx b_y bs bo ba bw br br1)!id=Some(b,ty)->
 In(id,(b,ty))(harness_bindings bx b_y bs bo ba bw br br1).
Proof. apply(env_list_origin(harness_bindings bx b_y bs bo ba bw br br1)id(b,ty)). Qed.
Lemma nodup_map_injective {A B:Type}(f:A->B)xs:
 NoDup(map f xs)->forall a b,In a xs->In b xs->f a=f b->a=b.
Proof.
 induction xs as[|x xs IH];cbn;intros N a b AIN BIN EQ;[contradiction|].
 inversion N as[|? ? NOT REST];subst.
 destruct AIN as[A0|AIN];destruct BIN as[B0|BIN];subst;auto.
 - exfalso;apply NOT;rewrite EQ;apply in_map;exact BIN.
 - exfalso;apply NOT;rewrite <-EQ;apply in_map;exact AIN.
Qed.
Lemma harness_env_separated bx b_y bs bo ba bw br br1:
 NoDup[bx;b_y;bs;bo;ba;bw;br;br1]->env_separated(harness_env bx b_y bs bo ba bw br br1).
Proof.
 intros ND id1 id2 b t1 t2 L1 L2.
 pose proof(harness_env_origin _ _ _ _ _ _ _ _ _ _ _ L1)as IN1.
 pose proof(harness_env_origin _ _ _ _ _ _ _ _ _ _ _ L2)as IN2.
 assert(N:NoDup(map(fun p:ident*(block*type)=>fst(snd p))(harness_bindings bx b_y bs bo ba bw br br1)))by exact ND.
 pose proof(nodup_map_injective _ _ N _ _ IN1 IN2 eq_refl)as EQ;congruence.
Qed.
Lemma harness_env_freeable m bx b_y bs bo ba bw br br1:
 Mem.range_perm m bx 0 4 Cur Freeable->Mem.range_perm m b_y 0 4 Cur Freeable->
 Mem.range_perm m bs 0 36 Cur Freeable->Mem.range_perm m bo 0 12 Cur Freeable->
 Mem.range_perm m ba 0 12 Cur Freeable->Mem.range_perm m bw 0 12 Cur Freeable->
 Mem.range_perm m br 0 12 Cur Freeable->Mem.range_perm m br1 0 12 Cur Freeable->
 forall id b ty,(harness_env bx b_y bs bo ba bw br br1)!id=Some(b,ty)->Mem.range_perm m b 0(sizeof X.ge ty)Cur Freeable.
Proof.
 intros FX FY FS FO FA FW FR FR1 id b ty LOOK.
 pose proof(harness_env_origin _ _ _ _ _ _ _ _ _ _ _ LOOK)as IN.
 cbn[harness_bindings In]in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with E:(_,_)=(_,_)|-_=>inversion E;subst;clear E end;assumption.
Qed.
Lemma harness_env_valid m bx b_y bs bo ba bw br br1:
 (forall id b ty,(harness_env bx b_y bs bo ba bw br br1)!id=Some(b,ty)->Mem.range_perm m b 0(sizeof X.ge ty)Cur Freeable)->
 env_valid m(harness_env bx b_y bs bo ba bw br br1).
Proof.
 intros FREE id b ty LOOK;eapply Mem.perm_valid_block;apply(FREE id b ty LOOK 0).
 pose proof(harness_env_origin _ _ _ _ _ _ _ _ _ _ _ LOOK)as IN.
 cbn[harness_bindings In]in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with E:(_,_)=(_,_)|-_=>inversion E;subst;clear E end;first[change(0<=0<4);lia|change(0<=0<12);lia|change(0<=0<36);lia].
Qed.

Lemma alloc_cons_nodup m lo hi m' b bs:
 Mem.alloc m lo hi=(m',b)->NoDup bs->Forall(Mem.valid_block m)bs ->
 NoDup(b::bs)/\Forall(Mem.valid_block m')(b::bs).
Proof.
 intros A ND VALID;split.
 - constructor;[|exact ND]. intro IN;apply Forall_forall with(x:=b)in VALID;auto.
   eapply Mem.fresh_block_alloc;eauto.
 - constructor;[eapply Mem.valid_new_block;exact A|].
   eapply Forall_impl;[|exact VALID];intros;eapply Mem.valid_block_alloc;eauto.
Qed.
Lemma nodup_initial_ready(bo bs sb tb bx b_y ba bw br br1:block):
 NoDup[br1;br;bw;ba;b_y;bx;bo;bs;sb;tb]->NoDup[br;bs;sb;tb].
Proof.
 intros N;repeat match goal with N:NoDup(_::_)|-_=>inversion N;subst;clear N end.
 repeat constructor;cbn in *;intuition congruence.
Qed.

Definition harness_tail_writes(bs bx b_y:block)(x y:Z):list memory_write:=
 [(Mint32,bx,0,Vint(Int.repr x));(Mint32,b_y,0,Vint(Int.repr y));
  (Mint32,bs,20,Vint Int.zero);(Mint32,bs,24,Vint Int.zero);
  (Mint32,bs,28,Vint Int.zero);(Mint32,bs,32,Vint Int.zero)].
Definition harness_block_list(bo bs ba bw br br1 bx b_y sb tb:block):=
 [br1;br;bw;ba;b_y;bx;bo;bs;sb;tb].
Definition local_freeable(m:mem)(e:env):Prop:=
 forall id b ty,e!id=Some(b,ty)->Mem.range_perm m b 0(sizeof X.ge ty)Cur Freeable.

Record HarnessResources(e:env)(m:mem)(bo bs ba bw br br1 bx b_y sb tb:block)(x y:Z):Prop:={
 resources_environment:e=harness_env bx b_y bs bo ba bw br br1;
 resources_ready:warm_ready m br bs sb tb x y;
 resources_distinct:NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb);
 resources_valid:Forall(Mem.valid_block m)(harness_block_list bo bs ba bw br br1 bx b_y sb tb);
 resources_x:Mem.load Mint32 m bx 0=Some(Vint(Int.repr x));
 resources_y:Mem.load Mint32 m b_y 0=Some(Vint(Int.repr y));
 resources_unused_zero:forall ofs,ofs=20\/ofs=24\/ofs=28\/ofs=32->Mem.load Mint32 m bs ofs=Some(Vint Int.zero);
 resources_state_extent:Mem.range_perm m sb 0 656 Cur Writable;
 resources_local_freeable:local_freeable m e;
 resources_env_valid:env_valid m e;
 resources_env_separated:env_separated e;
 resources_table_max:forall ofs,Mem.perm m tb ofs Max Nonempty->0<=ofs<12868
}.

Lemma observation_free_exists e m:
 local_freeable m e->env_valid m e->env_separated e->
 forall mx,Mem.unchanged_on(fun b _=>Mem.valid_block m b)m mx->
 exists mf,Mem.free_list mx(blocks_of_env X.ge e)=Some mf.
Proof.
 intros FREE VALID SEP mx FRAME.
 assert(FX:forall id b ty,e!id=Some(b,ty)->Mem.range_perm mx b 0(sizeof X.ge ty)Cur Freeable).
 { intros id b ty LOOK ofs B;eapply Mem.perm_unchanged_on;[exact FRAME|eapply VALID;exact LOOK|apply(FREE id b ty LOOK);exact B]. }
 destruct(free_environment X.ge e mx SEP FX)as[mf[F _]];eauto.
Qed.

Lemma total_has_return ge Q s:Total.total ge Q s->
 exists v m t,star Csem.step ge s t(Returnstate v Kstop m)/\Q v m.
Proof.
 intros T;induction T.
 - exists v,m,E0;split;[constructor|assumption].
 - destruct H as[t[next STEP]]. destruct(H1 t next STEP)as[v[m[u[PATH OBS]]]].
   exists v,m,(t**u);split;[eapply star_trans;[apply star_one;exact STEP|exact PATH|reflexivity]|exact OBS].
Qed.
Lemma warm_entry_run m ret src sb tb x y:
 warm_ready m ret src sb tb x y->exists mf t,
 star Csem.step X.ge(X.entry[Vptr ret Ptrofs.zero;Vptr src Ptrofs.zero]m)t(Returnstate Vundef Kstop mf)/\
 Mem.loadbytes mf ret 0 12=Some(entry_symbolic_bytes x y)/\access_preserved m mf/\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>ret)m mf.
Proof.
 intros READY.
 assert(T:Total.total X.ge(fun v mf=>v=Vundef/\Mem.loadbytes mf ret 0 12=Some(entry_symbolic_bytes x y)/\access_preserved m mf/\Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>ret)m mf)
 (X.entry[Vptr ret Ptrofs.zero;Vptr src Ptrofs.zero]m)).
 { eapply warm_entry_total_cont;[exact READY|]. intros mf B K F;cbn[call_cont];constructor;auto. }
 destruct(total_has_return _ _ _ T)as[v[mf[t[RUN[EQ OBS]]]]];subst v;exists mf,t;auto.
Qed.

Lemma harness_tail_access m bs bx b_y x y:
 Mem.range_perm m bs 0 36 Cur Freeable->Mem.range_perm m bx 0 4 Cur Freeable->Mem.range_perm m b_y 0 4 Cur Freeable->
 Forall(write_access m)(harness_tail_writes bs bx b_y x y).
Proof.
 intros S X Y.
 assert(SW:Mem.range_perm m bs 0 36 Cur Writable)by(intros ofs B;eapply Mem.perm_implies;[apply S;exact B|constructor]).
 assert(XW:Mem.range_perm m bx 0 4 Cur Writable)by(intros ofs B;eapply Mem.perm_implies;[apply X;exact B|constructor]).
 assert(YW:Mem.range_perm m b_y 0 4 Cur Writable)by(intros ofs B;eapply Mem.perm_implies;[apply Y;exact B|constructor]).
 apply Forall_forall;intros w IN;cbn[harness_tail_writes In]in IN.
 repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with EQ:_=w|-_=>subst w end;
 unfold write_access;cbn[write_chunk write_block write_offset];
 eapply access_from_range.
  all:try first[exact SW|exact XW|exact YW].
  all:try (cbn;lia).
 all:cbn;solve[exists 0;lia|exists 5;lia|exists 6;lia|exists 7;lia|exists 8;lia].
Qed.

Lemma harness_tail_loads m m' bs bx b_y x y:
 NoDup[bx;b_y;bs]->apply_writes(harness_tail_writes bs bx b_y x y)m=Some m'->
 Mem.load Mint32 m' bx 0=Some(Vint(Int.repr x))/\Mem.load Mint32 m' b_y 0=Some(Vint(Int.repr y))/\
 (forall ofs,ofs=20\/ofs=24\/ofs=28\/ofs=32->Mem.load Mint32 m' bs ofs=Some(Vint Int.zero)).
Proof.
 intros ND W;repeat match goal with N:NoDup(_::_)|-_=>inversion N;subst;clear N end;cbn in *.
 split.
 - change(Mem.load Mint32 m' bx 0=Some(Val.load_result Mint32(Vint(Int.repr x)))).
   eapply(apply_writes_written_load(firstn 0(harness_tail_writes bs bx b_y x y))(skipn 1(harness_tail_writes bs bx b_y x y))m m' Mint32 bx 0(Vint(Int.repr x)));[exact W|].
   cbn[harness_tail_writes firstn skipn];repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition congruence.
 - split.
   + change(Mem.load Mint32 m' b_y 0=Some(Val.load_result Mint32(Vint(Int.repr y)))).
     eapply(apply_writes_written_load(firstn 1(harness_tail_writes bs bx b_y x y))(skipn 2(harness_tail_writes bs bx b_y x y))m m' Mint32 b_y 0(Vint(Int.repr y)));[exact W|].
     cbn[harness_tail_writes firstn skipn];repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition congruence.
   + intros ofs[EQ|[EQ|[EQ|EQ]]];subst ofs.
     * change(Mem.load Mint32 m' bs 20=Some(Val.load_result Mint32(Vint Int.zero))).
       eapply(apply_writes_written_load(firstn 2(harness_tail_writes bs bx b_y x y))(skipn 3(harness_tail_writes bs bx b_y x y))m m' Mint32 bs 20(Vint Int.zero));[exact W|].
       cbn[harness_tail_writes firstn skipn];repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition lia.
     * change(Mem.load Mint32 m' bs 24=Some(Val.load_result Mint32(Vint Int.zero))).
       eapply(apply_writes_written_load(firstn 3(harness_tail_writes bs bx b_y x y))(skipn 4(harness_tail_writes bs bx b_y x y))m m' Mint32 bs 24(Vint Int.zero));[exact W|].
       cbn[harness_tail_writes firstn skipn];repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition lia.
     * change(Mem.load Mint32 m' bs 28=Some(Val.load_result Mint32(Vint Int.zero))).
       eapply(apply_writes_written_load(firstn 4(harness_tail_writes bs bx b_y x y))(skipn 5(harness_tail_writes bs bx b_y x y))m m' Mint32 bs 28(Vint Int.zero));[exact W|].
       cbn[harness_tail_writes firstn skipn];repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition lia.
     * change(Mem.load Mint32 m' bs 32=Some(Val.load_result Mint32(Vint Int.zero))).
       eapply(apply_writes_written_load(firstn 5(harness_tail_writes bs bx b_y x y))(skipn 6(harness_tail_writes bs bx b_y x y))m m' Mint32 bs 32(Vint Int.zero));[exact W|].
       cbn[harness_tail_writes firstn skipn];repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition lia.
Qed.
Lemma harness_tail_ready m m' bo bs ba bw br br1 bx b_y sb tb x y:
 warm_ready m br bs sb tb x y->NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb)->
 apply_writes(harness_tail_writes bs bx b_y x y)m=Some m'->warm_ready m' br bs sb tb x y.
Proof.
 intros R ND W;unfold harness_block_list in ND.
 inversion ND as[|? ? N1 D1];subst;clear ND.
 inversion D1 as[|? ? N2 D2];subst;clear D1.
 inversion D2 as[|? ? N3 D3];subst;clear D2.
 inversion D3 as[|? ? N4 D4];subst;clear D3.
 inversion D4 as[|? ? NY D5];subst;clear D4.
 inversion D5 as[|? ? NX D6];subst;clear D5.
 inversion D6 as[|? ? NO D7];subst;clear D6.
 inversion D7 as[|? ? NS D8];subst;clear D7.
 inversion D8 as[|? ? NST D9];subst;clear D8.
 assert(XS:bx<>bs)by(intro E;subst;apply NX;cbn;tauto).
 assert(XT:bx<>tb)by(intro E;subst;apply NX;cbn;tauto).
 assert(XST:bx<>sb)by(intro E;subst;apply NX;cbn;tauto).
 assert(YS:b_y<>bs)by(intro E;subst;apply NY;cbn;tauto).
 assert(YT:b_y<>tb)by(intro E;subst;apply NY;cbn;tauto).
 assert(YST:b_y<>sb)by(intro E;subst;apply NY;cbn;tauto).
 assert(STB:bs<>tb)by(intro E;subst;apply NS;cbn;tauto).
 assert(SSB:bs<>sb)by(intro E;subst;apply NS;cbn;tauto).
 clear N1 N2 N3 N4 NX NY NO NS NST D9.
 destruct R as[SS TS TABLE T0 TE ST YAW TAG FORMAT XX YY HEAD OP SP RN VALID BX BY].
 constructor.
 - exact SS.
 - exact TS.
 - intros n BN;rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint16signed tb(2*n)W);[apply TABLE;exact BN|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition congruence.
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint16signed tb 0 W);[exact T0|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint16signed tb 12866 W);[exact TE|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint8unsigned sb 436 W);[exact ST|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint32 sb 464 W);[exact YAW|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint32 bs 0 W);[exact TAG|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint32 bs 4 W);[exact FORMAT|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint32 bs 8 W);[exact XX|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint32 bs 12 W);[exact YY|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - rewrite(apply_writes_load_other(harness_tail_writes bs bx b_y x y)m m' Mint32 bs 16 W);[exact HEAD|].
   unfold harness_tail_writes;repeat constructor;unfold write_disjoint;cbn[write_block write_chunk write_offset size_chunk];intuition (congruence || lia).
 - intros ofs B;eapply apply_writes_perm;[exact W|apply OP;exact B].
 - intros ofs B;eapply apply_writes_perm;[exact W|apply SP;exact B].
 - exact RN.
 - eapply Forall_impl;[|exact VALID];intros;eapply apply_writes_valid;eauto.
 - exact BX.
 - exact BY.
Qed.

Lemma kept_range m m' b lo hi k p:memory_kept m m'->Mem.range_perm m b lo hi k p->Mem.range_perm m' b lo hi k p.
Proof. intros K R ofs B;apply(proj2 K);apply R;exact B. Qed.
Lemma writes_kept ws m m':apply_writes ws m=Some m'->memory_kept m m'.
Proof.
 revert m;induction ws as[|[[[c b]ofs]v]ws IH];intros m W;cbn[apply_writes]in W.
 - inversion W;apply memory_kept_refl.
 - destruct(Mem.store c m b ofs v)as[ma|]eqn:S;try discriminate.
   eapply memory_kept_trans;[eapply store_kept;exact S|apply IH;exact W].
Qed.
Lemma initial_state_full m0 m1 m2 m bo bs sb tb x y:
 Genv.init_mem P.prog=Some m0->Mem.alloc m0 0 12=(m1,bo)->Mem.alloc m1 0 36=(m2,bs)->
 apply_writes(attitude_writes bs sb x y)m2=Some m->warm_ready m bo bs sb tb x y->
 Mem.range_perm m sb 0 656 Cur Writable.
Proof.
 intros INIT A1 A2 W R.
 destruct actual_state_symbol_exists as[sb0[SYM VAR]].
 pose proof(ready_state_symbol _ _ _ _ _ _ _ R)as SYM0;rewrite SYM in SYM0;injection SYM0 as EQ;subst sb0.
 pose proof(source_initial_range P.prog m0 sb P.v_state INIT VAR)as PERM.
 change(Mem.range_perm m0 sb 0 656 Cur Writable)in PERM.
 eapply kept_range;[eapply writes_kept;exact W|].
 eapply kept_range;[eapply alloc_kept;exact A2|].
 eapply kept_range;[eapply alloc_kept;exact A1|exact PERM].
Qed.

Lemma writes_restricted ws m m':apply_writes ws m=Some m'->memory_restricted m m'.
Proof.
 revert m;induction ws as[|[[[c b]ofs]v]ws IH];intros m W;cbn[apply_writes]in W.
 - inversion W;apply restricted_refl.
 - destruct(Mem.store c m b ofs v)as[ma|]eqn:S;try discriminate.
   eapply restricted_trans;[eapply store_restricted;exact S|apply IH;exact W].
Qed.
Lemma restricted_bound m mf b:
 memory_restricted m mf->Mem.valid_block m b->
 (forall ofs,Mem.perm m b ofs Max Nonempty->0<=ofs<12868)->
 forall ofs,Mem.perm mf b ofs Max Nonempty->0<=ofs<12868.
Proof. intros K VB B ofs P;apply B;eapply(proj2 K);eauto. Qed.
Local Transparent X.ge.
Lemma initial_table_max m0 m1 m2 m bo bs sb tb x y:
 Genv.init_mem P.prog=Some m0->Mem.alloc m0 0 12=(m1,bo)->Mem.alloc m1 0 36=(m2,bs)->
 apply_writes(attitude_writes bs sb x y)m2=Some m->warm_ready m bo bs sb tb x y->
 forall ofs,Mem.perm m tb ofs Max Nonempty->0<=ofs<12868.
Proof.
 intros INIT A1 A2 W R.
 destruct actual_table_symbol_exists as[tb0[SYM VAR]].
 pose proof(ready_table_symbol _ _ _ _ _ _ _ R)as SYM0;rewrite SYM in SYM0;injection SYM0 as EQ;subst tb0.
 assert(VB:Mem.valid_block m0 tb).
 { exact(@Genv.find_var_info_not_fresh Csyntax.fundef Ctypes.type(Ctypes.program_of_program P.prog)tb P.v_pprz_trig_int m0 INIT VAR). }
 assert(K:memory_restricted m0 m).
 { eapply restricted_trans;[eapply alloc_restricted;exact A1|].
   eapply restricted_trans;[eapply alloc_restricted;exact A2|]. eapply writes_restricted;exact W. }
 eapply restricted_bound;[exact K|exact VB|].
 intros ofs PERM.
 pose proof(proj1(proj2(@Genv.init_mem_characterization Csyntax.fundef Ctypes.type(Ctypes.program_of_program P.prog)tb P.v_pprz_trig_int m0 VAR INIT))ofs Max Nonempty PERM)as[B _].
 change(0<=ofs<12868)in B;exact B.
Qed.
Local Opaque X.ge.
Theorem harness_resources_inhabited x y:
 -2858<=x<=2858->-2858<=y<=2858->
 exists e m bo bs ba bw br br1 bx b_y sb tb,HarnessResources e m bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros BX BY.
 destruct(actual_warm_memory_exists x y BX BY)as[m0[m1[m2[mw[bo[bs[sb[tb[INIT[A1[A2[W[R FRAME]]]]]]]]]]]]].
 pose proof(initial_state_full _ _ _ _ _ _ _ _ _ _ INIT A1 A2 W R)as STATE.
 pose proof(initial_table_max _ _ _ _ _ _ _ _ _ _ INIT A1 A2 W R)as TMAX.
 assert(BO:Mem.range_perm mw bo 0 12 Cur Freeable).
 { eapply kept_range;[eapply writes_kept;exact W|].
   eapply kept_range;[eapply alloc_kept;exact A2|].
   intros ofs B;eapply Mem.perm_alloc_2;[exact A1|exact B]. }
 assert(BS:Mem.range_perm mw bs 0 36 Cur Freeable).
 { eapply kept_range;[eapply writes_kept;exact W|]. intros ofs B;eapply Mem.perm_alloc_2;[exact A2|exact B]. }
 destruct(Mem.alloc mw 0 4)as[m3 bx]eqn:A3.
 destruct(Mem.alloc m3 0 4)as[m4 b_y]eqn:A4.
 destruct(Mem.alloc m4 0 12)as[m5 ba]eqn:A5.
 destruct(Mem.alloc m5 0 12)as[m6 bw]eqn:A6.
 destruct(Mem.alloc m6 0 12)as[m7 br]eqn:A7.
 destruct(Mem.alloc m7 0 12)as[m8 br1]eqn:A8.
 pose proof(ready_distinct _ _ _ _ _ _ _ R)as ND0.
 pose proof(ready_valid _ _ _ _ _ _ _ R)as V0.
 destruct(alloc_cons_nodup _ _ _ _ _ _ A3 ND0 V0)as[ND1 V1].
 destruct(alloc_cons_nodup _ _ _ _ _ _ A4 ND1 V1)as[ND2 V2].
 destruct(alloc_cons_nodup _ _ _ _ _ _ A5 ND2 V2)as[ND3 V3].
 destruct(alloc_cons_nodup _ _ _ _ _ _ A6 ND3 V3)as[ND4 V4].
 destruct(alloc_cons_nodup _ _ _ _ _ _ A7 ND4 V4)as[ND5 V5].
 destruct(alloc_cons_nodup _ _ _ _ _ _ A8 ND5 V5)as[ND6 V6].
 assert(K:memory_kept mw m8).
 { eapply memory_kept_trans;[eapply alloc_kept;exact A3|].
   eapply memory_kept_trans;[eapply alloc_kept;exact A4|].
   eapply memory_kept_trans;[eapply alloc_kept;exact A5|].
   eapply memory_kept_trans;[eapply alloc_kept;exact A6|].
   eapply memory_kept_trans;[eapply alloc_kept;exact A7|].
   eapply alloc_kept;exact A8. }
 assert(KMAX:memory_restricted mw m8).
 { eapply restricted_trans;[eapply alloc_restricted;exact A3|].
   eapply restricted_trans;[eapply alloc_restricted;exact A4|].
   eapply restricted_trans;[eapply alloc_restricted;exact A5|].
   eapply restricted_trans;[eapply alloc_restricted;exact A6|].
   eapply restricted_trans;[eapply alloc_restricted;exact A7|].
   eapply alloc_restricted;exact A8. }
 assert(F:Mem.unchanged_on(entry_old mw)mw m8).
 { eapply Mem.unchanged_on_trans;[eapply Mem.alloc_unchanged_on;exact A3|].
   eapply Mem.unchanged_on_trans;[eapply Mem.alloc_unchanged_on;exact A4|].
   eapply Mem.unchanged_on_trans;[eapply Mem.alloc_unchanged_on;exact A5|].
   eapply Mem.unchanged_on_trans;[eapply Mem.alloc_unchanged_on;exact A6|].
   eapply Mem.unchanged_on_trans;[eapply Mem.alloc_unchanged_on;exact A7|].
   eapply Mem.alloc_unchanged_on;exact A8. }
 assert(F3:Mem.range_perm m8 bx 0 4 Cur Freeable).
 { eapply kept_range;[eapply alloc_kept;exact A8|].
   eapply kept_range;[eapply alloc_kept;exact A7|].
   eapply kept_range;[eapply alloc_kept;exact A6|].
   eapply kept_range;[eapply alloc_kept;exact A5|].
   eapply kept_range;[eapply alloc_kept;exact A4|].
   intros ofs B;eapply Mem.perm_alloc_2;[exact A3|exact B]. }
 assert(F4:Mem.range_perm m8 b_y 0 4 Cur Freeable).
 { eapply kept_range;[eapply alloc_kept;exact A8|].
   eapply kept_range;[eapply alloc_kept;exact A7|].
   eapply kept_range;[eapply alloc_kept;exact A6|].
   eapply kept_range;[eapply alloc_kept;exact A5|].
   intros ofs B;eapply Mem.perm_alloc_2;[exact A4|exact B]. }
 assert(F5:Mem.range_perm m8 ba 0 12 Cur Freeable).
 { eapply kept_range;[eapply alloc_kept;exact A8|].
   eapply kept_range;[eapply alloc_kept;exact A7|].
   eapply kept_range;[eapply alloc_kept;exact A6|].
   intros ofs B;eapply Mem.perm_alloc_2;[exact A5|exact B]. }
 assert(F6:Mem.range_perm m8 bw 0 12 Cur Freeable).
 { eapply kept_range;[eapply alloc_kept;exact A8|].
   eapply kept_range;[eapply alloc_kept;exact A7|].
   intros ofs B;eapply Mem.perm_alloc_2;[exact A6|exact B]. }
 assert(F7:Mem.range_perm m8 br 0 12 Cur Freeable).
 { eapply kept_range;[eapply alloc_kept;exact A8|].
   intros ofs B;eapply Mem.perm_alloc_2;[exact A7|exact B]. }
 assert(F8:Mem.range_perm m8 br1 0 12 Cur Freeable).
 { intros ofs B;eapply Mem.perm_alloc_2;[exact A8|exact B]. }
 assert(BS8:Mem.range_perm m8 bs 0 36 Cur Freeable)by(eapply kept_range;eauto).
 assert(BO8:Mem.range_perm m8 bo 0 12 Cur Freeable)by(eapply kept_range;eauto).
 assert(R8:warm_ready m8 br bs sb tb x y).
 { eapply warm_ready_after_frame;[exact R|exact F| | | |].
   - intros ofs B;eapply Mem.perm_implies;[apply F7;exact B|constructor].
   - pose proof(nodup_initial_ready bo bs sb tb bx b_y ba bw br br1 ND6)as D;inversion D;cbn in *;intuition congruence.
   - pose proof(nodup_initial_ready bo bs sb tb bx b_y ba bw br br1 ND6)as D;inversion D;cbn in *;intuition congruence.
   - pose proof(nodup_initial_ready bo bs sb tb bx b_y ba bw br br1 ND6)as D;inversion D;cbn in *;intuition congruence. }
 destruct(apply_writes_exists(harness_tail_writes bs bx b_y x y)m8(harness_tail_access _ _ _ _ _ _ BS8 F3 F4))as[m WR].
 assert(KW:memory_kept m8 m)by(eapply writes_kept;exact WR).
 assert(NDXY:NoDup[bx;b_y;bs]).
 { assert(D:NoDup[br1;br;bw;ba;bo;sb;tb;bx;b_y;bs]).
   { eapply NoDup_incl_NoDup;[exact ND6|cbn;lia|]. unfold incl;intros v IN;cbn in *;tauto. }
   do 7 (apply NoDup_cons_iff in D;destruct D as[_ D]);exact D. }
 destruct(harness_tail_loads _ _ _ _ _ _ _ NDXY WR)as[LX[LY ZERO]].
 assert(FREE:local_freeable m(harness_env bx b_y bs bo ba bw br br1)).
 { unfold local_freeable;apply harness_env_freeable;intros ofs B;apply(proj2 KW);first[apply F3|apply F4|apply BS8|apply BO8|apply F5|apply F6|apply F7|apply F8];exact B. }
 assert(ND8:NoDup[bx;b_y;bs;bo;ba;bw;br;br1]).
 { assert(D:NoDup[sb;tb;bx;b_y;bs;bo;ba;bw;br;br1]).
   { eapply NoDup_incl_NoDup;[exact ND6|cbn;lia|]. unfold incl;intros v IN;cbn in *;tauto. }
   do 2 (apply NoDup_cons_iff in D;destruct D as[_ D]);exact D. }
 exists(harness_env bx b_y bs bo ba bw br br1),m,bo,bs,ba,bw,br,br1,bx,b_y,sb,tb.
 constructor.
 - reflexivity.
 - eapply harness_tail_ready;[exact R8|exact ND6|exact WR].
 - exact ND6.
 - eapply Forall_impl;[|exact V6];intros;eapply valid_earlier;[exact(proj1 KW)|assumption].
 - exact LX.
 - exact LY.
 - exact ZERO.
 - eapply kept_range;[exact KW|eapply kept_range;eauto].
 - exact FREE.
 - apply harness_env_valid;exact FREE.
 - apply harness_env_separated;exact ND8.
 - eapply restricted_bound;[eapply restricted_trans;[exact KMAX|eapply writes_restricted;exact WR]| |exact TMAX].
   eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact(ready_table_zero _ _ _ _ _ _ _ R)|constructor].
Qed.

Lemma access_range m m' b lo hi p:access_preserved m m'->Mem.range_perm m b lo hi Cur p->Mem.range_perm m' b lo hi Cur p.
Proof.
 intros A R ofs B.
 assert(V:Mem.valid_access m Mint8unsigned b ofs p).
 { split;[intros i I;apply R;cbn[size_chunk]in I;lia|exists ofs;cbn;lia]. }
 pose proof(A _ _ _ _ V)as[V' _];apply V';cbn[size_chunk];lia.
Qed.
Lemma access_storebytes m b ofs bytes m':Mem.storebytes m b ofs bytes=Some m'->access_preserved m m'.
Proof. intros S ch b' ofs' p [R A];split;[intros i B;eapply Mem.perm_storebytes_1;eauto|exact A]. Qed.
Lemma access_store c m b ofs v m':Mem.store c m b ofs v=Some m'->access_preserved m m'.
Proof. intros S ch b' ofs' p [R A];split;[intros i B;eapply Mem.perm_store_1;eauto|exact A]. Qed.
Lemma access_trans m ma mf:access_preserved m ma->access_preserved ma mf->access_preserved m mf.
Proof. intros A B ch b ofs p V;apply B,A,V. Qed.
Lemma nodup_split_distinct(A:Type)(l r:list A):NoDup(l++r)->forall b,In b l->forall c,In c r->b<>c.
Proof.
 induction l as[|a l IH];intros D b B c C;[contradiction|].
 inversion D as[|? ? N T];subst;destruct B as[EQ|B];[subst b;intro EQ;subst c;apply N;apply in_or_app;right;exact C|eapply IH;eauto].
Qed.
Lemma harness_core_separation bo bs ba bw br br1 bx b_y sb tb:
 NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb)->
 forall out,In out[bo;ba;bw;br;br1]->forall core,In core[bx;b_y;bs;sb;tb]->out<>core.
Proof.
 intros ND.
 assert(D:NoDup([bo;ba;bw;br;br1]++[bx;b_y;bs;sb;tb])).
 { eapply NoDup_incl_NoDup;[exact ND|cbn;lia|]. unfold incl;intros v IN;cbn[harness_block_list In app]in *;tauto. }
 exact(nodup_split_distinct _ _ _ D).
Qed.
Definition core_old(m:mem)(bx b_y sb tb:block)(b:block)(_ofs:Z):Prop:=Mem.valid_block m b/\In b[bx;b_y;sb;tb].
Record HarnessObservation(e:env)(m:mem)(bo bs ba bw br br1 bx b_y sb tb:block)(x y:Z):Prop:={
 observation_environment:e=harness_env bx b_y bs bo ba bw br br1;
 observation_distinct:NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb);
 observation_freeable:local_freeable m e;
 observation_env_valid:env_valid m e;
 observation_env_separated:env_separated e;
 observation_state_symbol:Genv.find_symbol X.ge P._state=Some sb;
 observation_table_symbol:Genv.find_symbol X.ge P._pprz_trig_int=Some tb;
 observation_x:Mem.load Mint32 m bx 0=Some(Vint(Int.repr x));
 observation_y:Mem.load Mint32 m b_y 0=Some(Vint(Int.repr y));
 observation_status:Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2));
 observation_yaw:Mem.load Mint32 m sb 464=Some(Vint Int.zero);
 observation_sin0:Mem.load Mint16signed m tb 0=Some(Vint Int.zero);
 observation_cos0:Mem.load Mint16signed m tb 12866=Some(Vint(Int.repr 16383));
 observation_table:forall n,0<=n<6434->Mem.load Mint16signed m tb(2*n)=Some(Vint(Int.repr(nth(Z.to_nat n)attitude_table_values 0)));
 observation_state_range:Mem.range_perm m sb 0 656 Cur Writable;
 observation_input_range:Mem.range_perm m bs 0 36 Cur Freeable;
 observation_table_max:forall ofs,Mem.perm m tb ofs Max Nonempty->0<=ofs<12868
}.
Lemma resources_observation e m bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessResources e m bo bs ba bw br br1 bx b_y sb tb x y->HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros R;destruct R as[ENV READY ND VB LX LY ZERO STATE FREE VALID SEP TMAX].
 destruct READY as[SS TS TAB S0 C0 ST YAW TAG F XX YY HEAD OUT SP RN RV BX BY].
 constructor;try assumption.
 subst e;apply(FREE H._input bs(sp_ty));reflexivity.
Qed.
Lemma observation_after e m mf bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->
 access_preserved m mf->Mem.unchanged_on(core_old m bx b_y sb tb)m mf->
 HarnessObservation e mf bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros O A F;destruct O as[ENV ND FREE VALID SEP SS TS LX LY ST YAW S0 C0 TAB STATE INPUT TMAX].
 assert(FREE':local_freeable mf e)by(intros id b ty L;eapply access_range;[exact A|eapply FREE;exact L]).
 assert(VB:forall b,In b[bx;b_y;sb;tb]->Mem.valid_block m b).
 { intros b IN;cbn[In]in IN;destruct IN as[EQ|[EQ|[EQ|[EQ|[]]]]];subst b.
   - eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LX|constructor].
   - eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact LY|constructor].
   - eapply Mem.perm_valid_block;apply(STATE 0);lia.
   - eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact S0|constructor]. }
 constructor;try assumption.
 - subst e;apply harness_env_valid;exact FREE'.
 - eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|exact LX].
 - eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|exact LY].
 - eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|exact ST].
 - eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|exact YAW].
 - eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|exact S0].
 - eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|exact C0].
 - intros n B;eapply Mem.load_unchanged_on;[exact F|intros;split;[apply VB;cbn;tauto|cbn;tauto]|apply TAB;exact B].
 - eapply access_range;eauto.
 - eapply access_range;eauto.
 - intros ofs P;apply TMAX;eapply Mem.perm_unchanged_on_2;[exact F|split;[apply VB;cbn;tauto|cbn;tauto]|apply VB;cbn;tauto|exact P].
Qed.

Lemma harness_observation_separation bo bs ba bw br br1 bx b_y sb tb:
 NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb)->
 forall out,In out[bo;ba;bw;br;br1;bs]->forall core,In core[bx;b_y;sb;tb]->out<>core.
Proof.
 intros ND.
 assert(D:NoDup([bo;ba;bw;br;br1;bs]++[bx;b_y;sb;tb])).
 { eapply NoDup_incl_NoDup;[exact ND|cbn;lia|]. unfold incl;intros v IN;cbn[harness_block_list In app]in *;tauto. }
 exact(nodup_split_distinct _ _ _ D).
Qed.
Lemma observation_operation e m mf bo bs ba bw br br1 bx b_y sb tb x y out:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->In out[bo;ba;bw;br;br1;bs]->
 access_preserved m mf->Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>out)m mf->
 HarnessObservation e mf bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros O OUT A F;eapply observation_after;[exact O|exact A|].
 eapply Mem.unchanged_on_implies;[exact F|]. intros b ofs [VB IN] _;split;[exact VB|].
 intro EQ;subst b;eapply(harness_observation_separation _ _ _ _ _ _ _ _ _ _(observation_distinct _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)out OUT out IN);reflexivity.
Qed.
Lemma outside_frame m mf out:
 Mem.unchanged_on(fun b ofs=>b<>out\/ofs<0\/12<=ofs)m mf->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>out)m mf.
Proof. intros F;eapply Mem.unchanged_on_implies;[exact F|];intros b ofs [_ NE] _;left;exact NE. Qed.
Record InputValues(m:mem)(bs:block)(x y:Z):Prop:={
 input_tag:Mem.load Mint32 m bs 0=Some(Vint(Int.repr 2));
 input_format:Mem.load Mint32 m bs 4=Some(Vint Int.zero);
 input_x:Mem.load Mint32 m bs 8=Some(Vint(Int.repr x));
 input_y:Mem.load Mint32 m bs 12=Some(Vint(Int.repr y));
 input_heading:Mem.load Mint32 m bs 16=Some(Vint Int.zero)
}.
Lemma ready_input_values m ret bs sb tb x y:warm_ready m ret bs sb tb x y->InputValues m bs x y.
Proof. intros R;constructor;[exact(ready_tag _ _ _ _ _ _ _ R)|exact(ready_format _ _ _ _ _ _ _ R)|exact(ready_x _ _ _ _ _ _ _ R)|exact(ready_y _ _ _ _ _ _ _ R)|exact(ready_heading _ _ _ _ _ _ _ R)]. Qed.
Lemma input_values_operation m mf bs x y out:
 InputValues m bs x y->bs<>out->Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>out)m mf->InputValues mf bs x y.
Proof.
 intros I NE F;destruct I as[T FMT X Y HD].
 assert(VB:Mem.valid_block m bs).
 { eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact T|constructor]. }
 constructor;eapply Mem.load_unchanged_on;try exact F;try(intros;split;assumption);assumption.
Qed.
Lemma second_return_nodup bo bs ba bw br br1 bx b_y sb tb:
 NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb)->NoDup[br1;bs;sb;tb].
Proof.
 intros N;assert(D:NoDup[br;bw;ba;b_y;bx;bo;br1;bs;sb;tb]).
 { eapply NoDup_incl_NoDup;[exact N|cbn;lia|]. unfold incl;intros v IN;cbn[harness_block_list In]in *;tauto. }
 do 6(apply NoDup_cons_iff in D;destruct D as[_ D]);exact D.
Qed.
Lemma observation_ready e m bo bs ba bw br br1 bx b_y sb tb x y ux uy ret:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->InputValues m bs ux uy->
 NoDup[ret;bs;sb;tb]->Mem.range_perm m ret 0 12 Cur Writable->
 -2858<=ux<=2858->-2858<=uy<=2858->warm_ready m ret bs sb tb ux uy.
Proof.
 intros O I ND OUT BX BY.
 destruct O as[ENV DN FREE VALID SEP SS TS LX LY ST YAW S0 C0 TAB STATE INPUT TMAX].
 destruct I as[T F X Y HD]. constructor;try assumption.
 - intros ofs B;eapply Mem.perm_implies;[apply INPUT;exact B|constructor].
 - repeat constructor.
   + eapply Mem.perm_valid_block;apply(OUT 0);lia.
   + eapply Mem.perm_valid_block;apply(INPUT 0);lia.
   + eapply Mem.perm_valid_block;apply(STATE 0);lia.
   + eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact S0|constructor].
Qed.
Definition warm_call_post(m:mem)(ret:block)(x y:Z)(v:val)(mf:mem):Prop:=
 v=Vundef/\Mem.loadbytes mf ret 0 12=Some(entry_symbolic_bytes x y)/\access_preserved m mf/\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>ret)m mf.
Lemma original_warm_call_total m ret bs sb tb x y:warm_ready m ret bs sb tb x y->
 Total.total X.ge(warm_call_post m ret x y)(X.entry[Vptr ret Ptrofs.zero;Vptr bs Ptrofs.zero]m).
Proof. intros R;eapply warm_entry_total_cont;[exact R|];intros mf B A F;constructor;unfold warm_call_post;auto. Qed.
Lemma warm_call_all_returns m ret bs x y v mf t:
 Total.total X.ge(warm_call_post m ret x y)(X.entry[Vptr ret Ptrofs.zero;Vptr bs Ptrofs.zero]m)->
 star Csem.step X.ge(X.entry[Vptr ret Ptrofs.zero;Vptr bs Ptrofs.zero]m)t(Returnstate v Kstop mf)->
 warm_call_post m ret x y v mf.
Proof. intros T S;eapply Total.total_result;eauto. Qed.

Lemma kept_access m mf:memory_kept m mf->access_preserved m mf.
Proof. intros K c b ofs p[R A];split;[intros i B;apply(proj2 K),R,B|exact A]. Qed.
Lemma reset_input_exists m bs x y:
 InputValues m bs x y->Mem.range_perm m bs 0 36 Cur Freeable->
 exists mx mf,Mem.store Mint32 m bs 8(Vint(Int.repr 2858))=Some mx/\
 Mem.store Mint32 mx bs 12(Vint(Int.repr 2858))=Some mf/\InputValues mf bs 2858 2858/\
 access_preserved m mf/\Mem.unchanged_on(fun b _=>Mem.valid_block m b/\b<>bs)m mf.
Proof.
 intros I R.
 assert(W:Mem.range_perm m bs 0 36 Cur Writable)by(intros ofs B;eapply Mem.perm_implies;[apply R;exact B|constructor]).
 assert(A8:Mem.valid_access m Mint32 bs 8 Writable).
 { eapply access_from_range;[exact W|lia|cbn;lia|exists 2;reflexivity]. }
 destruct(Mem.valid_access_store _ _ _ _(Vint(Int.repr 2858))A8)as[mx SX].
 assert(A12:Mem.valid_access mx Mint32 bs 12 Writable).
 { eapply Mem.store_valid_access_1;[exact SX|]. eapply access_from_range;[exact W|lia|cbn;lia|exists 3;reflexivity]. }
 destruct(Mem.valid_access_store _ _ _ _(Vint(Int.repr 2858))A12)as[mf SY].
 exists mx,mf;split;[exact SX|]. split;[exact SY|]. split.
 - destruct I as[T F X Y HD];constructor.
   + rewrite(Mem.load_store_other _ _ _ _ _ _ SY);[rewrite(Mem.load_store_other _ _ _ _ _ _ SX);[exact T|right;cbn;lia]|right;cbn;lia].
   + rewrite(Mem.load_store_other _ _ _ _ _ _ SY);[rewrite(Mem.load_store_other _ _ _ _ _ _ SX);[exact F|right;cbn;lia]|right;cbn;lia].
   + rewrite(Mem.load_store_other _ _ _ _ _ _ SY);[rewrite(Mem.load_store_same _ _ _ _ _ _ SX);reflexivity|right;cbn;lia].
   + rewrite(Mem.load_store_same _ _ _ _ _ _ SY);reflexivity.
   + rewrite(Mem.load_store_other _ _ _ _ _ _ SY);[rewrite(Mem.load_store_other _ _ _ _ _ _ SX);[exact HD|right;cbn;lia]|right;cbn;lia].
 - split.
   + eapply access_trans;eapply access_store;eauto.
   + eapply Mem.unchanged_on_trans.
     * eapply Mem.store_unchanged_on;[exact SX|];intros ofs B [_ NE];apply NE;reflexivity.
     * eapply Mem.store_unchanged_on;[exact SY|];intros ofs B [_ NE];apply NE;reflexivity.
Qed.
Lemma observation_outputs_writable e m bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->
 Mem.range_perm m bo 0 12 Cur Writable/\Mem.range_perm m ba 0 12 Cur Writable/\
 Mem.range_perm m bw 0 12 Cur Writable/\Mem.range_perm m br 0 12 Cur Writable/\Mem.range_perm m br1 0 12 Cur Writable.
Proof.
 intros O;pose proof(observation_freeable _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)as FREE.
 pose proof(observation_environment _ _ _ _ _ _ _ _ _ _ _ _ _ _ O)as ENV;subst e.
 repeat split;intros ofs B.
 - eapply Mem.perm_implies;[exact(FREE H._output bo eu_ty eq_refl ofs B)|constructor].
 - eapply Mem.perm_implies;[exact(FREE H._actual ba eu_ty eq_refl ofs B)|constructor].
 - eapply Mem.perm_implies;[exact(FREE H._words bw(tarray tuint 3)eq_refl ofs B)|constructor].
 - eapply Mem.perm_implies;[exact(FREE H.__res br eu_ty eq_refl ofs B)|constructor].
 - eapply Mem.perm_implies;[exact(FREE H.__res__1 br1 eu_ty eq_refl ofs B)|constructor].
Qed.
Lemma nodup_first_two(A:Type)(a b:A)(l:list A):NoDup(a::b::l)->a<>b.
Proof. intros D;inversion D;intro E;apply H1;left;symmetry;exact E. Qed.
Lemma harness_copy_separation bo bs ba bw br br1 bx b_y sb tb:
 NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb)->br<>bo/\br1<>ba/\ba<>bw.
Proof.
 intros ND;split.
 - assert(D:NoDup[br;bo;br1;bw;ba;b_y;bx;bs;sb;tb]).
   { eapply NoDup_incl_NoDup;[exact ND|cbn;lia|]. unfold incl;intros v IN;cbn[harness_block_list In]in *;tauto. }
   eapply nodup_first_two;exact D.
 - split.
   + assert(D:NoDup[br1;ba;br;bo;bw;b_y;bx;bs;sb;tb]).
     { eapply NoDup_incl_NoDup;[exact ND|cbn;lia|]. unfold incl;intros v IN;cbn[harness_block_list In]in *;tauto. }
     eapply nodup_first_two;exact D.
   + assert(D:NoDup[ba;bw;br1;br;bo;b_y;bx;bs;sb;tb]).
     { eapply NoDup_incl_NoDup;[exact ND|cbn;lia|]. unfold incl;intros v IN;cbn[harness_block_list In]in *;tauto. }
     eapply nodup_first_two;exact D.
Qed.

Lemma output_not_input bo bs ba bw br br1 bx b_y sb tb out:
 NoDup(harness_block_list bo bs ba bw br br1 bx b_y sb tb)->In out[bo;ba;bw;br;br1]->bs<>out.
Proof.
 intros N IN EQ;subst out;eapply(harness_core_separation _ _ _ _ _ _ _ _ _ _ N bs IN bs);[cbn;tauto|reflexivity].
Qed.
Record FirstCallPacket(e:env)(m0 m1:mem)(bo bs ba bw br br1 bx b_y sb tb:block)(x y:Z):Prop:={
 first_initial_resources:HarnessResources e m0 bo bs ba bw br br1 bx b_y sb tb x y;
 first_call_total:Total.total X.ge(warm_call_post m0 br x y)(X.entry[Vptr br Ptrofs.zero;Vptr bs Ptrofs.zero]m0);
 first_call_and_copy:exists mr t,
  star Csem.step X.ge(X.entry[Vptr br Ptrofs.zero;Vptr bs Ptrofs.zero]m0)t(Returnstate Vundef Kstop mr)/\
  Mem.loadbytes mr br 0 12=Some(entry_symbolic_bytes x y)/\EulerCopy mr br bo(entry_symbolic_bytes x y)m1;
 first_observation:HarnessObservation e m1 bo bs ba bw br br1 bx b_y sb tb x y;
 first_input_values:InputValues m1 bs x y;
 first_output_bytes:Mem.loadbytes m1 bo 0 12=Some(entry_symbolic_bytes x y)
}.
Theorem first_call_packet_exists e m0 bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessResources e m0 bo bs ba bw br br1 bx b_y sb tb x y->
 exists m1,FirstCallPacket e m0 m1 bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros R.
 pose proof(resources_ready _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as READY.
 pose proof(resources_distinct _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as ND.
 pose proof(resources_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as O0.
 pose proof(ready_input_values _ _ _ _ _ _ _ READY)as I0.
 pose proof(original_warm_call_total _ _ _ _ _ _ _ READY)as TC.
 destruct(warm_entry_run _ _ _ _ _ _ _ READY)as[mr[t[RUN[BYTES[ACCESS FRAME]]]]].
 assert(OR:HarnessObservation e mr bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=br);[exact O0|cbn;tauto|exact ACCESS|exact FRAME]. }
 assert(IR:InputValues mr bs x y).
 { eapply input_values_operation with(out:=br);[exact I0|eapply output_not_input;[exact ND|cbn;tauto]|exact FRAME]. }
 destruct(harness_copy_separation _ _ _ _ _ _ _ _ _ _ ND)as[NE _].
 destruct(observation_outputs_writable _ _ _ _ _ _ _ _ _ _ _ _ _ _ OR)as[WO _].
 destruct(original_euler_copy_exists mr br bo(entry_symbolic_bytes x y)NE BYTES WO)as[m1 COPY].
 pose proof(outside_frame _ _ _(euler_copy_frame _ _ _ _ _ COPY))as CF.
 assert(O1:HarnessObservation e m1 bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=bo);[exact OR|cbn;tauto|exact(euler_copy_access _ _ _ _ _ COPY)|exact CF]. }
 assert(I1:InputValues m1 bs x y).
 { eapply input_values_operation with(out:=bo);[exact IR|eapply output_not_input;[exact ND|cbn;tauto]|exact CF]. }
 exists m1;constructor;try assumption.
 - exists mr,t;auto.
 - exact(euler_copy_bytes _ _ _ _ _ COPY).
Qed.
Lemma old_frame_access m mf:Mem.unchanged_on(fun b _=>Mem.valid_block m b)m mf->access_preserved m mf.
Proof.
 intros F c b ofs p[R A];split;[|exact A].
 intros i B;eapply Mem.perm_unchanged_on;[exact F|eapply Mem.perm_valid_block;apply R;exact B|apply R;exact B].
Qed.
Lemma observation_old_frame e m mf bo bs ba bw br br1 bx b_y sb tb x y:
 HarnessObservation e m bo bs ba bw br br1 bx b_y sb tb x y->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b)m mf->HarnessObservation e mf bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros O F;eapply observation_after;[exact O|eapply old_frame_access;exact F|].
 eapply Mem.unchanged_on_implies;[exact F|];intros b ofs [VB _] _;exact VB.
Qed.
Lemma input_old_frame m mf bs x y:InputValues m bs x y->
 Mem.unchanged_on(fun b _=>Mem.valid_block m b)m mf->InputValues mf bs x y.
Proof.
 intros I F;destruct I as[T FMT X Y HD].
 assert(VB:Mem.valid_block m bs).
 { eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact T|constructor]. }
 constructor;eapply Mem.load_unchanged_on;try exact F;try(intros;exact VB);assumption.
Qed.

Record TwoCallPacket(e:env)(m0 m1 m7 mr m2 mcopy:mem)(bo bs ba bw br br1 bx b_y sb tb:block)(x y:Z):Prop:={
 two_first_packet:FirstCallPacket e m0 m1 bo bs ba bw br br1 bx b_y sb tb x y;
 two_lookup_frame:Mem.unchanged_on(fun b _=>Mem.valid_block m1 b)m1 m7;
 two_reset_prefix:exists mx,Mem.store Mint32 m7 bs 8(Vint(Int.repr 2858))=Some mx/\Mem.store Mint32 mx bs 12(Vint(Int.repr 2858))=Some mr;
 two_reset_observation:HarnessObservation e mr bo bs ba bw br br1 bx b_y sb tb x y;
 two_second_ready:warm_ready mr br1 bs sb tb 2858 2858;
 two_second_total:Total.total X.ge(warm_call_post mr br1 2858 2858)(X.entry[Vptr br1 Ptrofs.zero;Vptr bs Ptrofs.zero]mr);
 two_second_call_and_copy:exists mh t,
  star Csem.step X.ge(X.entry[Vptr br1 Ptrofs.zero;Vptr bs Ptrofs.zero]mr)t(Returnstate Vundef Kstop mh)/\
  Mem.loadbytes mh br1 0 12=Some(entry_symbolic_bytes 2858 2858)/\EulerCopy mh br1 ba(entry_symbolic_bytes 2858 2858)m2;
 two_second_observation:HarnessObservation e m2 bo bs ba bw br br1 bx b_y sb tb x y;
 two_second_bytes:Mem.loadbytes m2 ba 0 12=Some witness_bytes;
 two_memcpy_observation:ByteCopyObservation X.ge m2 ba bw mcopy;
 two_copied_observation:HarnessObservation e mcopy bo bs ba bw br br1 bx b_y sb tb x y
}.
Theorem two_call_packet_after_lookup e m0 m1 m7 bo bs ba bw br br1 bx b_y sb tb x y:
 FirstCallPacket e m0 m1 bo bs ba bw br br1 bx b_y sb tb x y->
 Mem.unchanged_on(fun b _=>Mem.valid_block m1 b)m1 m7->
 exists mr m2 mcopy,TwoCallPacket e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros FIRST LOOKUP.
 pose proof(first_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST)as O1.
 pose proof(first_input_values _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST)as I1.
 pose proof(observation_distinct _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)as ND.
 assert(O7:HarnessObservation e m7 bo bs ba bw br br1 bx b_y sb tb x y)by(eapply observation_old_frame;eauto).
 assert(I7:InputValues m7 bs x y)by(eapply input_old_frame;eauto).
 destruct(reset_input_exists m7 bs x y I7(observation_input_range _ _ _ _ _ _ _ _ _ _ _ _ _ _ O7))as[mx[mr[SX[SY[IR[AR FR]]]]]].
 assert(OR:HarnessObservation e mr bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=bs);[exact O7|cbn;tauto|exact AR|exact FR]. }
 destruct(observation_outputs_writable _ _ _ _ _ _ _ _ _ _ _ _ _ _ OR)as[_[_[_[_ WR]]]].
 assert(READY:warm_ready mr br1 bs sb tb 2858 2858).
 { eapply observation_ready;[exact OR|exact IR|eapply second_return_nodup;exact ND|exact WR|lia|lia]. }
 pose proof(original_warm_call_total _ _ _ _ _ _ _ READY)as TC.
 destruct(warm_entry_run _ _ _ _ _ _ _ READY)as[mh[t[RUN[BYTES[ACCESS FRAME]]]]].
 assert(OH:HarnessObservation e mh bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=br1);[exact OR|cbn;tauto|exact ACCESS|exact FRAME]. }
 destruct(observation_outputs_writable _ _ _ _ _ _ _ _ _ _ _ _ _ _ OH)as[_[WA _]].
 destruct(harness_copy_separation _ _ _ _ _ _ _ _ _ _ ND)as[_[NE NBW]].
 destruct(original_euler_copy_exists mh br1 ba(entry_symbolic_bytes 2858 2858)NE BYTES WA)as[m2 COPY].
 pose proof(outside_frame _ _ _(euler_copy_frame _ _ _ _ _ COPY))as CF.
 assert(O2:HarnessObservation e m2 bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=ba);[exact OH|cbn;tauto|exact(euler_copy_access _ _ _ _ _ COPY)|exact CF]. }
 assert(B2:Mem.loadbytes m2 ba 0 12=Some witness_bytes).
 { rewrite <-original_concrete_output_bytes;exact(euler_copy_bytes _ _ _ _ _ COPY). }
 destruct(observation_outputs_writable _ _ _ _ _ _ _ _ _ _ _ _ _ _ O2)as[_[_[WW _]]].
 destruct(byte_copy_observation X.ge m2 ba bw NBW B2 WW)as[mcopy MEMCPY].
 assert(OC:HarnessObservation e mcopy bo bs ba bw br br1 bx b_y sb tb x y).
 { eapply observation_operation with(out:=bw);[exact O2|cbn;tauto| |].
   - eapply access_storebytes;exact(copy_store_prefix _ _ _ _ _ MEMCPY).
   - eapply outside_frame;exact(copy_frame _ _ _ _ _ MEMCPY). }
 exists mr,m2,mcopy;constructor;try assumption.
 - exists mx;auto.
 - exists mh,t;auto.
Qed.
Theorem harness_first_packet_inhabited x y:
 -2858<=x<=2858->-2858<=y<=2858->
 exists e m0 m1 bo bs ba bw br br1 bx b_y sb tb,FirstCallPacket e m0 m1 bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros BX BY;destruct(harness_resources_inhabited x y BX BY)as[e[m0[bo[bs[ba[bw[br[br1[bx[b_y[sb[tb R]]]]]]]]]]]].
 destruct(first_call_packet_exists _ _ _ _ _ _ _ _ _ _ _ _ _ _ R)as[m1 FIRST];eauto 15.
Qed.
Print Assumptions harness_resources_inhabited.
Print Assumptions first_call_packet_exists.
Print Assumptions two_call_packet_after_lookup.
Print Assumptions harness_first_packet_inhabited.

(** The nondeterministic declarations are interpreted by the inhabited typed
    resources above. This is the audited original production-GE component
    prefix: original entry, real hidden-result copy, exact original global-only
    lookup assertion, two original input stores, original entry, real copy, and
    original memcpy. No equality with the observer's relocated GE is asserted. *)
Record OriginalHarnessPrefix(e:env)(m0 m1 m7 mr m2 mcopy:mem)(bo bs ba bw br br1 bx b_y sb tb:block)(x y:Z):Prop:={
 prefix_two_calls:TwoCallPacket e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y;
 prefix_lookup_expression:exists t,star Csem.step X.ge
  (ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m1)t(Returnstate(Vint Int.one)Kstop m7)
}.
Theorem original_harness_prefix_inhabited x y:
 -2858<=x<=2858->-2858<=y<=2858->
 exists e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb,
 OriginalHarnessPrefix e m0 m1 m7 mr m2 mcopy bo bs ba bw br br1 bx b_y sb tb x y.
Proof.
 intros BX BY.
 destruct(harness_first_packet_inhabited x y BX BY)as[e[m0[m1[bo[bs[ba[bw[br[br1[bx[b_y[sb[tb FIRST]]]]]]]]]]]]].
 pose proof(first_observation _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST)as O1.
 destruct actual_sine_target as[bsin[SS SF]].
 destruct actual_cosine_target as[bcos[CS CF]].
 set(lookup:=fun n=>Int.repr(nth(Z.to_nat n)attitude_table_values 0)).
 assert(TABLE:forall n,0<=n<6434->Mem.load Mint16signed m1 tb(2*n)=Some(Vint(lookup n))).
 { intros n B;apply(observation_table _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1);exact B. }
 assert(L0:lookup 0=Int.zero).
 { pose proof(TABLE 0 ltac:(lia))as L;change(Mem.load Mint16signed m1 tb 0=Some(Vint(lookup 0)))in L.
   rewrite(observation_sin0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)in L;congruence. }
 assert(LE:lookup 6433=Int.repr 16383).
 { pose proof(TABLE 6433 ltac:(lia))as L;change(Mem.load Mint16signed m1 tb 12866=Some(Vint(lookup 6433)))in L.
   rewrite(observation_cos0 _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)in L;congruence. }
 destruct(original_lookup_fragment_exists m1 tb bsin bcos lookup(observation_table_symbol _ _ _ _ _ _ _ _ _ _ _ _ _ _ O1)SS SF CS CF TABLE L0 LE)as[m7[t[LOOKUP FRAME]]].
 destruct(two_call_packet_after_lookup _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ FIRST FRAME)as[mr[m2[mcopy TWO]]].
 exists e,m0,m1,m7,mr,m2,mcopy,bo,bs,ba,bw,br,br1,bx,b_y,sb,tb;constructor;[exact TWO|exists t;exact LOOKUP].
Qed.
Print Assumptions original_harness_prefix_inhabited.
