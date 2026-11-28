From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps AST Archi Integers Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceEntry Require Import BigstepSupport EffectfulSupport FunctionAllocation StackCleanup.
From FiveGuidanceAllocation Require Import StackAllocation.
From PidTiltAttitude Require Import Source Execution.
From PidTotalTiltSupport Require Import AttitudeTrig AttitudeInitialMemory AttitudeGetter.

Import ListNotations.
Open Scope Z_scope.
Local Transparent Archi.ptr64.
Module S := PidTiltAttitude.Source.
Module E := PidTiltAttitude.Execution.
Definition ce := S.prog.(prog_comp_env).
Definition ge := E.ge.
Lemma ge_ce : genv_cenv ge=ce.
Proof. unfold ge,E.ge,Csem.globalenv,ce. cbv beta iota zeta delta [genv_cenv]. reflexivity. Qed.
Local Opaque ge E.ge.
Definition euty:=Tstruct S._Int32Eulers noattr.
Definition vty:=Tstruct S._Int32Vect2 noattr.
Definition zero_co : composite.
Proof.
 refine {| co_su:=Struct;co_members:=[];co_attr:=noattr;co_sizeof:=0;co_alignof:=1;co_rank:=O |}.
 - lia.
 - exists O;reflexivity.
 - exists 0;reflexivity.
Defined.
Definition co_for (id:ident) : composite := match PTree.get id ce with Some co=>co | None=>zero_co end.
Lemma co_for_lookup : forall id,
 (match PTree.get id ce with Some _=>true | None=>false end)=true ->
 PTree.get id ce=Some(co_for id).
Proof. intros id H;unfold co_for;destruct(PTree.get id ce);[reflexivity|discriminate]. Qed.
Ltac cenv_lookup := lazymatch goal with |- PTree.get ?id _ = Some ?co =>
 unify co (co_for id);rewrite ge_ce;apply co_for_lookup;vm_compute;reflexivity end.
Ltac cfield_lookup := rewrite ge_ce;vm_compute;reflexivity.
Ltac local_lvalue := eapply esl_var_local; eassumption.
Ltac simple_rv :=
 lazymatch goal with
 | |- eval_simple_rvalue _ _ _ (Eval _ _) _ => constructor
 | |- eval_simple_rvalue _ _ _ (Evalof ?l ?ty) _ =>
   let mode := eval hnf in (access_mode ty) in
   lazymatch mode with
   | By_copy=>eapply esr_rvalof;[simple_lv|reflexivity|reflexivity|apply deref_loc_copy;reflexivity]
   | By_value ?ch=>eapply read_scalar with(chunk:=ch);
      [simple_lv|reflexivity|reflexivity|reflexivity|
       lazymatch goal with |- Mem.loadv ?c ?mm (Vptr ?bb ?oo)=Some ?vv =>
       let ox := eval vm_compute in (Ptrofs.unsigned oo) in
       change(Mem.load c mm bb ox=Some vv);eassumption end]
   end
 | |- eval_simple_rvalue _ _ _ (Eunop _ _ _) _ =>eapply esr_unop;[simple_rv|reflexivity]
 | |- eval_simple_rvalue _ _ _ (Ebinop _ _ _ _) _ =>eapply esr_binop;[simple_rv|simple_rv|reflexivity]
 | |- eval_simple_rvalue _ _ _ (Ecast _ _) _ =>eapply esr_cast;[simple_rv|reflexivity]
 | |- eval_simple_rvalue _ _ _ (Eaddrof _ _) _ => apply esr_addrof;simple_lv
 end
with simple_lv :=
 lazymatch goal with
 | |- eval_simple_lvalue _ _ _ (Evar _ _) _ _ _ => local_lvalue
 | |- eval_simple_lvalue _ _ _ (Ederef _ _) _ _ _ => eapply esl_deref;simple_rv
 | |- eval_simple_lvalue _ _ _ (Efield ?r _ _) _ _ _ =>
   let rt := eval cbv beta iota zeta delta [typeof] in (typeof r) in
   lazymatch rt with
   | Tstruct _ _=>eapply esl_field_struct;[simple_rv|reflexivity|cenv_lookup|cfield_lookup]
   | Tunion _ _=>eapply esl_field_union;[simple_rv|reflexivity|idtac|cenv_lookup];cfield_lookup
   end
 end.
Ltac scalar_assignment STORE :=
 eapply atomic_assign;
 [simple_lv|reflexivity|simple_rv|reflexivity|reflexivity|
  eapply assign_loc_value;[reflexivity|reflexivity|exact STORE]|reflexivity].

Definition rotfun:=S.f_stab_sp_rotate_i.
Fixpoint stmt_nth(n:nat)(s:statement):statement:=
 match n,s with O,Ssequence a _=>a|O,s=>s|S n,Ssequence _ b=>stmt_nth n b|_,_=>Sskip end.
Definition rot_stmt(n:nat):=stmt_nth n(fn_body rotfun).
Definition rot_lhs(n:nat):=match rot_stmt n with Sdo(Eassign l _ _)=>l|_=>Evar S._psi tint end.
Definition rot_rhs(n:nat):=match rot_stmt n with Sdo(Eassign _ r _)=>r|_=>Eval Vundef tint end.

Lemma named_function_rvalue e m id targs ret cc b :
 e!id=None ->Genv.find_symbol ge id=Some b ->
 eval_simple_rvalue ge e m
 (Evalof(Evar id(Tfunction targs ret cc))(Tfunction targs ret cc))(Vptr b Ptrofs.zero).
Proof.
 intros LOCAL SYM;eapply esr_rvalof.
 - eapply esl_var_global;eauto.
 - reflexivity.
 - reflexivity.
 - apply deref_loc_reference;reflexivity.
Qed.

Lemma actual_rotation_arithmetic e m bv bs bc src :
 e!S._vect=Some(bv,tptr vty) ->e!S._s_psi=Some(bs,tint) ->e!S._c_psi=Some(bc,tint) ->
 Mem.load Mint64 m bv 0=Some(Vptr src(Ptrofs.repr 8)) ->
 Mem.load Mint32 m bs 0=Some(Vint Int.zero) ->
 Mem.load Mint32 m bc 0=Some(Vint(Int.repr 16383)) ->
 Mem.load Mint32 m src 8=Some(Vint(Int.repr 2858)) ->
 Mem.load Mint32 m src 12=Some(Vint(Int.repr 2858)) ->
 eval_simple_rvalue ge e m(rot_rhs 3)(Vint(Int.repr 2857)) /\
 eval_simple_rvalue ge e m(rot_rhs 4)(Vint(Int.repr (-2858))).
Proof.
 intros EV ES EC PV LS LC LX LY.
 split.
 - cbn[rot_rhs rot_stmt stmt_nth rotfun S.f_stab_sp_rotate_i fn_body].
   simple_rv.
 - cbn[rot_rhs rot_stmt stmt_nth rotfun S.f_stab_sp_rotate_i fn_body].
   simple_rv.
Qed.

Definition getter_after_expr(sb:block):expr :=
 Evalof(Efield(Evalof(Ederef(Eval(Vptr sb(Ptrofs.repr 456))(tptr euty))euty)euty)S._psi tint)tint.
Lemma getter_rhs_exec e m mg sb gb :
 e!S._stateGetNedToBodyEulers_i=None ->
 Genv.find_symbol ge S._stateGetNedToBodyEulers_i=Some gb ->
 Genv.find_funct ge(Vptr gb Ptrofs.zero)=Some(Internal S.f_stateGetNedToBodyEulers_i) ->
 Cstrategy.eval_funcall ge m(Internal S.f_stateGetNedToBodyEulers_i)[]E0 mg(Vptr sb(Ptrofs.repr 456)) ->
 Cstrategy.eval_expr ge e m RV(rot_rhs 0)E0 mg(getter_after_expr sb).
Proof.
 intros ENV SYM FUN CALL.
 cbn[rot_rhs rot_stmt stmt_nth rotfun S.f_stab_sp_rotate_i fn_body getter_after_expr].
 apply Cstrategy.eval_valof;[reflexivity|]. apply Cstrategy.eval_field.
 apply Cstrategy.eval_valof;[reflexivity|]. apply Cstrategy.eval_deref.
 eapply simple_call_expr.
 - eapply named_function_rvalue;eauto.
 - reflexivity.
 - constructor.
 - reflexivity.
 - reflexivity.
 - exact FUN.
 - reflexivity.
 - exact CALL.
Qed.
Lemma getter_after_value e m sb :
 Mem.load Mint32 m sb 464=Some(Vint Int.zero) ->
 eval_simple_rvalue ge e m(getter_after_expr sb)(Vint Int.zero).
Proof. intro LOAD;unfold getter_after_expr,euty;simple_rv. Qed.

Lemma single_int_call_expr e m mf fnid argid argblock funblock fd result :
 e!fnid=None ->e!argid=Some(argblock,tint) ->
 Genv.find_symbol ge fnid=Some funblock ->
 Genv.find_funct ge(Vptr funblock Ptrofs.zero)=Some fd ->
 type_of_fundef fd=Tfunction[tint]tint cc_default ->
 Mem.load Mint32 m argblock 0=Some(Vint Int.zero) ->
 Cstrategy.eval_funcall ge m fd[Vint Int.zero]E0 mf(Vint result) ->
 Cstrategy.eval_expr ge e m RV
 (Ecall(Evalof(Evar fnid(Tfunction[tint]tint cc_default))(Tfunction[tint]tint cc_default))
 (Econs(Evalof(Evar argid tint)tint)Enil)tint)E0 mf(Eval(Vint result)tint).
Proof.
 intros ENV ARG SYM FUN TYPE LOAD CALL.
 eapply simple_call_expr with(targs:=[tint])(tres:=tint)(cc:=cc_default)(fd:=fd)(vargs:=[Vint Int.zero]).
 - eapply named_function_rvalue;eauto.
 - reflexivity.
 - econstructor;[simple_rv|reflexivity|constructor].
 - reflexivity.
 - reflexivity.
 - exact FUN.
 - exact TYPE.
 - exact CALL.
Qed.

Theorem actual_rotation_body : forall e br bv bh bsp bp bs bc ret sb gb sinb cosb
 m0 mg m1 ms m2 mc m3 m4 m5 m6 m7 bytes,
 e!S.__res=Some(br,tptr euty) ->e!S._vect=Some(bv,tptr vty) ->
 e!S._heading=Some(bh,tint) ->e!S._sp=Some(bsp,euty) ->
 e!S._psi=Some(bp,tint) ->e!S._s_psi=Some(bs,tint) ->e!S._c_psi=Some(bc,tint) ->
 e!S._stateGetNedToBodyEulers_i=None ->e!S._pprz_itrig_sin=None ->e!S._pprz_itrig_cos=None ->
 Genv.find_symbol ge S._stateGetNedToBodyEulers_i=Some gb ->
 Genv.find_funct ge(Vptr gb Ptrofs.zero)=Some(Internal S.f_stateGetNedToBodyEulers_i) ->
 Genv.find_symbol ge S._pprz_itrig_sin=Some sinb ->
 Genv.find_funct ge(Vptr sinb Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin) ->
 Genv.find_symbol ge S._pprz_itrig_cos=Some cosb ->
 Genv.find_funct ge(Vptr cosb Ptrofs.zero)=Some(Internal S.f_pprz_itrig_cos) ->
 Cstrategy.eval_funcall ge m0(Internal S.f_stateGetNedToBodyEulers_i)[]E0 mg(Vptr sb(Ptrofs.repr 456)) ->
 Mem.load Mint32 mg sb 464=Some(Vint Int.zero) ->
 Mem.store Mint32 mg bp 0(Vint Int.zero)=Some m1 ->
 Mem.load Mint32 m1 bp 0=Some(Vint Int.zero) ->
 Cstrategy.eval_funcall ge m1(Internal S.f_pprz_itrig_sin)[Vint Int.zero]E0 ms(Vint Int.zero) ->
 Mem.store Mint32 ms bs 0(Vint Int.zero)=Some m2 ->
 Mem.load Mint32 m2 bp 0=Some(Vint Int.zero) ->
 Cstrategy.eval_funcall ge m2(Internal S.f_pprz_itrig_cos)[Vint Int.zero]E0 mc(Vint(Int.repr 16383)) ->
 Mem.store Mint32 mc bc 0(Vint(Int.repr 16383))=Some m3 ->
 eval_simple_rvalue ge e m3(rot_rhs 3)(Vint(Int.repr 2857)) ->
 Mem.store Mint32 m3 bsp 0(Vint(Int.repr 2857))=Some m4 ->
 eval_simple_rvalue ge e m4(rot_rhs 4)(Vint(Int.repr(-2858))) ->
 Mem.store Mint32 m4 bsp 4(Vint(Int.repr(-2858)))=Some m5 ->
 Mem.load Mint32 m5 bh 0=Some(Vint Int.zero) ->
 Mem.store Mint32 m5 bsp 8(Vint Int.zero)=Some m6 ->
 Mem.load Mint64 m6 br 0=Some(Vptr ret Ptrofs.zero) ->ret<>bsp ->
 Mem.loadbytes m6 bsp 0 12=Some bytes ->Mem.storebytes m6 ret 0 bytes=Some m7 ->
 Cstrategy.exec_stmt ge e m0(fn_body rotfun)E0 m7(Out_return None).
Proof.
 intros e br bv bh bsp bp bs bc ret sb gb sinb cosb m0 mg m1 ms m2 mc m3 m4 m5 m6 m7 bytes
 ER EV EH ESP EP ES EC EG0 ES0 EC0 GS GF SS SF CS CF GET YAW SP PZERO SIN SZ PZERO2 COS CZ PHI PH THETA TH HEAD SH RES NE BY COPY.
 cbn[rotfun S.f_stab_sp_rotate_i fn_body].
 eapply sequence_normal with(ma:=m1).
 - eapply effectful_assign with(mr:=mg)(r':=getter_after_expr sb)(v:=Vint Int.zero)(vc:=Vint Int.zero)(v':=Vint Int.zero)(b:=bp)(ofs:=Ptrofs.zero)(bf:=Full).
   + simple_lv.
   + reflexivity.
   + eapply getter_rhs_exec with(gb:=gb);[exact EG0|exact GS|exact GF|exact GET].
   + simple_lv.
   + apply getter_after_value;exact YAW.
   + reflexivity.
   + apply assign_loc_value with(chunk:=Mint32);try reflexivity.
     unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact SP|change(4<=18446744073709551616);lia].
   + reflexivity.
 - eapply sequence_normal with(ma:=m2).
   + eapply effectful_assign with(mr:=ms)(r':=Eval(Vint Int.zero)tint)(v:=Vint Int.zero)(vc:=Vint Int.zero)(v':=Vint Int.zero)(b:=bs)(ofs:=Ptrofs.zero)(bf:=Full).
     * simple_lv.
     * reflexivity.
     * eapply single_int_call_expr with(funblock:=sinb)(fd:=Internal S.f_pprz_itrig_sin);eauto;reflexivity.
     * simple_lv.
     * constructor.
     * reflexivity.
     * apply assign_loc_value with(chunk:=Mint32);try reflexivity.
       unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact SZ|change(4<=18446744073709551616);lia].
     * reflexivity.
   + eapply sequence_normal with(ma:=m3).
     * eapply effectful_assign with(mr:=mc)(r':=Eval(Vint(Int.repr 16383))tint)(v:=Vint(Int.repr 16383))(vc:=Vint(Int.repr 16383))(v':=Vint(Int.repr 16383))(b:=bc)(ofs:=Ptrofs.zero)(bf:=Full).
       -- simple_lv.
       -- reflexivity.
       -- eapply single_int_call_expr with(funblock:=cosb)(fd:=Internal S.f_pprz_itrig_cos);eauto;reflexivity.
       -- simple_lv.
       -- constructor.
       -- reflexivity.
       -- apply assign_loc_value with(chunk:=Mint32);try reflexivity.
          unfold Mem.storev;rewrite Ptrofs.unsigned_zero,zle_true;[exact CZ|change(4<=18446744073709551616);lia].
       -- reflexivity.
     * eapply sequence_normal with(ma:=m4).
       -- eapply atomic_assign;[simple_lv|reflexivity|exact PHI|reflexivity|reflexivity| |reflexivity].
          apply assign_loc_value with(chunk:=Mint32);try reflexivity.
          change(Mem.store Mint32 m3 bsp 0(Vint(Int.repr 2857))=Some m4);exact PH.
       -- eapply sequence_normal with(ma:=m5).
          ++ eapply atomic_assign;[simple_lv|reflexivity|exact THETA|reflexivity|reflexivity| |reflexivity].
             apply assign_loc_value with(chunk:=Mint32);try reflexivity.
             change(Mem.store Mint32 m4 bsp 4(Vint(Int.repr(-2858)))=Some m5);exact TH.
          ++ eapply sequence_normal with(ma:=m6);[scalar_assignment SH|].
             eapply sequence_normal with(ma:=m7).
             ** eapply atomic_assign;[simple_lv|reflexivity|simple_rv|reflexivity|reflexivity| |reflexivity].
                eapply assign_loc_copy with(bytes:=bytes).
                --- reflexivity.
                --- rewrite ge_ce;change(4|0);exists 0;reflexivity.
                --- rewrite ge_ce;change(4|0);exists 0;reflexivity.
                --- left;congruence.
                --- rewrite ge_ce;exact BY.
                --- exact COPY.
             ** constructor.
Qed.

Definition rotation_bytes := encode_val Mint32(Vint(Int.repr 2857)) ++
 encode_val Mint32(Vint(Int.repr(-2858))) ++encode_val Mint32(Vint Int.zero).
Lemma packed_euler_bytes m0 m1 m2 m3 b :
 Mem.store Mint32 m0 b 0(Vint(Int.repr 2857))=Some m1 ->
 Mem.store Mint32 m1 b 4(Vint(Int.repr(-2858)))=Some m2 ->
 Mem.store Mint32 m2 b 8(Vint Int.zero)=Some m3 ->
 Mem.loadbytes m3 b 0 12=Some rotation_bytes.
Proof.
 intros P T H.
 assert(PB:Mem.loadbytes m3 b 0 4=Some(encode_val Mint32(Vint(Int.repr 2857)))).
 { erewrite Mem.loadbytes_store_other by(exact H||(cbn[size_chunk];intuition lia)).
   erewrite Mem.loadbytes_store_other by(exact T||(cbn[size_chunk];intuition lia)).
   exact(Mem.loadbytes_store_same _ _ _ _ _ _ P). }
 assert(TB:Mem.loadbytes m3 b 4 4=Some(encode_val Mint32(Vint(Int.repr(-2858))))).
 { erewrite Mem.loadbytes_store_other by(exact H||(cbn[size_chunk];intuition lia)).
   exact(Mem.loadbytes_store_same _ _ _ _ _ _ T). }
 assert(HB:Mem.loadbytes m3 b 8 4=Some(encode_val Mint32(Vint Int.zero)))by(exact(Mem.loadbytes_store_same _ _ _ _ _ _ H)).
 unfold rotation_bytes.
 replace 12 with(4+8)by lia.
 eapply Mem.loadbytes_concat;[exact PB| |lia|lia].
 replace(0+4)with 4 by lia;replace 8 with(4+4)by lia.
 eapply Mem.loadbytes_concat;[exact TB|exact HB|lia|lia].
Qed.

Definition old_region(initial:mem)(b:block)(_:Z):Prop:=Mem.valid_block initial b.
Lemma allocation_unchanged_all ge0 vars e m en ma P :
 Cexec.do_alloc_variables ge0 e m vars=(en,ma) ->Mem.unchanged_on P m ma.
Proof.
 revert e m en ma;induction vars as[|[id ty]vars IH];intros e m en ma A.
 - cbn[Cexec.do_alloc_variables]in A;inversion A;subst;apply Mem.unchanged_on_refl.
 - cbn[Cexec.do_alloc_variables]in A.
   destruct(Mem.alloc m 0(sizeof ge0 ty))as[mm b]eqn:ALLOC.
   eapply Mem.unchanged_on_trans;[eapply Mem.alloc_unchanged_on;exact ALLOC|eapply IH;exact A].
Qed.
Lemma old_frame_load m mf ch b ofs :
 Mem.unchanged_on(old_region m)m mf ->Mem.valid_block m b ->
 Mem.load ch mf b ofs=Mem.load ch m b ofs.
Proof. intros F V;eapply Mem.load_unchanged_on_1;[exact F|exact V|intros;exact V]. Qed.
Lemma old_frame_range m mf b lo hi p :
 Mem.unchanged_on(old_region m)m mf ->Mem.valid_block m b ->
 Mem.range_perm m b lo hi Cur p ->Mem.range_perm mf b lo hi Cur p.
Proof. intros F V R ofs B;eapply Mem.perm_unchanged_on;[exact F|exact V|apply R;exact B]. Qed.
Lemma old_frame_trans m ma mf :
 Mem.unchanged_on(old_region m)m ma ->Mem.unchanged_on(old_region ma)ma mf ->
 Mem.unchanged_on(old_region m)m mf.
Proof.
 intros A B;eapply Mem.unchanged_on_trans;[exact A|].
 eapply Mem.unchanged_on_implies;[exact B|].
 intros b ofs V _;eapply Mem.valid_block_unchanged_on;[exact A|exact V].
Qed.

Lemma old_frame_any P m mf : Mem.unchanged_on(old_region m)m mf ->Mem.unchanged_on P m mf.
Proof. intro F;eapply Mem.unchanged_on_implies;[exact F|intros b ofs _ VB;exact VB]. Qed.
Lemma old_frame_access m mf :Mem.unchanged_on(old_region m)m mf ->access_preserved m mf.
Proof.
 intros F ch b ofs p[RP AL];split;[|exact AL].
 assert(VB:Mem.valid_block m b).
 { eapply Mem.perm_valid_block;apply(RP ofs);pose proof(size_chunk_pos ch);lia. }
 intros z B;eapply Mem.perm_unchanged_on;[exact F|exact VB|apply RP;exact B].
Qed.
Inductive memory_updates(allowed:block->Prop):mem->mem->Prop:=
 | mu_refl:forall m,memory_updates allowed m m
 | mu_store:forall m ma mf ch b ofs v,
    allowed b ->Mem.store ch m b ofs v=Some ma ->memory_updates allowed ma mf ->memory_updates allowed m mf
 | mu_call:forall m ma mf,
    Mem.unchanged_on(old_region m)m ma ->memory_updates allowed ma mf ->memory_updates allowed m mf.
Lemma updates_frame A m mf :memory_updates A m mf ->forall P,
 (forall b,A b ->forall ofs,~P b ofs) ->Mem.unchanged_on P m mf.
Proof.
 intro H;induction H;intros P OUT.
 - apply Mem.unchanged_on_refl.
 - eapply Mem.unchanged_on_trans.
   + eapply Mem.store_unchanged_on;[exact H0|intros;apply OUT;exact H].
   + apply IHmemory_updates;exact OUT.
 - eapply Mem.unchanged_on_trans;[apply old_frame_any;exact H|apply IHmemory_updates;exact OUT].
Qed.
Lemma updates_access A m mf :memory_updates A m mf ->access_preserved m mf.
Proof.
 intro H;induction H;unfold access_preserved in *;intros ch0 bb z p V;auto.
 - apply IHmemory_updates;eapply Mem.store_valid_access_1;eauto.
 - apply IHmemory_updates;apply(old_frame_access _ _ H);exact V.
Qed.
Lemma updates_weaken A B m mf :
 (forall b,A b->B b)->memory_updates A m mf->memory_updates B m mf.
Proof. intros INC H;induction H;[constructor|eapply mu_store;eauto|eapply mu_call;eauto]. Qed.
Lemma updates_trans A m ma mf :memory_updates A m ma->memory_updates A ma mf->memory_updates A m mf.
Proof. intros H;induction H;intros R;[exact R|eapply mu_store;eauto|eapply mu_call;eauto]. Qed.

Definition rotate_decls:=fn_params rotfun++fn_vars rotfun.
Record RotateStack(m:mem)(ret src:block)(e:env)(ma mb:mem)(br bv bh bsp bp bs bc:block):Prop:={
 rs_alloc:alloc_variables ge empty_env m rotate_decls e ma;
 rs_bind:bind_parameters ge e ma(fn_params rotfun)[Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]mb;
 rs_res:e!S.__res=Some(br,tptr euty);rs_vect:e!S._vect=Some(bv,tptr vty);
 rs_head:e!S._heading=Some(bh,tint);rs_sp:e!S._sp=Some(bsp,euty);
 rs_psi:e!S._psi=Some(bp,tint);rs_sin:e!S._s_psi=Some(bs,tint);rs_cos:e!S._c_psi=Some(bc,tint);
 rs_fresh:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block m b;
 rs_free:forall id b ty,e!id=Some(b,ty)->Mem.range_perm mb b 0(sizeof ge ty)Cur Freeable;
 rs_sep:env_separated e;
 rs_domain:forall id b ty,e!id=Some(b,ty)->In(id,ty)rotate_decls;
 rs_load_res:Mem.load Mint64 mb br 0=Some(Vptr ret Ptrofs.zero);
 rs_load_vect:Mem.load Mint64 mb bv 0=Some(Vptr src(Ptrofs.repr 8));
 rs_load_head:Mem.load Mint32 mb bh 0=Some(Vint Int.zero);
 rs_frame:Mem.unchanged_on(old_region m)m mb
}.
Lemma stack_environment_distinct e id1 id2 b1 b2 t1 t2 :
 env_separated e ->id1<>id2 ->e!id1=Some(b1,t1)->e!id2=Some(b2,t2)->b1<>b2.
Proof. intros SEP NE L1 L2 EQ;subst b2;apply NE;eapply SEP;eauto. Qed.
Lemma zero_freeable_access m ch b :
 Mem.range_perm m b 0(size_chunk ch)Cur Freeable ->Mem.valid_access m ch b 0 Writable.
Proof. intro R;apply Mem.valid_access_freeable_any;split;[exact R|exists 0;lia]. Qed.
Theorem rotate_stack_exists m ret src :exists e ma mb br bv bh bsp bp bs bc,
 RotateStack m ret src e ma mb br bv bh bsp bp bs bc.
Proof.
 assert(ND:NoDup(map fst rotate_decls))by(unfold rotate_decls,rotfun;cbn;repeat constructor;simpl;intuition discriminate).
 destruct(Cexec.do_alloc_variables ge empty_env m rotate_decls)as[e ma]eqn:A.
 assert(AV:alloc_variables ge empty_env m rotate_decls e ma).
 { pose proof(Cexec.do_alloc_variables_sound ge rotate_decls empty_env m)as H;rewrite A in H;exact H. }
 assert(ALL:forall id ty,In(id,ty)rotate_decls ->exists b,e!id=Some(b,ty)/\~Mem.valid_block m b/\Mem.range_perm ma b 0(sizeof ge ty)Cur Freeable).
 { intros id ty IN;pose proof(allocated_variable ge rotate_decls empty_env m id ty ND IN)as H;rewrite A in H;destruct H as(b&L&F&V&P);exists b;auto. }
 assert(DOM:forall id b ty,e!id=Some(b,ty)->In(id,ty)rotate_decls)by(intros;eapply allocated_environment_origin;eauto).
 assert(FRESH:forall id b ty,e!id=Some(b,ty)->~Mem.valid_block m b).
 { intros id b ty L;destruct(ALL id ty(DOM id b ty L))as(bx&LX&F&P);rewrite L in LX;injection LX as EQ;subst bx;exact F. }
 assert(FREE:forall id b ty,e!id=Some(b,ty)->Mem.range_perm ma b 0(sizeof ge ty)Cur Freeable).
 { intros id b ty L;destruct(ALL id ty(DOM id b ty L))as(bx&LX&F&P);rewrite L in LX;injection LX as EQ;subst bx;exact P. }
 assert(SEP:env_separated e).
 { pose proof(allocation_env_separated ge rotate_decls empty_env m ltac:(intros;discriminate)ltac:(intros;discriminate))as H;rewrite A in H;exact H. }
 destruct(ALL S.__res(tptr euty)ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(br&LR&FR&PR).
 destruct(ALL S._vect(tptr vty)ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(bv&LV&FV&PV).
 destruct(ALL S._heading tint ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(bh&LH&FH&PH).
 destruct(ALL S._sp euty ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(bsp&LSP&FSP&PSP).
 destruct(ALL S._psi tint ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(bp&LP&FP&PP).
 destruct(ALL S._s_psi tint ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(bs&LS&FS&PS).
 destruct(ALL S._c_psi tint ltac:(unfold rotate_decls,rotfun;cbn;intuition congruence))as(bc&LC&FC&PC).
 assert(DRV:br<>bv)by(eapply stack_environment_distinct;[exact SEP| |exact LR|exact LV];discriminate).
 assert(DRH:br<>bh)by(eapply stack_environment_distinct;[exact SEP| |exact LR|exact LH];discriminate).
 assert(DVH:bv<>bh)by(eapply stack_environment_distinct;[exact SEP| |exact LV|exact LH];discriminate).
 assert(AR:Mem.valid_access ma Mint64 br 0 Writable)by(apply zero_freeable_access;exact PR).
 destruct(Mem.valid_access_store ma Mint64 br 0(Vptr ret Ptrofs.zero)AR)as[mr SR].
 assert(AVV:Mem.valid_access mr Mint64 bv 0 Writable)by(eapply Mem.store_valid_access_1;[exact SR|apply zero_freeable_access;exact PV]).
 destruct(Mem.valid_access_store mr Mint64 bv 0(Vptr src(Ptrofs.repr 8))AVV)as[mv SV].
 assert(AH:Mem.valid_access mv Mint32 bh 0 Writable).
 { eapply Mem.store_valid_access_1;[exact SV|];eapply Mem.store_valid_access_1;[exact SR|apply zero_freeable_access;exact PH]. }
 destruct(Mem.valid_access_store mv Mint32 bh 0(Vint Int.zero)AH)as[mb SH].
 assert(BIND:bind_parameters ge e ma(fn_params rotfun)[Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]mb).
 { cbn[rotfun S.f_stab_sp_rotate_i fn_params];eapply bind_parameters_cons;[exact LR| |].
   - eapply assign_loc_value;try reflexivity;exact SR.
   - eapply bind_parameters_cons;[exact LV| |].
     + eapply assign_loc_value;try reflexivity;exact SV.
     + eapply bind_parameters_cons;[exact LH| |constructor].
       eapply assign_loc_value;try reflexivity;exact SH. }
 exists e,ma,mb,br,bv,bh,bsp,bp,bs,bc;constructor;try assumption.
 - intros id b ty L z B;eapply Mem.perm_store_1;[exact SH|];eapply Mem.perm_store_1;[exact SV|];eapply Mem.perm_store_1;[exact SR|apply(FREE id b ty L);exact B].
 - erewrite Mem.load_store_other by(exact SH||(left;congruence)).
   erewrite Mem.load_store_other by(exact SV||(left;congruence)).
   erewrite Mem.load_store_same by exact SR;reflexivity.
 - erewrite Mem.load_store_other by(exact SH||(left;congruence)).
   erewrite Mem.load_store_same by exact SV;reflexivity.
 - erewrite Mem.load_store_same by exact SH;reflexivity.
 - eapply Mem.unchanged_on_trans;[eapply allocation_unchanged_all;exact A|].
   eapply Mem.unchanged_on_trans;[eapply Mem.store_unchanged_on;[exact SR|intros;exact FR]|].
   eapply Mem.unchanged_on_trans;[eapply Mem.store_unchanged_on;[exact SV|intros;exact FV]|].
   eapply Mem.store_unchanged_on;[exact SH|intros;exact FH].
Qed.

Local Transparent ge.
Lemma ready_after_frame m mf ret src sb tb :
 attitude_ready m ret src sb tb ->Mem.unchanged_on(old_region m)m mf ->attitude_ready mf ret src sb tb.
Proof.
 intros [ST SYM TAB ZR EN STAT YAW TAG FORMAT X Y HD WP RP ND VB] F.
 inversion VB as[|? ? VR REST];subst;inversion REST as[|? ? VS REST2];subst;inversion REST2 as[|? ? VSB REST3];subst;inversion REST3 as[|? ? VT REST4];subst.
 constructor;try assumption.
 - intros n B;rewrite(old_frame_load m mf Mint16signed tb(2*n) F VT);apply TAB;exact B.
 - rewrite(old_frame_load m mf Mint16signed tb 0 F VT);exact ZR.
 - rewrite(old_frame_load m mf Mint16signed tb 12866 F VT);exact EN.
 - rewrite(old_frame_load m mf Mint8unsigned sb 436 F VSB);exact STAT.
 - rewrite(old_frame_load m mf Mint32 sb 464 F VSB);exact YAW.
 - rewrite(old_frame_load m mf Mint32 src 0 F VS);exact TAG.
 - rewrite(old_frame_load m mf Mint32 src 4 F VS);exact FORMAT.
 - rewrite(old_frame_load m mf Mint32 src 8 F VS);exact X.
 - rewrite(old_frame_load m mf Mint32 src 12 F VS);exact Y.
 - rewrite(old_frame_load m mf Mint32 src 16 F VS);exact HD.
 - eapply old_frame_range;eauto.
 - eapply old_frame_range;eauto.
 - eapply Forall_impl;[|exact VB]. intros b V;eapply Mem.valid_block_unchanged_on;[exact F|exact V].
Qed.
Lemma original_frame_store m before after ch b ofs v :
 Mem.unchanged_on(old_region m)m before ->~Mem.valid_block m b ->
 Mem.store ch before b ofs v=Some after ->Mem.unchanged_on(old_region m)m after.
Proof.
 intros F N S;eapply Mem.unchanged_on_trans;[exact F|].
 eapply Mem.store_unchanged_on;[exact S|intros;exact N].
Qed.
Definition actual_lookup(n:Z):int :=Int.repr(nth(Z.to_nat n)attitude_table_values 0).
Lemma actual_sine_from_ready m ret src sb tb :
 attitude_ready m ret src sb tb ->exists mf,
 Cstrategy.eval_funcall ge m(Internal S.f_pprz_itrig_sin)[Vint Int.zero]E0 mf(Vint Int.zero) /\
 Mem.unchanged_on(old_region m)m mf.
Proof.
 intro R.
 assert(ZERO:actual_lookup 0=Int.zero).
 { pose proof(ready_table_all _ _ _ _ _ R 0 ltac:(lia))as A.
   change(Mem.load Mint16signed m tb 0=Some(Vint(actual_lookup 0)))in A.
   rewrite(ready_table_zero _ _ _ _ _ R)in A;congruence. }
 destruct(sin_small_exec ge m tb Int.zero actual_lookup ltac:(rewrite Int.signed_zero;lia)
 (ready_table_symbol _ _ _ _ _ R)(ready_table_all _ _ _ _ _ R))as[mf[CALL F]].
 exists mf;split;[rewrite Int.signed_zero,ZERO in CALL;exact CALL|exact F].
Qed.

Local Transparent E.ge S.prog.
Lemma rotate_genv:genv_genv ge=Genv.globalenv S.prog.
Proof. reflexivity. Qed.
Lemma rotate_prog_defs:AST.prog_defs S.prog=S.global_definitions.
Proof. unfold S.prog,Csyntaxdefs.mkprogram;destruct(Csyntaxdefs.build_composite_env' S.composites Logic.I);reflexivity. Qed.
Local Opaque E.ge S.prog.
Lemma actual_internal_target id f :
 (AST.prog_defmap S.prog)!id=Some(Gfun(Internal f)) ->
 exists b,Genv.find_symbol ge id=Some b /\Genv.find_funct ge(Vptr b Ptrofs.zero)=Some(Internal f).
Proof.
 rewrite rotate_genv. intro D;apply Genv.find_def_symbol in D;destruct D as[b[SYMBOL DEF]].
 exists b;split;[exact SYMBOL|]. unfold Genv.find_funct;apply Genv.find_funct_ptr_iff;exact DEF.
Qed.
Lemma actual_sine_target :exists b,Genv.find_symbol ge S._pprz_itrig_sin=Some b /\
 Genv.find_funct ge(Vptr b Ptrofs.zero)=Some(Internal S.f_pprz_itrig_sin).
Proof. apply actual_internal_target;unfold AST.prog_defmap;rewrite rotate_prog_defs;vm_compute;reflexivity. Qed.
Lemma actual_cosine_target :exists b,Genv.find_symbol ge S._pprz_itrig_cos=Some b /\
 Genv.find_funct ge(Vptr b Ptrofs.zero)=Some(Internal S.f_pprz_itrig_cos).
Proof. apply actual_internal_target;unfold AST.prog_defmap;rewrite rotate_prog_defs;vm_compute;reflexivity. Qed.
Lemma actual_getter_target :exists b,Genv.find_symbol ge S._stateGetNedToBodyEulers_i=Some b /\
 Genv.find_funct ge(Vptr b Ptrofs.zero)=Some(Internal S.f_stateGetNedToBodyEulers_i).
Proof. apply actual_internal_target;unfold AST.prog_defmap;rewrite rotate_prog_defs;vm_compute;reflexivity. Qed.
Lemma actual_cosine_from_ready m ret src sb tb :
 attitude_ready m ret src sb tb ->exists mf,
 Cstrategy.eval_funcall ge m(Internal S.f_pprz_itrig_cos)[Vint Int.zero]E0 mf(Vint(Int.repr 16383)) /\
 Mem.unchanged_on(old_region m)m mf.
Proof.
 intro R.
 assert(END:actual_lookup 6433=Int.repr 16383).
 { pose proof(ready_table_all _ _ _ _ _ R 6433 ltac:(lia))as A.
   change(Mem.load Mint16signed m tb 12866=Some(Vint(actual_lookup 6433)))in A.
   rewrite(ready_table_end _ _ _ _ _ R)in A;congruence. }
 destruct actual_sine_target as[bsin[SYM FUN]].
 destruct(cos_zero_exec ge m tb bsin actual_lookup
 (ready_table_symbol _ _ _ _ _ R)SYM FUN(ready_table_all _ _ _ _ _ R))as[mf[CALL F]].
 exists mf;split;[rewrite END in CALL;exact CALL|exact F].
Qed.

Lemma updates_load A m mf ch b ofs :
 memory_updates A m mf ->Mem.valid_block m b ->~A b ->
 Mem.load ch mf b ofs=Mem.load ch m b ofs.
Proof.
 intros H VB OUT.
 assert(F:Mem.unchanged_on(fun bb _=>bb=b)m mf).
 { eapply updates_frame;[exact H|intros bb IN z EQ;subst bb;contradiction]. }
 eapply Mem.load_unchanged_on_1;[exact F|exact VB|intros;reflexivity].
Qed.
Lemma updates_writable A m mf b n ch :
 memory_updates A m mf ->Mem.range_perm m b 0 n Cur Freeable ->size_chunk ch<=n ->
 Mem.valid_access mf ch b 0 Writable.
Proof.
 intros H RP B;apply zero_freeable_access.
 eapply range_perm_access_preserved;[apply(updates_access _ _ _ H)|].
 intros z Z;apply RP;lia.
Qed.
Lemma loaded_valid ch m b ofs v:Mem.load ch m b ofs=Some v ->Mem.valid_block m b.
Proof. intro L;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply Mem.load_valid_access;exact L|constructor]. Qed.

Lemma free_regions_frame P regions m mf :
 Mem.free_list m regions=Some mf ->
 (forall b lo hi,In(b,lo,hi)regions ->forall ofs,~P b ofs) ->
 Mem.unchanged_on P m mf.
Proof.
 revert m mf;induction regions as[|[[b lo]hi]rs IH];intros m mf FREE OUT.
 - cbn[Mem.free_list]in FREE;inversion FREE;subst;apply Mem.unchanged_on_refl.
 - cbn[Mem.free_list]in FREE;destruct(Mem.free m b lo hi)as[ma|]eqn:F;try discriminate.
   eapply Mem.unchanged_on_trans.
   + eapply Mem.free_unchanged_on;[exact F|intros ofs B;exact(OUT b lo hi(or_introl eq_refl)ofs)].
   + eapply IH;[exact FREE|intros bb ll hh IN;apply(OUT bb ll hh);right;exact IN].
Qed.
Lemma free_environment_frame P e m mf :
 Mem.free_list m(blocks_of_env ge e)=Some mf ->
 (forall id b ty,e!id=Some(b,ty)->forall ofs,~P b ofs) ->Mem.unchanged_on P m mf.
Proof.
 intros F OUT;eapply free_regions_frame;[exact F|].
 intros b lo hi IN z;unfold blocks_of_env in IN.
 apply in_map_iff in IN;destruct IN as[[id[bb ty]][EQ EL]].
 cbn in EQ;inversion EQ;subst bb lo hi.
 apply(OUT id b ty);apply PTree.elements_complete;exact EL.
Qed.

Lemma scalar_inside12 ofs z :0<=ofs<=8 ->ofs<=z<ofs+4 ->0<=z<12.
Proof. lia. Qed.
Theorem actual_rotation_exec :forall m ret src sb tb,
 attitude_ready m ret src sb tb ->exists mf,
 Cstrategy.eval_funcall ge m(Internal S.f_stab_sp_rotate_i)
 [Vptr ret Ptrofs.zero;Vptr src(Ptrofs.repr 8);Vint Int.zero]E0 mf Vundef /\
 Mem.loadbytes mf ret 0 12=Some rotation_bytes /\access_preserved m mf /\
 Mem.unchanged_on(fun b _=>Mem.valid_block m b /\b<>ret)m mf.
Proof.
 intros m ret src sb tb READY.
 destruct(rotate_stack_exists m ret src)as[e[ma[mb[br[bv[bh[bsp[bp[bs[bc STACK]]]]]]]]]].
 destruct STACK as[ALLOC BIND ER EV EH ESP EP ES EC FRESH FREE SEP DOM LR LV LH FSTACK].
 set(A:=fun b=>b=bp\/b=bs\/b=bc\/b=bsp).
 assert(AFRESH:forall b,A b->~Mem.valid_block m b).
 { intros b IN;unfold A in IN;destruct IN as [H|[H|[H|H]]];subst b;eapply FRESH;eauto. }
 assert(GLOBAL:forall mm,memory_updates A mb mm ->Mem.unchanged_on(old_region m)m mm).
 { intros mm U;eapply Mem.unchanged_on_trans;[exact FSTACK|].
   eapply updates_frame;[exact U|intros b IN z;exact(AFRESH b IN)]. }
 assert(RMB:attitude_ready mb ret src sb tb)by(eapply ready_after_frame;eauto).
 assert(FP:Mem.range_perm mb bp 0 4 Cur Freeable)by(exact(FREE S._psi bp tint EP)).
 assert(FS:Mem.range_perm mb bs 0 4 Cur Freeable)by(exact(FREE S._s_psi bs tint ES)).
 assert(FC:Mem.range_perm mb bc 0 4 Cur Freeable)by(exact(FREE S._c_psi bc tint EC)).
 assert(FSP:Mem.range_perm mb bsp 0 12 Cur Freeable).
 { pose proof(FREE S._sp bsp euty ESP)as H;rewrite ge_ce in H;exact H. }
 assert(VR:Mem.valid_block m ret).
 { pose proof(ready_valid _ _ _ _ _ READY)as V;inversion V;assumption. }
 assert(VBR:Mem.valid_block mb br)by(eapply loaded_valid;exact LR).
 assert(VBV:Mem.valid_block mb bv)by(eapply loaded_valid;exact LV).
 assert(VBH:Mem.valid_block mb bh)by(eapply loaded_valid;exact LH).
 assert(DRP:br<>bp)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact EP];discriminate).
 assert(DRS:br<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact ES];discriminate).
 assert(DRC:br<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact EC];discriminate).
 assert(DRSP:br<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact ER|exact ESP];discriminate).
 assert(DVP:bv<>bp)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact EP];discriminate).
 assert(DVS:bv<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact ES];discriminate).
 assert(DVC:bv<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact EC];discriminate).
 assert(DVSP:bv<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact EV|exact ESP];discriminate).
 assert(DHP:bh<>bp)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact EP];discriminate).
 assert(DHS:bh<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact ES];discriminate).
 assert(DHC:bh<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact EC];discriminate).
 assert(DHSP:bh<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact EH|exact ESP];discriminate).
 assert(DPS:bp<>bs)by(eapply stack_environment_distinct;[exact SEP| |exact EP|exact ES];discriminate).
 assert(DPC:bp<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact EP|exact EC];discriminate).
 assert(DSC:bs<>bc)by(eapply stack_environment_distinct;[exact SEP| |exact ES|exact EC];discriminate).
 assert(DSSP:bs<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact ES|exact ESP];discriminate).
 assert(DCSP:bc<>bsp)by(eapply stack_environment_distinct;[exact SEP| |exact EC|exact ESP];discriminate).
 assert(NBR:~A br)by(unfold A;intuition congruence).
 assert(NBV:~A bv)by(unfold A;intuition congruence).
 assert(NBH:~A bh)by(unfold A;intuition congruence).
 assert(BSPA:forall mm,memory_updates A mb mm->forall ofs,0<=ofs<=8->(4|ofs)->Mem.valid_access mm Mint32 bsp ofs Writable).
 { intros mm U ofs B AL;apply(updates_access _ _ _ U);apply Mem.valid_access_freeable_any;split;[|exact AL].
   intros z Z;apply FSP;apply(scalar_inside12 ofs z B);exact Z. }
 destruct(state_getter_warm mb sb(ready_state_symbol _ _ _ _ _ RMB)(ready_status _ _ _ _ _ RMB))as[mg[GET FG]].
 assert(UG:memory_updates A mb mg)by(eapply mu_call;[exact FG|constructor]).
 assert(AP:Mem.valid_access mg Mint32 bp 0 Writable)by(eapply updates_writable;[exact UG|exact FP|cbn;lia]).
 destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)AP)as[m1 SP].
 assert(U1:memory_updates A mb m1).
 { eapply updates_trans;[exact UG|eapply mu_store with(b:=bp);[unfold A;auto|exact SP|constructor]]. }
 assert(R1:attitude_ready m1 ret src sb tb)by(eapply ready_after_frame;[exact READY|apply GLOBAL;exact U1]).
 destruct(actual_sine_from_ready _ _ _ _ _ R1)as[ms[SIN SF]].
 assert(US:memory_updates A mb ms)by(eapply updates_trans;[exact U1|eapply mu_call;[exact SF|constructor]]).
 assert(AS:Mem.valid_access ms Mint32 bs 0 Writable)by(eapply updates_writable;[exact US|exact FS|cbn;lia]).
 destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)AS)as[m2 SZ].
 assert(U2:memory_updates A mb m2).
 { eapply updates_trans;[exact US|eapply mu_store with(b:=bs);[unfold A;auto|exact SZ|constructor]]. }
 assert(R2:attitude_ready m2 ret src sb tb)by(eapply ready_after_frame;[exact READY|apply GLOBAL;exact U2]).
 destruct(actual_cosine_from_ready _ _ _ _ _ R2)as[mc[COS CF]].
 assert(UC:memory_updates A mb mc)by(eapply updates_trans;[exact U2|eapply mu_call;[exact CF|constructor]]).
 assert(AC:Mem.valid_access mc Mint32 bc 0 Writable)by(eapply updates_writable;[exact UC|exact FC|cbn;lia]).
 destruct(Mem.valid_access_store _ _ _ _ (Vint(Int.repr 16383))AC)as[m3 CZ].
 assert(U3:memory_updates A mb m3).
 { eapply updates_trans;[exact UC|eapply mu_store with(b:=bc);[unfold A;auto|exact CZ|constructor]]. }
 assert(R3:attitude_ready m3 ret src sb tb)by(eapply ready_after_frame;[exact READY|apply GLOBAL;exact U3]).
 assert(PZERO:Mem.load Mint32 m1 bp 0=Some(Vint Int.zero))by(exact(Mem.load_store_same _ _ _ _ _ _ SP)).
 assert(PZERO2:Mem.load Mint32 m2 bp 0=Some(Vint Int.zero)).
 { erewrite Mem.load_store_other by(exact SZ||(left;congruence)).
   rewrite(old_frame_load m1 ms Mint32 bp 0 SF (loaded_valid _ _ _ _ _ PZERO));exact PZERO. }
 assert(SZERO:Mem.load Mint32 m2 bs 0=Some(Vint Int.zero))by(exact(Mem.load_store_same _ _ _ _ _ _ SZ)).
 assert(S3:Mem.load Mint32 m3 bs 0=Some(Vint Int.zero)).
 { erewrite Mem.load_store_other by(exact CZ||(left;congruence)).
   rewrite(old_frame_load m2 mc Mint32 bs 0 CF(loaded_valid _ _ _ _ _ SZERO));exact SZERO. }
 assert(C3:Mem.load Mint32 m3 bc 0=Some(Vint(Int.repr 16383)))by(exact(Mem.load_store_same _ _ _ _ _ _ CZ)).
 assert(PV3:Mem.load Mint64 m3 bv 0=Some(Vptr src(Ptrofs.repr 8)))by(rewrite(updates_load _ _ _ _ _ _ U3 VBV NBV);exact LV).
 pose proof(proj1(actual_rotation_arithmetic e m3 bv bs bc src EV ES EC PV3 S3 C3(ready_x _ _ _ _ _ R3)(ready_y _ _ _ _ _ R3)))as PHI.
 destruct(Mem.valid_access_store _ _ _ _ (Vint(Int.repr 2857))(BSPA m3 U3 0 ltac:(lia)ltac:(exists 0;lia)))as[m4 PH].
 assert(U4:memory_updates A mb m4).
 { eapply updates_trans;[exact U3|eapply mu_store with(b:=bsp);[unfold A;auto|exact PH|constructor]]. }
 assert(R4:attitude_ready m4 ret src sb tb)by(eapply ready_after_frame;[exact READY|apply GLOBAL;exact U4]).
 assert(PV4:Mem.load Mint64 m4 bv 0=Some(Vptr src(Ptrofs.repr 8)))by(rewrite(updates_load _ _ _ _ _ _ U4 VBV NBV);exact LV).
 assert(S4:Mem.load Mint32 m4 bs 0=Some(Vint Int.zero))by(erewrite Mem.load_store_other by(exact PH||(left;congruence));exact S3).
 assert(C4:Mem.load Mint32 m4 bc 0=Some(Vint(Int.repr 16383)))by(erewrite Mem.load_store_other by(exact PH||(left;congruence));exact C3).
 pose proof(proj2(actual_rotation_arithmetic e m4 bv bs bc src EV ES EC PV4 S4 C4(ready_x _ _ _ _ _ R4)(ready_y _ _ _ _ _ R4)))as THETA.
 destruct(Mem.valid_access_store _ _ _ _ (Vint(Int.repr(-2858)))(BSPA m4 U4 4 ltac:(lia)ltac:(exists 1;lia)))as[m5 TH].
 assert(U5:memory_updates A mb m5).
 { eapply updates_trans;[exact U4|eapply mu_store with(b:=bsp);[unfold A;auto|exact TH|constructor]]. }
 assert(H5:Mem.load Mint32 m5 bh 0=Some(Vint Int.zero))by(rewrite(updates_load _ _ _ _ _ _ U5 VBH NBH);exact LH).
 destruct(Mem.valid_access_store _ _ _ _ (Vint Int.zero)(BSPA m5 U5 8 ltac:(lia)ltac:(exists 2;lia)))as[m6 SH].
 assert(U6:memory_updates A mb m6).
 { eapply updates_trans;[exact U5|eapply mu_store with(b:=bsp);[unfold A;auto|exact SH|constructor]]. }
 assert(R6:attitude_ready m6 ret src sb tb)by(eapply ready_after_frame;[exact READY|apply GLOBAL;exact U6]).
 assert(RES:Mem.load Mint64 m6 br 0=Some(Vptr ret Ptrofs.zero))by(rewrite(updates_load _ _ _ _ _ _ U6 VBR NBR);exact LR).
 assert(BY:Mem.loadbytes m6 bsp 0 12=Some rotation_bytes)by(eapply packed_euler_bytes;eauto).
 assert(LEN:Z.of_nat(length rotation_bytes)=12)by(vm_compute;reflexivity).
 assert(WRET:Mem.range_perm m6 ret 0(0+Z.of_nat(length rotation_bytes))Cur Writable)by(rewrite LEN;exact(ready_output_perm _ _ _ _ _ R6)).
 destruct(Mem.range_perm_storebytes m6 ret 0 rotation_bytes WRET)as[m7 COPY].
 assert(NORET:ret<>bsp)by(intro EQ;subst;exact(FRESH S._sp bsp euty ESP VR)).
 assert(NOFUN:forall id,~In id(map fst rotate_decls)->e!id=None).
 { intros id NO;destruct(e!id)as[[b ty]|]eqn:L;[|reflexivity]. exfalso;apply NO.
   pose proof(DOM id b ty L)as IN;apply in_map with(f:=fst)in IN;exact IN. }
 destruct actual_getter_target as[gb[GS GF]];destruct actual_sine_target as[sinb[SS SD]];destruct actual_cosine_target as[cosb[CS CD]].
 assert(EG:e!S._stateGetNedToBodyEulers_i=None)by(apply NOFUN;unfold rotate_decls,rotfun;cbn;intuition discriminate).
 assert(ES0:e!S._pprz_itrig_sin=None)by(apply NOFUN;unfold rotate_decls,rotfun;cbn;intuition discriminate).
 assert(EC0:e!S._pprz_itrig_cos=None)by(apply NOFUN;unfold rotate_decls,rotfun;cbn;intuition discriminate).
 assert(YAW:Mem.load Mint32 mg sb 464=Some(Vint Int.zero)).
 { rewrite(old_frame_load mb mg Mint32 sb 464 FG(loaded_valid _ _ _ _ _ (ready_yaw _ _ _ _ _ RMB)));exact(ready_yaw _ _ _ _ _ RMB). }
 assert(BODY:Cstrategy.exec_stmt ge e mb(fn_body rotfun)E0 m7(Out_return None)).
 { eapply actual_rotation_body with(br:=br)(bv:=bv)(bh:=bh)(bsp:=bsp)(bp:=bp)(bs:=bs)(bc:=bc)(ret:=ret)(sb:=sb)(gb:=gb)(sinb:=sinb)(cosb:=cosb)
 (mg:=mg)(m1:=m1)(ms:=ms)(m2:=m2)(mc:=mc)(m3:=m3)(m4:=m4)(m5:=m5)(m6:=m6)(bytes:=rotation_bytes);eauto. }
 assert(AC7:access_preserved mb m7).
 { intros ch b ofs p VA;eapply Mem.storebytes_valid_access_1;[exact COPY|apply(updates_access _ _ _ U6);exact VA]. }
 assert(FREEBODY:forall id b ty,e!id=Some(b,ty)->Mem.range_perm m7 b 0(sizeof ge ty)Cur Freeable).
 { intros id b ty LOOK;eapply range_perm_access_preserved;[exact AC7|exact(FREE id b ty LOOK)]. }
 destruct(free_environment ge e m7 SEP FREEBODY)as[mf[FF[LOADFREE ACCESSFREE]]].
 assert(OUT:forall b,Mem.valid_block m b->forall id ty,e!id=Some(b,ty)->False)by(intros b VB id ty L;exact(FRESH id b ty L VB)).
 exists mf;split.
 - eapply Cstrategy.eval_funcall_internal with(e:=e)(m1:=ma)(m2:=mb)(m3:=m7)(out:=Out_return None).
   + unfold rotfun;cbn;repeat constructor;simpl;intuition discriminate.
   + exact ALLOC.
   + exact BIND.
   + exact BODY.
   + constructor.
   + exact FF.
 - split.
   + rewrite(free_environment_bytes_frame ge e m7 mf FF ret 0 12)by(apply OUT;exact VR).
     pose proof(Mem.loadbytes_storebytes_same _ _ _ _ _ COPY)as B;rewrite LEN in B;exact B.
   + split.
     * intros ch b ofs p VA.
       assert(VB:Mem.valid_block m b)by(eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|destruct p;constructor]).
       apply ACCESSFREE;[apply OUT;exact VB|apply AC7;apply(old_frame_access _ _ FSTACK);exact VA].
     * eapply Mem.unchanged_on_trans;[apply old_frame_any;apply GLOBAL;exact U6|].
       eapply Mem.unchanged_on_trans.
       -- eapply Mem.storebytes_unchanged_on;[exact COPY|intros z B[V NE];apply NE;reflexivity].
       -- eapply free_environment_frame;[exact FF|].
          intros id b ty L z[V NE];exact(FRESH id b ty L V).
Qed.
