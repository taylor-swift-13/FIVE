From Stdlib Require Import List ZArith Bool.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Contract Bits BitExpressions MinMax Selectors.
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
 match goal with|-Total.total _ _ (Callstate(Internal Source.f_fmaxf)[Vsingle lo;Vsingle v]?base ?cur)=>
 change(Total.total Execution.ge Q(Callstate(Internal(selector_fn false))[Vsingle lo;Vsingle v]base cur));
 eapply selector_finite_total_cont;[exact FL|exact FV|exact I|];let mf:=fresh "mf"in let NEW:=fresh "CALLFRAME"in intros mf NEW;after_call FRAME mf NEW;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ FRAME NEW)as F;apply Control.return_to_caller_total;useIH F end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f_fminf)[Vsingle hi;Vsingle(selector_raw false lo v)]?base ?cur)=>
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
