From Stdlib Require Import List ZArith Bool Reals Lra.
From Flocq.IEEE754 Require Import Binary.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FivePIDSupport Require Import Bits BitsCalls BitExpressions CallMemory Selectors Contract FloatClass.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Definition selector_fn(mn:bool):function:=if mn then Source.f_fminf else Source.f_fmaxf.
Definition selector_first(mn:bool):ident:=if mn then Source._x else Source._y.
Definition selector_second(mn:bool):ident:=if mn then Source._y else Source._x.
Definition selector_value(mn:bool)(x y:float32):float32:=if mn then x else y.
Definition selector_other(mn:bool)(x y:float32):float32:=if mn then y else x.
Definition selector_raw(mn:bool)(x y:float32):float32:=
 if Int.cmp Cne(sign_bits x)(sign_bits y)
 then if Int.eq(sign_bits x)Int.zero then selector_other mn x y else selector_value mn x y
 else if Float32.cmp Clt x y then selector_value mn x y else selector_other mn x y.
Definition selector_body(mn:bool):statement:=
 Ssequence(Sifthenelse(nan_test Source._x)(Sreturn(Some(float_read Source._y)))Sskip)
 (Ssequence(Sifthenelse(nan_test Source._y)(Sreturn(Some(float_read Source._x)))Sskip)
 (Ssequence(Sifthenelse(sign_compare Source._x Source._y)
 (Sreturn(Some(sign_select Source._x(selector_first mn)(selector_second mn))))Sskip)
 (Sreturn(Some(float_select Source._x Source._y(selector_first mn)(selector_second mn)))))).
Lemma selector_source_body:forall mn,fn_body(selector_fn mn)=selector_body mn.
Proof. destruct mn;reflexivity. Qed.
Lemma selector_return_type:forall mn,fn_return(selector_fn mn)=tfloat.
Proof. destruct mn;reflexivity. Qed.
Lemma call_cont_base:forall k,is_call_cont k->call_cont k=k.
Proof. destruct k;simpl;tauto. Qed.
Lemma xy_return_eval:forall mn original e m bx bY x y k base z Q,
 XYContext original e m bx bY x y->call_cont k=base->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(Returnstate(Vsingle z)base mf))->
 Total.total Execution.ge Q(ExprState(selector_fn mn)(Eval(Vsingle z)tfloat)(Kreturn k)e m).
Proof.
 intros mn original e m bx bY x y k base z Q C K END.
 destruct(free_preserves_original Execution.ge e original m(xy_separated _ _ _ _ _ _ _ C)(xy_free _ _ _ _ _ _ _ C)(xy_fresh _ _ _ _ _ _ _ C)(xy_frame _ _ _ _ _ _ _ C))as[mf[FREE FRAME]].
 eapply Control.return_value_total with(res:=Vsingle z)(mf:=mf).
 - rewrite selector_return_type;reflexivity.
 - exact FREE.
 - rewrite K;apply END;exact FRAME.
Qed.
Lemma xy_selected_look:forall mn original e m bx bY x y,
 XYContext original e m bx bY x y->
 e!(selector_first mn)=Some((if mn then bx else bY),tfloat)/\
 e!(selector_second mn)=Some((if mn then bY else bx),tfloat)/\
 Mem.load Mfloat32 m(if mn then bx else bY)0=Some(Vsingle(selector_value mn x y))/\
 Mem.load Mfloat32 m(if mn then bY else bx)0=Some(Vsingle(selector_other mn x y)).
Proof. intros mn original e m bx bY x y C;destruct mn;cbn[selector_first selector_second selector_value selector_other];repeat split;eauto using xy_x,xy_y,xy_load_x,xy_load_y. Qed.
Theorem selector_body_total:forall mn original e m bx bY x y base Q,
 XYContext original e m bx bY x y->is_call_cont base->
 nan_value x=Vint Int.zero->nan_value y=Vint Int.zero->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(Returnstate(Vsingle(selector_raw mn x y))base mf))->
 Total.total Execution.ge Q(State(selector_fn mn)(selector_body mn)base e m).
Proof.
 intros mn original e m bx bY x y base Q C BASE NX NY END.
 unfold selector_body;apply Control.sequence_total;apply Control.if_start_total.
 eapply nan_test_total.
 - eapply xy_x;exact C.
 - eapply xy_function;exact C.
 - eapply xy_load_x;exact C.
 - intros m1 F1;pose proof(xy_after _ _ _ _ _ _ _ _ C F1)as C1.
   rewrite NX;eapply Control.if_value_total with(choice:=false);[reflexivity|].
   apply Control.skip_sequence_total;apply Control.sequence_total;apply Control.if_start_total.
   eapply nan_test_total.
   + eapply xy_y;exact C1.
   + eapply xy_function;exact C1.
   + eapply xy_load_y;exact C1.
   + intros m2 F2;pose proof(xy_after _ _ _ _ _ _ _ _ C1 F2)as C2.
     rewrite NY;eapply Control.if_value_total with(choice:=false);[reflexivity|].
     apply Control.skip_sequence_total;apply Control.sequence_total;apply Control.if_start_total.
     eapply sign_compare_total.
     * eapply xy_x;exact C2.
     * eapply xy_y;exact C2.
     * eapply xy_function;exact C2.
     * eapply xy_load_x;exact C2.
     * eapply xy_load_y;exact C2.
     * intros m3 F3;pose proof(xy_after _ _ _ _ _ _ _ _ C2 F3)as C3.
       unfold sign_compare_value;eapply Control.if_value_total;[apply bool_of_bool|].
       destruct(Int.cmp Cne(sign_bits x)(sign_bits y))eqn:SG.
       -- apply Control.return_start_total.
          destruct(xy_selected_look mn _ _ _ _ _ _ _ C3)as[L1[L2[D1 D2]]].
          eapply sign_select_total.
          ++ eapply xy_x;exact C3.
          ++ exact L1.
          ++ exact L2.
          ++ eapply xy_function;exact C3.
          ++ eapply xy_load_x;exact C3.
          ++ exact D1.
          ++ exact D2.
          ++ intros m4 F4;pose proof(xy_after _ _ _ _ _ _ _ _ C3 F4)as C4.
             unfold sign_select_value.
             eapply xy_return_eval;[exact C4|cbn[call_cont];apply call_cont_base;exact BASE|].
             intros mf FRAME;unfold selector_raw in END;rewrite SG in END;apply END;exact FRAME.
       -- apply Control.skip_sequence_total;apply Control.return_start_total.
          destruct(xy_selected_look mn _ _ _ _ _ _ _ C3)as[L1[L2[D1 D2]]].
          eapply float_select_total.
          ++ eapply xy_x;exact C3.
          ++ eapply xy_y;exact C3.
          ++ exact L1.
          ++ exact L2.
          ++ eapply xy_load_x;exact C3.
          ++ eapply xy_load_y;exact C3.
          ++ exact D1.
          ++ exact D2.
          ++ unfold float_select_value;eapply xy_return_eval;[exact C3|cbn[call_cont];apply call_cont_base;exact BASE|].
             intros mf FRAME;unfold selector_raw in END;rewrite SG in END;apply END;exact FRAME.
Qed.
Print Assumptions selector_body_total.

Theorem selector_total_cont:forall mn original x y base Q,
 is_call_cont base->nan_value x=Vint Int.zero->nan_value y=Vint Int.zero->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(Returnstate(Vsingle(selector_raw mn x y))base mf))->
 Total.total Execution.ge Q(Callstate(Internal(selector_fn mn))[Vsingle x;Vsingle y]base original).
Proof.
 intros mn original x y base Q BASE NX NY END.
 destruct(xy_allocate original x y)as[e[ma[m[bx[bY[AL[BIND C]]]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - destruct mn;cbn[selector_fn Source.f_fminf Source.f_fmaxf fn_params fn_vars var_names];constructor.
   all:try(constructor;[simpl;tauto|constructor]).
   all:simpl;intros[EQ|BAD];[vm_compute in EQ;discriminate|contradiction].
 - destruct mn;change(Cexec.do_alloc_variables Execution.ge empty_env original xy_vars=(e,ma));exact AL.
 - destruct mn;change(Cexec.sem_bind_parameters Execution.ge quiet e ma xy_vars[Vsingle x;Vsingle y]=Some m);exact BIND.
 - rewrite selector_source_body;eapply selector_body_total;eauto.
Qed.
Theorem selector_total:forall mn original x y,
 nan_value x=Vint Int.zero->nan_value y=Vint Int.zero->
 Total.total Execution.ge(fun v mf=>v=Vsingle(selector_raw mn x y)/\OldFrame original mf)
 (Callstate(Internal(selector_fn mn))[Vsingle x;Vsingle y]Kstop original).
Proof. intros;eapply selector_total_cont;eauto;[exact I|];intros;constructor;auto. Qed.
Print Assumptions selector_total.

Theorem selector_finite:forall mn x y,finite32 x->finite32 y->finite32(selector_raw mn x y).
Proof.
 intros mn x y FX FY;unfold selector_raw,selector_value,selector_other;
 destruct(Int.cmp Cne(sign_bits x)(sign_bits y));
 destruct(Int.eq(sign_bits x)Int.zero);destruct(Float32.cmp Clt x y);destruct mn;assumption.
Qed.
Lemma compare_sign_11:Int.cmp Cne Int.one Int.one=false. Proof. reflexivity. Qed.
Lemma compare_sign_10:Int.cmp Cne Int.one Int.zero=true. Proof. reflexivity. Qed.
Lemma compare_sign_01:Int.cmp Cne Int.zero Int.one=true. Proof. reflexivity. Qed.
Lemma compare_sign_00:Int.cmp Cne Int.zero Int.zero=false. Proof. reflexivity. Qed.
Theorem selector_real:forall mn x y,finite32 x->finite32 y->
 real32(selector_raw mn x y)=if mn then Rmin(real32 x)(real32 y)else Rmax(real32 x)(real32 y).
Proof.
 intros mn x y FX FY;pose proof(finite_sign_real x FX)as SX;pose proof(finite_sign_real y FY)as SY.
 assert(ORDER:if Float32.cmp Clt x y then(real32 x<=real32 y)%R else(real32 y<=real32 x)%R).
 { destruct(Float32.cmp Clt x y)eqn:CP.
   - apply(finite_cmp_lt x y FX FY)in CP;lra.
   - apply Rnot_lt_le;intro LESS;apply(finite_cmp_lt x y FX FY)in LESS;congruence. }
 unfold selector_raw;rewrite(finite_sign_bits x FX),(finite_sign_bits y FY).
 destruct(Bsign 24 128 x), (Bsign 24 128 y);
 rewrite ?compare_sign_11,?compare_sign_10,?compare_sign_01,?compare_sign_00,?int_one_zero,?int_zero_zero;
 cbn in SX,SY;destruct(Float32.cmp Clt x y);destruct mn;cbn[selector_value selector_other]in *;
 symmetry;first[apply Rmin_left;lra|apply Rmin_right;lra|apply Rmax_left;lra|apply Rmax_right;lra].
Qed.
Theorem selector_finite_total_cont:forall mn original x y base Q,
 finite32 x->finite32 y->is_call_cont base->
 (forall mf,OldFrame original mf->Total.total Execution.ge Q(Returnstate(Vsingle(selector_raw mn x y))base mf))->
 Total.total Execution.ge Q(Callstate(Internal(selector_fn mn))[Vsingle x;Vsingle y]base original).
Proof. intros;eapply selector_total_cont;eauto using finite_nan_guard. Qed.
Print Assumptions selector_finite_total_cont.
Print Assumptions selector_real.
