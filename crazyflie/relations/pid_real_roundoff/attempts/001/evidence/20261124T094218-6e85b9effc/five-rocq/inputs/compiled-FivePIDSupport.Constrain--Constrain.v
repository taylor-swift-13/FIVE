From Stdlib Require Import List ZArith Bool Reals Lra.
From Flocq.IEEE754 Require Import Binary.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Contract Bits BitExpressions MinMax Selectors CallMemory FloatClass.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveGuidanceAllocation Require Import StackAllocation.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Definition minmax_type:=Tfunction[tfloat;tfloat]tfloat cc_default.
Definition min_block:block:=match Genv.find_symbol Execution.ge Source._fminf with Some b=>b|None=>1%positive end.
Definition max_block:block:=match Genv.find_symbol Execution.ge Source._fmaxf with Some b=>b|None=>1%positive end.
Lemma min_symbol:Genv.find_symbol Execution.ge Source._fminf=Some min_block. Proof. vm_compute;reflexivity. Qed.
Lemma max_symbol:Genv.find_symbol Execution.ge Source._fmaxf=Some max_block. Proof. vm_compute;reflexivity. Qed.
Lemma min_function:Genv.find_funct Execution.ge(Vptr min_block Ptrofs.zero)=Some(Internal Source.f_fminf). Proof. vm_compute;reflexivity. Qed.
Lemma max_function:Genv.find_funct Execution.ge(Vptr max_block Ptrofs.zero)=Some(Internal Source.f_fmaxf). Proof. vm_compute;reflexivity. Qed.
Lemma min_signature:type_of_fundef(Internal Source.f_fminf)=minmax_type. Proof. reflexivity. Qed.
Lemma max_signature:type_of_fundef(Internal Source.f_fmaxf)=minmax_type. Proof. reflexivity. Qed.
Lemma minmax_address:forall m b,Cexec.do_deref_loc Execution.ge Control.quiet minmax_type m b Ptrofs.zero Full=Some(Control.quiet,E0,Vptr b Ptrofs.zero).
Proof. reflexivity. Qed.
Local Opaque Execution.ge.
Definition constrain_expr:=match fn_body Source.f_constrain with Sreturn(Some a)=>a|_=>Eval Vundef tfloat end.
Definition constrained(v lo hi:float32):float32:=selector_raw true hi(selector_raw false lo v).

Inductive InnerStage:=BeforeMax(rf rl rv:ReadStage)|MaxDone.
Inductive ConstrainStage:=BeforeMin(rf rh:ReadStage)(inner:InnerStage)|ConstrainDone.
Definition inner_cost(s:InnerStage):nat:=match s with BeforeMax rf rl rv=>1+read_cost rf+read_cost rl+read_cost rv|MaxDone=>0 end.
Definition constrain_cost(s:ConstrainStage):nat:=match s with BeforeMin rf rh inner=>1+read_cost rf+read_cost rh+inner_cost inner|ConstrainDone=>0 end.
Definition inner_res(bv bl:block)(v lo:float32)(s:InnerStage):expr:=match s with
 |BeforeMax rf rl rv=>Ecall(read_expr Source._fmaxf minmax_type max_block(Vptr max_block Ptrofs.zero)rf)
 (Econs(read_expr Source._minVal tfloat bl(Vsingle lo)rl)(Econs(read_expr Source._value tfloat bv(Vsingle v)rv)Enil))tfloat
 |MaxDone=>Eval(Vsingle(selector_raw false lo v))tfloat end.
Definition constrain_res(bv bl bh:block)(v lo hi:float32)(s:ConstrainStage):expr:=match s with
 |BeforeMin rf rh inner=>Ecall(read_expr Source._fminf minmax_type min_block(Vptr min_block Ptrofs.zero)rf)
 (Econs(read_expr Source._maxVal tfloat bh(Vsingle hi)rh)(Econs(inner_res bv bl v lo inner)Enil))tfloat
 |ConstrainDone=>Eval(Vsingle(constrained v lo hi))tfloat end.
Lemma constrain_res_total:forall f e original k bv v bl lo bh hi Q,
 e!Source._value=Some(bv,tfloat)->e!Source._minVal=Some(bl,tfloat)->e!Source._maxVal=Some(bh,tfloat)->
 e!Source._fminf=None->e!Source._fmaxf=None->finite32 v->finite32 lo->finite32 hi->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(ExprState f(Eval(Vsingle(constrained v lo hi))tfloat)k e mf))->
 forall ss m,Mem.load Mfloat32 m bv 0=Some(Vsingle v)->Mem.load Mfloat32 m bl 0=Some(Vsingle lo)->Mem.load Mfloat32 m bh 0=Some(Vsingle hi)->
 OldFrame original m->Total.total Execution.ge Q(ExprState f(constrain_res bv bl bh v lo hi ss)k e m).
Proof.
 intros f e original k bv v bl lo bh hi Q LV LL LH GM GX FV FL FH END.
 apply(well_founded_induction(well_founded_ltof _ constrain_cost)(fun ss=>forall m,
 Mem.load Mfloat32 m bv 0=Some(Vsingle v)->Mem.load Mfloat32 m bl 0=Some(Vsingle lo)->Mem.load Mfloat32 m bh 0=Some(Vsingle hi)->
 OldFrame original m->Total.total Execution.ge Q(ExprState f(constrain_res bv bl bh v lo hi ss)k e m))).
 intros ss IH m DV DL DH FRAME.
 destruct ss as[rf rh inner|];[destruct inner as[rx rl rv|];destruct rf;destruct rh;try destruct rx;try destruct rl;try destruct rv|].
 all:pose proof(float_deref m bv v DV)as AV;pose proof(float_deref m bl lo DL)as AL;pose proof(float_deref m bh hi DH)as AH.
 all: let rec reduce := repeat(progress(
 cbn[constrain_res inner_res read_expr constrain_expr Source.f_constrain fn_body Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint minmax_type noattr];
 rewrite ?LV,?LL,?LH,?GM,?GX,?min_symbol,?max_symbol,?min_function,?max_function,?min_signature,?max_signature,
 ?minmax_address,?same_float_cast,?AV,?AL,?AH,?dec_eq_true))in
 let rec reduce_in IN := repeat(progress(
 cbn[constrain_res inner_res read_expr constrain_expr Source.f_constrain fn_body Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint minmax_type noattr]in IN;
 rewrite ?LV,?LL,?LH,?GM,?GX,?min_symbol,?max_symbol,?min_function,?max_function,?min_signature,?max_signature,
 ?minmax_address,?same_float_cast,?AV,?AL,?AH,?dec_eq_true in IN))in
 let rec after_call frame mf NEW :=
 let V:=fresh "DV"in assert(V:Mem.load Mfloat32 mf bv 0=Some(Vsingle v))by(rewrite(old_load _ _ NEW Mfloat32 bv 0(loaded_valid _ _ _ _ _ DV));exact DV);
 let L:=fresh "DL"in assert(L:Mem.load Mfloat32 mf bl 0=Some(Vsingle lo))by(rewrite(old_load _ _ NEW Mfloat32 bl 0(loaded_valid _ _ _ _ _ DL));exact DL);
 let H:=fresh "DH"in assert(H:Mem.load Mfloat32 mf bh 0=Some(Vsingle hi))by(rewrite(old_load _ _ NEW Mfloat32 bh 0(loaded_valid _ _ _ _ _ DH));exact DH);
 clear DV DL DH AV AL AH;rename V into DV;rename L into DL;rename H into DH;
 pose proof(float_deref mf bv v DV)as AV;pose proof(float_deref mf bl lo DL)as AL;pose proof(float_deref mf bh hi DH)as AH in

 let read_stage a:=lazymatch a with
 |Evalof(Evar _ _) _=>constr:(RName)|Evalof(Eloc _ _ _ _) _=>constr:(RLocation)|Eval _ _=>constr:(RValue)end in
 let inner_stage a:=lazymatch a with
 |Eval _ _=>constr:(MaxDone)
 |Ecall ?rf(Econs ?rl(Econs ?rv Enil))_=>let sf:=read_stage rf in let sl:=read_stage rl in let sv:=read_stage rv in constr:(BeforeMax sf sl sv)end in
 let useIH frame:=lazymatch goal with|-Total.total _ _ (ExprState _ ?aa _ _ _)=>
 let ss:=lazymatch aa with
 |Eval _ _=>constr:(ConstrainDone)
 |Ecall ?rf(Econs ?rh(Econs ?ri Enil))_=>let sf:=read_stage rf in let sh:=read_stage rh in let si:=inner_stage ri in constr:(BeforeMin sf sh si)end in
 eapply(IH ss);[unfold ltof;cbv[constrain_cost inner_cost read_cost Nat.add];lia|exact DV|exact DL|exact DH|exact frame]end in
 first[solve[apply END;exact FRAME]|
 eapply quiet_successors_total;[reflexivity|reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;
 first[useIH FRAME|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f_fmaxf)[Vsingle ?arg1;Vsingle ?arg2]?base ?cur)=>
 change(Total.total Execution.ge Q(Callstate(Internal(selector_fn false))[Vsingle lo;Vsingle v]base cur));
 eapply selector_finite_total_cont;[exact FL|exact FV|exact I|];let mf:=fresh "mf"in let NEW:=fresh "CALLFRAME"in intros mf NEW;after_call FRAME mf NEW;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ FRAME NEW)as F;apply Control.return_to_caller_total;useIH F end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f_fminf)[Vsingle ?arg1;Vsingle ?arg2]?base ?cur)=>
 change(Total.total Execution.ge Q(Callstate(Internal(selector_fn true))[Vsingle hi;Vsingle(selector_raw false lo v)]base cur));
 eapply selector_finite_total_cont;[exact FH|apply selector_finite;assumption|exact I|];let mf:=fresh "mf"in let NEW:=fresh "CALLFRAME"in intros mf NEW;after_call FRAME mf NEW;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ FRAME NEW)as F;apply Control.return_to_caller_total;useIH F end]]].
Qed.
Theorem constrain_expr_total:forall f e m k bv v bl lo bh hi Q,
 e!Source._value=Some(bv,tfloat)->e!Source._minVal=Some(bl,tfloat)->e!Source._maxVal=Some(bh,tfloat)->
 e!Source._fminf=None->e!Source._fmaxf=None->
 Mem.load Mfloat32 m bv 0=Some(Vsingle v)->Mem.load Mfloat32 m bl 0=Some(Vsingle lo)->Mem.load Mfloat32 m bh 0=Some(Vsingle hi)->
 finite32 v->finite32 lo->finite32 hi->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(Vsingle(constrained v lo hi))tfloat)k e mf))->
 Total.total Execution.ge Q(ExprState f constrain_expr k e m).
Proof.
 intros f e m k bv v bl lo bh hi Q LV LL LH GM GX DV DL DH FV FL FH END.
 change(Total.total Execution.ge Q(ExprState f(constrain_res bv bl bh v lo hi(BeforeMin RName RName(BeforeMax RName RName RName)))k e m)).
 eapply constrain_res_total;eauto using old_frame_refl.
Qed.
Print Assumptions constrain_expr_total.

Record ConstrainContext(original:mem)(e:env)(m:mem)(bv bl bh:block)(v lo hi:float32):Prop:={
 constrain_v:e!Source._value=Some(bv,tfloat);constrain_l:e!Source._minVal=Some(bl,tfloat);constrain_h:e!Source._maxVal=Some(bh,tfloat);
 constrain_load_v:Mem.load Mfloat32 m bv 0=Some(Vsingle v);constrain_load_l:Mem.load Mfloat32 m bl 0=Some(Vsingle lo);constrain_load_h:Mem.load Mfloat32 m bh 0=Some(Vsingle hi);
 constrain_separated:env_separated e;constrain_free:LocalFreeable Execution.ge e m;constrain_fresh:FreshFrom e original;constrain_frame:OldFrame original m;
 constrain_min:e!Source._fminf=None;constrain_max:e!Source._fmaxf=None
}.
Lemma constrain_after:forall original e m mf bv bl bh v lo hi,
 ConstrainContext original e m bv bl bh v lo hi->OldFrame m mf->ConstrainContext original e mf bv bl bh v lo hi.
Proof.
 intros original e m mf bv bl bh v lo hi C FRAME;destruct C as[V L H DV DL DH SEP FREE FRESH OLD MN MX];constructor;auto.
 - rewrite(old_load _ _ FRAME Mfloat32 bv 0(from_load_valid _ _ _ _ _ DV));assumption.
 - rewrite(old_load _ _ FRAME Mfloat32 bl 0(from_load_valid _ _ _ _ _ DL));assumption.
 - rewrite(old_load _ _ FRAME Mfloat32 bh 0(from_load_valid _ _ _ _ _ DH));assumption.
 - eapply freeable_after_frame;eauto.
 - eapply old_frame_trans;eauto.
Qed.
Definition tri_vars:list(ident*type):=[(Source._value,tfloat);(Source._minVal,tfloat);(Source._maxVal,tfloat)].
Lemma tri_vars_nodup:NoDup(map fst tri_vars).
Proof. unfold tri_vars;cbn;repeat constructor;simpl;intuition discriminate. Qed.
Theorem constrain_allocate:forall original v lo hi,exists e ma m bv bl bh,
 Cexec.do_alloc_variables Execution.ge empty_env original tri_vars=(e,ma)/\
 Cexec.sem_bind_parameters Execution.ge Control.quiet e ma tri_vars[Vsingle v;Vsingle lo;Vsingle hi]=Some m/\
 ConstrainContext original e m bv bl bh v lo hi.
Proof.
 intros original v lo hi;destruct(Cexec.do_alloc_variables Execution.ge empty_env original tri_vars)as[e ma]eqn:AL.
 destruct(allocated_variable Execution.ge tri_vars empty_env original Source._value tfloat tri_vars_nodup ltac:(unfold tri_vars;simpl;auto))as[bv[V[FV[VALV PV]]]].
 destruct(allocated_variable Execution.ge tri_vars empty_env original Source._minVal tfloat tri_vars_nodup ltac:(unfold tri_vars;simpl;auto))as[bl[L[FL[VALL PL]]]].
 destruct(allocated_variable Execution.ge tri_vars empty_env original Source._maxVal tfloat tri_vars_nodup ltac:(unfold tri_vars;simpl;auto))as[bh[H[FH[VALH PH]]]].
 rewrite AL in V,L,H,PV,PL,PH;cbn[fst snd]in V,L,H,PV,PL,PH.

 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated Execution.ge tri_vars empty_env original
 ltac:(intros id b ty E;rewrite PTree.gempty in E;discriminate)
 ltac:(intros id1 id2 b ty1 ty2 E;rewrite PTree.gempty in E;discriminate))as S;rewrite AL in S;exact S. }
 assert(DVL:bv<>bl).
 { intro EQ;subst bl;assert(ID:Source._value=Source._minVal)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(DVH:bv<>bh).
 { intro EQ;subst bh;assert(ID:Source._value=Source._maxVal)by(eapply SEP;eauto);vm_compute in ID;discriminate. }
 assert(DLH:bl<>bh).
 { intro EQ;subst bh;assert(ID:Source._minVal=Source._maxVal)by(eapply SEP;eauto);vm_compute in ID;discriminate. }

 assert(FREE:LocalFreeable Execution.ge e ma).
 { intros id b ty E;pose proof(Cexec.do_alloc_variables_sound Execution.ge tri_vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin Execution.ge tri_vars original e ma A id b ty E)as[EQ|[EQ|[EQ|BAD]]];[| | |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite V in E;injection E as EB;subst b;exact PV.
 - injection EQ as EI ET;subst id ty;rewrite L in E;injection E as EB;subst b;exact PL.
 - injection EQ as EI ET;subst id ty;rewrite H in E;injection E as EB;subst b;exact PH.
 }
 assert(FRESH:FreshFrom e original).
 { intros b VB id ty E;pose proof(Cexec.do_alloc_variables_sound Execution.ge tri_vars empty_env original)as A;rewrite AL in A;cbn[fst snd]in A.
 destruct(allocated_environment_origin Execution.ge tri_vars original e ma A id b ty E)as[EQ|[EQ|[EQ|BAD]]];[| | |contradiction].
 - injection EQ as EI ET;subst id ty;rewrite V in E;injection E as EB;subst b;exact(FV VB).
 - injection EQ as EI ET;subst id ty;rewrite L in E;injection E as EB;subst b;exact(FL VB).
 - injection EQ as EI ET;subst id ty;rewrite H in E;injection E as EB;subst b;exact(FH VB).
 }

 assert(AV:Mem.valid_access ma Mfloat32 bv 0 Writable)by(apply access32;exact PV).
 destruct(Mem.valid_access_store ma Mfloat32 bv 0(Vsingle v)AV)as[mv SV].
 assert(ALOC:Mem.valid_access mv Mfloat32 bl 0 Writable)by(eapply Mem.store_valid_access_1;[exact SV|apply access32;exact PL]).
 destruct(Mem.valid_access_store mv Mfloat32 bl 0(Vsingle lo)ALOC)as[ml SL].
 assert(AH:Mem.valid_access ml Mfloat32 bh 0 Writable)by(eapply Mem.store_valid_access_1;[exact SL|];eapply Mem.store_valid_access_1;[exact SV|apply access32;exact PH]).
 destruct(Mem.valid_access_store ml Mfloat32 bh 0(Vsingle hi)AH)as[m SH].
 assert(DV:Mem.load Mfloat32 m bv 0=Some(Vsingle v)).
 { erewrite Mem.load_store_other by(exact SH||(left;exact DVH));erewrite Mem.load_store_other by(exact SL||(left;exact DVL));erewrite Mem.load_store_same by exact SV;reflexivity. }
 assert(DL:Mem.load Mfloat32 m bl 0=Some(Vsingle lo)).
 { erewrite Mem.load_store_other by(exact SH||(left;exact DLH));erewrite Mem.load_store_same by exact SL;reflexivity. }
 assert(DH:Mem.load Mfloat32 m bh 0=Some(Vsingle hi)).
 { erewrite Mem.load_store_same by exact SH;reflexivity. }
 assert(FINALFREE:LocalFreeable Execution.ge e m).
 { intros id b ty LOOK z RANGE;eapply Mem.perm_store_1;[exact SH|];eapply Mem.perm_store_1;[exact SL|];eapply Mem.perm_store_1;[exact SV|];apply(FREE id b ty LOOK);exact RANGE. }
 assert(FRAME:OldFrame original m).
 { constructor.
 - intros ch b ofs VB.
   erewrite Mem.load_store_other by(exact SH||(left;intro EQ;subst b;exact(FH VB))).
   erewrite Mem.load_store_other by(exact SL||(left;intro EQ;subst b;exact(FL VB))).
   erewrite Mem.load_store_other by(exact SV||(left;intro EQ;subst b;exact(FV VB))).
   pose proof(allocation_load_frame Execution.ge tri_vars empty_env original ch b ofs VB)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros b ofs n VB.
   erewrite Mem.loadbytes_store_other by(exact SH||(left;intro EQ;subst b;exact(FH VB))).
   erewrite Mem.loadbytes_store_other by(exact SL||(left;intro EQ;subst b;exact(FL VB))).
   erewrite Mem.loadbytes_store_other by(exact SV||(left;intro EQ;subst b;exact(FV VB))).
   pose proof(allocation_bytes_frame Execution.ge tri_vars empty_env original b ofs n VB)as KEEP;rewrite AL in KEEP;exact KEEP.

 - intros ch b ofs perm VA;eapply Mem.store_valid_access_1;[exact SH|];eapply Mem.store_valid_access_1;[exact SL|];eapply Mem.store_valid_access_1;[exact SV|].
   pose proof(allocation_access Execution.ge tri_vars empty_env original ch b ofs perm VA)as KEEP;rewrite AL in KEEP;exact KEEP.
 - intros b VB;eapply Mem.store_valid_block_1;[exact SH|];eapply Mem.store_valid_block_1;[exact SL|];eapply Mem.store_valid_block_1;[exact SV|].
   pose proof(allocation_valid_block Execution.ge tri_vars empty_env original b VB)as KEEP;rewrite AL in KEEP;exact KEEP. }
 assert(MN:e!Source._fminf=None).
 { pose proof(allocation_keeps_binding Execution.ge tri_vars empty_env original Source._fminf)as KEEP.
 assert(NOT:~In Source._fminf(map fst tri_vars))by(vm_compute;intros[EQ|[EQ|[EQ|BAD]]];try discriminate;contradiction).
 specialize(KEEP NOT);rewrite AL in KEEP;cbn[fst]in KEEP;rewrite PTree.gempty in KEEP;exact KEEP. }
 assert(MX:e!Source._fmaxf=None).
 { pose proof(allocation_keeps_binding Execution.ge tri_vars empty_env original Source._fmaxf)as KEEP.
 assert(NOT:~In Source._fmaxf(map fst tri_vars))by(vm_compute;intros[EQ|[EQ|[EQ|BAD]]];try discriminate;contradiction).
 specialize(KEEP NOT);rewrite AL in KEEP;cbn[fst]in KEEP;rewrite PTree.gempty in KEEP;exact KEEP. }
 assert(BIND:Cexec.sem_bind_parameters Execution.ge Control.quiet e ma tri_vars[Vsingle v;Vsingle lo;Vsingle hi]=Some m).
 { unfold tri_vars;cbn[Cexec.sem_bind_parameters].
 rewrite V,dec_eq_true;cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SV.
 rewrite L,dec_eq_true;cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SL.
 rewrite H,dec_eq_true;cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
 rewrite ?Ptrofs.unsigned_zero;rewrite ?zle_true by(change(4<=18446744073709551616);lia);rewrite SH.
 reflexivity. }
 exists e,ma,m,bv,bl,bh;split;[reflexivity|split;[exact BIND|constructor;assumption]].
Qed.
Print Assumptions constrain_allocate.

Theorem constrained_finite:forall v lo hi,finite32 v->finite32 lo->finite32 hi->finite32(constrained v lo hi).
Proof. intros;unfold constrained;repeat apply selector_finite;assumption. Qed.
Theorem constrained_real:forall v lo hi,finite32 v->finite32 lo->finite32 hi->
 real32(constrained v lo hi)=Rmin(real32 hi)(Rmax(real32 lo)(real32 v)).
Proof. intros;unfold constrained;rewrite selector_real by eauto using selector_finite;rewrite selector_real by assumption;reflexivity. Qed.
Theorem constrain_total_cont:forall original v lo hi base Q,
 finite32 v->finite32 lo->finite32 hi->is_call_cont base->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(Returnstate(Vsingle(constrained v lo hi))base mf))->
 Total.total Execution.ge Q(Callstate(Internal Source.f_constrain)[Vsingle v;Vsingle lo;Vsingle hi]base original).
Proof.
 intros original v lo hi base Q FV FL FH BASE END.
 destruct(constrain_allocate original v lo hi)as[e[ma[m[bv[bl[bh[AL[BIND C]]]]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - cbn[Source.f_constrain fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - change(Total.total Execution.ge Q(State Source.f_constrain(Sreturn(Some constrain_expr))base e m)).
   apply Control.return_start_total;eapply constrain_expr_total.
   + eapply constrain_v;exact C.
   + eapply constrain_l;exact C.
   + eapply constrain_h;exact C.
   + eapply constrain_min;exact C.
   + eapply constrain_max;exact C.
   + eapply constrain_load_v;exact C.
   + eapply constrain_load_l;exact C.
   + eapply constrain_load_h;exact C.
   + exact FV.
   + exact FL.
   + exact FH.
   + intros m1 FRAME;pose proof(constrain_after _ _ _ _ _ _ _ _ _ _ C FRAME)as C1.
     destruct(free_preserves_original Execution.ge e original m1
     (constrain_separated _ _ _ _ _ _ _ _ _ C1)(constrain_free _ _ _ _ _ _ _ _ _ C1)
     (constrain_fresh _ _ _ _ _ _ _ _ _ C1)(constrain_frame _ _ _ _ _ _ _ _ _ C1))as[mf[FREE OLD]].
     eapply Control.return_value_total with(res:=Vsingle(constrained v lo hi))(mf:=mf).
     * reflexivity.
     * exact FREE.
     * rewrite call_cont_base by exact BASE;apply END;exact OLD.
Qed.
Lemma selector_choice:forall mn x y,selector_raw mn x y=x\/selector_raw mn x y=y.
Proof.
 intros;unfold selector_raw,selector_value,selector_other;
 destruct(Int.cmp Cne(sign_bits x)(sign_bits y));destruct(Int.eq(sign_bits x)Int.zero);destruct(Float32.cmp Clt x y);destruct mn;auto.
Qed.
Lemma constrained_choice:forall v lo hi,constrained v lo hi=v\/constrained v lo hi=lo\/constrained v lo hi=hi.
Proof.
 intros;unfold constrained;destruct(selector_choice true hi(selector_raw false lo v))as[H|H];[auto|].
 rewrite H;destruct(selector_choice false lo v);auto.
Qed.
Lemma finite_nonzero_inj:forall x y,finite32 x->finite32 y->real32 x=real32 y->real32 y<>0%R->x=y.
Proof.
 intros x y FX FY EQ NZ;apply(B2R_Bsign_inj 24 128 x y FX FY EQ).
 pose proof(finite_sign_real x FX)as SX;pose proof(finite_sign_real y FY)as SY.
 destruct(Bsign 24 128 x),(Bsign 24 128 y);try reflexivity;exfalso;cbn in SX,SY;lra.
Qed.
Lemma finite_cmp_gt:forall x y,finite32 x->finite32 y->(Float32.cmp Cgt x y=true<->(real32 y<real32 x)%R).
Proof. intros x y FX FY;change(Float32.cmp(swap_comparison Clt)x y=true<->(real32 y<real32 x)%R);rewrite(Float32.cmp_swap Clt x y);apply finite_cmp_lt;assumption. Qed.
Theorem constrain_clip_exact:forall x L,finite32 x->finite32 L->finite32(Float32.neg L)->
 (0<real32 L)%R->real32(Float32.neg L)=(-real32 L)%R->
 constrained x(Float32.neg L)L=clip32 L x.
Proof.
 intros x L FX FL FNL POS NEG.
 pose proof(constrained_finite x(Float32.neg L)L FX FNL FL)as FR.
 pose proof(constrained_real x(Float32.neg L)L FX FNL FL)as RR;rewrite NEG in RR.
 unfold clip32;destruct(Float32.cmp Clt x(Float32.neg L))eqn:LOW.
 - apply(finite_cmp_lt x(Float32.neg L)FX FNL)in LOW;rewrite NEG in LOW.
   apply finite_nonzero_inj;try assumption;[rewrite NEG,RR,Rmax_left by lra;apply Rmin_right;lra|lra].
 - assert(LEL:(-real32 L<=real32 x)%R).
   { apply Rnot_lt_le;intro LT;assert(Float32.cmp Clt x(Float32.neg L)=true)by(apply finite_cmp_lt;try assumption;rewrite NEG;lra);congruence. }
   destruct(Float32.cmp Cgt x L)eqn:HIGH.
   + apply(finite_cmp_gt x L FX FL)in HIGH.
     apply finite_nonzero_inj;try assumption;[rewrite RR,Rmax_right by lra;apply Rmin_left;lra|lra].
   + assert(LEH:(real32 x<=real32 L)%R).
     { apply Rnot_lt_le;intro LT;assert(Float32.cmp Cgt x L=true)by(apply finite_cmp_gt;assumption);congruence. }
     assert(OBS:real32(constrained x(Float32.neg L)L)=real32 x).
     { rewrite RR,Rmax_right by lra;apply Rmin_right;lra. }
     destruct(Req_dec(real32 x)0)as[ZERO|NZ].
     * destruct(constrained_choice x(Float32.neg L)L)as[EQ|[EQ|EQ]];[exact EQ| |];rewrite EQ in OBS;[rewrite NEG in OBS|];lra.
     * eapply finite_nonzero_inj;eauto.
Qed.
Print Assumptions constrain_total_cont.
Print Assumptions constrain_clip_exact.
