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
Theorem constrain_expr_total:forall f e m k bv v bl lo bh hi Q,
 e!Source._value=Some(bv,tfloat)->e!Source._minVal=Some(bl,tfloat)->e!Source._maxVal=Some(bh,tfloat)->
 e!Source._fminf=None->e!Source._fmaxf=None->
 Mem.load Mfloat32 m bv 0=Some(Vsingle v)->Mem.load Mfloat32 m bl 0=Some(Vsingle lo)->Mem.load Mfloat32 m bh 0=Some(Vsingle hi)->
 finite32 v->finite32 lo->finite32 hi->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(ExprState f(Eval(Vsingle(constrained v lo hi))tfloat)k e mf))->
 Total.total Execution.ge Q(ExprState f constrain_expr k e m).
Proof.
 intros f e m k bv v bl lo bh hi Q LV LL LH GM GX DV DL DH FV FL FH END.
 pose proof(old_frame_refl m)as FRAME.
 pose proof(float_deref m bv v DV)as AV;pose proof(float_deref m bl lo DL)as AL;pose proof(float_deref m bh hi DH)as AH.
 let rec reduce := repeat(progress(
 cbn[constrain_expr Source.f_constrain fn_body Cexec.do_step Cexec.step_expr Cexec.step_exprlist
 Cexec.is_val Cexec.is_loc Cexec.is_val_list Cexec.incontext Cexec.incontext2 Cexec.topred Cexec.ret Cexec.expr_final_state
 List.map List.app fst snd Cexec.sem_cast_arguments classify_fun typeof tfloat tint minmax_type noattr];
 rewrite ?LV,?LL,?LH,?GM,?GX,?min_symbol,?max_symbol,?min_function,?max_function,?min_signature,?max_signature,
 ?minmax_address,?same_float_cast,?AV,?AL,?AH,?dec_eq_true))in
 let rec reduce_in IN := repeat(progress(
 cbn[constrain_expr Source.f_constrain fn_body Cexec.do_step Cexec.step_expr Cexec.step_exprlist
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
 let rec dag frame :=first[
 solve[apply END;exact frame]|
 match goal with|-Total.total _ _ (Returnstate _ (Kcall _ _ _ _ _) _) =>apply Control.return_to_caller_total;dag frame end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f_fmaxf)[Vsingle lo;Vsingle v]?base ?cur)=>
 change(Total.total Execution.ge Q(Callstate(Internal(selector_fn false))[Vsingle lo;Vsingle v]base cur));
 eapply selector_finite_total_cont;[exact FL|exact FV|exact I|];let mf:=fresh "mf"in let NEW:=fresh "CALLFRAME"in intros mf NEW;after_call frame mf NEW;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame NEW)as F;dag F end|
 match goal with|-Total.total _ _ (Callstate(Internal Source.f_fminf)[Vsingle hi;Vsingle(selector_raw false lo v)]?base ?cur)=>
 change(Total.total Execution.ge Q(Callstate(Internal(selector_fn true))[Vsingle hi;Vsingle(selector_raw false lo v)]base cur));
 eapply selector_finite_total_cont;[exact FH|apply selector_finite;assumption|exact I|];let mf:=fresh "mf"in let NEW:=fresh "CALLFRAME"in intros mf NEW;after_call frame mf NEW;
 let F:=fresh "FRAME"in pose proof(old_frame_trans _ _ _ frame NEW)as F;dag F end|
 eapply quiet_successors_total;[reflexivity|reduce;repeat eexists;cbn[Cexec.expr_final_state];left;reflexivity|
 let IN:=fresh "IN"in intros rule trace next IN;reduce_in IN;
 cbn in IN;repeat match goal with H:_\/_|-_=>destruct H end;try contradiction;
 match goal with H:TR _ _ _=TR _ _ _|-_=>inversion H;subst;clear H end;dag frame]]in dag FRAME.
Qed.
Print Assumptions constrain_expr_total.
