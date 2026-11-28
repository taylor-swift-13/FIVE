From Stdlib Require Import List ZArith.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore Total PlainEntry.
From PprzTrigInitSupport Require Import Control.
From StabCbmcAttempt001 Require Import ObserverExpressions LookupAssertion.
Import ListNotations.
Open Scope Z_scope.
Local Opaque X.ge P.prog.
(** Assertion7 contains only global names. This exact original expression runs
    in a global-only caller fragment so that the observation return frees no
    harness locals; every pre-existing object, including all eight actual main
    locals, is retained for the subsequent original call. *)
Theorem original_lookup_fragment_exists m table bsin bcos lookup:
 Genv.find_symbol X.ge P._pprz_trig_int=Some table->
 Genv.find_symbol X.ge P._pprz_itrig_sin=Some bsin->Genv.find_funct X.ge(Vptr bsin Ptrofs.zero)=Some(Internal P.f_pprz_itrig_sin)->
 Genv.find_symbol X.ge P._pprz_itrig_cos=Some bcos->Genv.find_funct X.ge(Vptr bcos Ptrofs.zero)=Some(Internal P.f_pprz_itrig_cos)->
 (forall n,0<=n<6434->Mem.load Mint16signed m table(2*n)=Some(Vint(lookup n)))->lookup 0=Int.zero->lookup 6433=Int.repr 16383->
 exists mf t,star Csem.step X.ge
 (ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m)t(Returnstate(Vint Int.one)Kstop mf)/\
 Mem.unchanged_on(old_blocks m)m mf.
Proof.
 intros TS SS SF CS CF TABLE L0 LE.
 assert(T:Total.total X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)
 (ExprState H.f_main(original_assertion_expr 7)(Kreturn Kstop)empty_env m)).
 { apply(original_lookup_assertion_total X.ge(fun v mf=>v=Vint Int.one/\Mem.unchanged_on(old_blocks m)m mf)H.f_main empty_env m(Kreturn Kstop)table bsin bcos lookup).
   - reflexivity.
   - reflexivity.
   - exact TS.
   - exact SS.
   - exact SF.
   - exact CS.
   - exact CF.
   - exact TABLE.
   - exact L0.
   - exact LE.
   -
   intros mf FRAME;eapply return_value_total with(res:=Vint Int.one)(mf:=mf);[reflexivity|reflexivity|]. constructor;auto. }
 destruct(total_exists_return _ _ _ T)as[v[mf[t[RUN[EQ FRAME]]]]];subst v;exists mf,t;auto.
Qed.
Print Assumptions original_lookup_fragment_exists.
