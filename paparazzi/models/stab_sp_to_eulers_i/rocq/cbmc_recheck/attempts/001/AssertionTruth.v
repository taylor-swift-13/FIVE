From Stdlib Require Import List ZArith.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total PlainEntry.
From PprzTrigInitSupport Require Import Control.
From PidTotalTiltSupport Require Import AttitudeEntry.
From StabCbmcAttempt001 Require Import ObserverExpressions RecheckArithmetic ByteCopy BoolTree AssertionTrees CacheAssertion LookupAssertion.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.

(** This is a continuation-parametric execution theorem for the actual exported
    assertion argument. It allows the original lookup assertion to allocate and
    free its callee stack while preserving all pre-existing bytes. *)
Definition CsemAssertionTrue(n:nat)(e:env)(m:mem):Prop:=forall Q f k,
 (forall mf,Mem.unchanged_on(old_blocks m)m mf->total X.ge Q(ExprState f(Eval(Vint Int.one)tint)k e mf))->
 total X.ge Q(ExprState f(original_assertion_expr n)k e m).
Lemma tree_assertion_true n e m:TrueTree X.ge e m(original_assertion_expr n)->CsemAssertionTrue n e m.
Proof.
 intros TREE Q f k END;eapply true_tree_total;[exact TREE|apply END;apply Mem.unchanged_on_refl].
Qed.
Theorem original_assertion_1_true e m bo byloc y:
 e!H._output=Some(bo,eu_ty)->e!H._y=Some(byloc,tint)->
 Mem.load Mint32 m bo 0=Some(Vint(roll_bits y))->Mem.load Mint32 m byloc 0=Some(Vint(Int.repr y))->CsemAssertionTrue 1 e m.
Proof.
 intros EO EY O Y;apply tree_assertion_true;apply tree_pure;try reflexivity;exact(assertion_1_value e m bo byloc y EO EY O Y).
Qed.
Theorem original_assertion_2_true e m bo bx x:
 e!H._output=Some(bo,eu_ty)->e!H._x=Some(bx,tint)->
 Mem.load Mint32 m bo 4=Some(Vint(pitch_bits x))->Mem.load Mint32 m bx 0=Some(Vint(Int.repr x))->CsemAssertionTrue 2 e m.
Proof.
 intros EO EX O XX;apply tree_assertion_true;apply tree_pure;try reflexivity;exact(assertion_2_value e m bo bx x EO EX O XX).
Qed.
Theorem original_assertion_3_true e m bo:e!H._output=Some(bo,eu_ty)->Mem.load Mint32 m bo 8=Some(Vint Int.zero)->CsemAssertionTrue 3 e m.
Proof.
 intros EO O;apply tree_assertion_true;apply tree_pure;try reflexivity;exact(assertion_3_value e m bo EO O).
Qed.
Theorem original_assertion_4_true e m bo y:e!H._output=Some(bo,eu_ty)->Mem.load Mint32 m bo 0=Some(Vint(roll_bits y))->command_bound y->CsemAssertionTrue 4 e m.
Proof. intros E O B;apply tree_assertion_true;exact(assertion_4_tree e m bo y E O B). Qed.
Theorem original_assertion_5_true e m bo x:e!H._output=Some(bo,eu_ty)->Mem.load Mint32 m bo 4=Some(Vint(pitch_bits x))->command_bound x->CsemAssertionTrue 5 e m.
Proof. intros E O B;apply tree_assertion_true;exact(assertion_5_tree e m bo x E O B). Qed.
Theorem original_assertion_6_true e m sb:e!H._state=None->Genv.find_symbol X.ge H._state=Some sb->
 Mem.load Mint8unsigned m sb 436=Some(Vint(Int.repr 2))->Mem.load Mint32 m sb 464=Some(Vint Int.zero)->CsemAssertionTrue 6 e m.
Proof. intros E S ST Y;apply tree_assertion_true;exact(assertion_6_tree e m sb E S ST Y). Qed.
Theorem original_assertion_7_true e m table bsin bcos lookup:
 e!H._pprz_itrig_sin=None->e!H._pprz_itrig_cos=None->
 Genv.find_symbol X.ge P._pprz_trig_int=Some table->
 Genv.find_symbol X.ge P._pprz_itrig_sin=Some bsin->Genv.find_funct X.ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin)->
 Genv.find_symbol X.ge P._pprz_itrig_cos=Some bcos->Genv.find_funct X.ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos)->
 (forall n,0<=n<6434->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n)))->lookup 0=Int.zero->lookup 6433=Int.repr 16383->CsemAssertionTrue 7 e m.
Proof.
 intros ES EC TS SS SF CS CF TABLE L0 LE Q f k END.
 eapply original_lookup_assertion_total;[exact ES|exact EC|exact TS|exact SS|exact SF|exact CS|exact CF|exact TABLE|exact L0|exact LE|exact END].
Qed.
Theorem original_assertion_8_true e m ba:e!H._actual=Some(ba,eu_ty)->
 Mem.load Mint32 m ba 0=Some(Vint(Int.repr 2857))->Mem.load Mint32 m ba 4=Some(Vint(Int.repr(-2858)))->Mem.load Mint32 m ba 8=Some(Vint Int.zero)->CsemAssertionTrue 8 e m.
Proof. intros E PH TH PS;apply tree_assertion_true;exact(assertion_8_tree e m ba E PH TH PS). Qed.
Theorem original_assertion_9_true e m bw:e!H._words=Some(bw,tarray tuint 3)->Mem.loadbytes m bw 0 12=Some witness_bytes->CsemAssertionTrue 9 e m.
Proof. intros E B;apply tree_assertion_true;exact(assertion_9_tree e m bw E B). Qed.

(** The observation continuation returns the exact original assertion expression
    from the actual main function's local environment. No nondet/assert callback
    or whole-main execution is claimed by this caller-fragment adapter. *)
Definition AssertionObserver(n:nat)(e:env)(m:mem):Csem.state:=
 ExprState H.f_main(original_assertion_expr n)(Kreturn Kstop)e m.
Definition ObserverFreeable(e:env)(m:mem):Prop:=forall mx,
 Mem.unchanged_on(old_blocks m)m mx->exists mf,Mem.free_list mx(blocks_of_env X.ge e)=Some mf.
Theorem assertion_observer_total n e m:
 ObserverFreeable e m->CsemAssertionTrue n e m->
 total X.ge(fun v _=>v=Vint Int.one)(AssertionObserver n e m).
Proof.
 intros FREE TRUTH;unfold AssertionObserver;apply TRUTH.
 intros mx FRAME;destruct(FREE mx FRAME)as[mf CLEAN].
 eapply return_value_total with(res:=Vint Int.one)(mf:=mf);[reflexivity|exact CLEAN|].
 constructor;reflexivity.
Qed.
Theorem assertion_observer_exists n e m:
 ObserverFreeable e m->CsemAssertionTrue n e m->exists mf t,
 star Csem.step X.ge(AssertionObserver n e m)t(Returnstate(Vint Int.one)Kstop mf).
Proof.
 intros FREE TRUTH;destruct(total_exists_return _ _ _(assertion_observer_total n e m FREE TRUTH))as[v[mf[t[RUN EQ]]]].
 subst v;exists mf,t;exact RUN.
Qed.
Theorem assertion_observer_all_returns n e m t v mf:
 ObserverFreeable e m->CsemAssertionTrue n e m->
 star Csem.step X.ge(AssertionObserver n e m)t(Returnstate v Kstop mf)->v=Vint Int.one.
Proof.
 intros FREE TRUTH RUN;exact(Total.total_result X.ge _ _ _ _ _(assertion_observer_total n e m FREE TRUTH)RUN).
Qed.
Print Assumptions original_assertion_1_true.
Print Assumptions original_assertion_7_true.
Print Assumptions original_assertion_9_true.
Print Assumptions assertion_observer_exists.
Print Assumptions assertion_observer_all_returns.
