From Stdlib Require Import List ZArith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cstrategy.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveVarianceProof Require Import Domain Memory Syntax Expr Steps.
Import ListNotations. Local Open Scope Z_scope.
Theorem loop_skip_total:forall old e b p,
 Lookups e->ZeroArray(Vptr b p)old->
 forall Q f k,
 (forall mf,Context old e mf DS(rho b p N)->Total.total QE.ge Q(State f Sskip k e mf))->
 forall i m,0<=i<=N->Context old e m DS(rho b p i)->
 Total.total QE.ge Q(State f(Sfor Sskip Test Inc LoopBody)k e m).
Proof.
 intros old e b p ENV ZA Q f k END.
 assert(AUX:forall rem:nat,forall i m,rem=Z.to_nat(N-i)->0<=i<=N->
 Context old e m DS(rho b p i)->
 Total.total QE.ge Q(State f(Sfor Sskip Test Inc LoopBody)k e m)).
 { intro rem;induction rem using lt_wf_ind;intros i m REM B C.
   pose proof(test_read _ _ _ _ _ _ C ENV B)as TEST.
   destruct(Z_lt_dec i N)as[LT|GE].
   - assert(T:Z.ltb i N=true)by(apply Z.ltb_lt;exact LT);rewrite T in TEST.
     eapply Control.for_true_pure_total;[reflexivity|exact TEST|reflexivity|].
     eapply body_total;[exact C|exact ENV|exact ZA|lia|].
     intros mb CB;apply Control.for_skip_body_total.
     eapply increment_total;[exact CB|exact ENV|lia|].
     intros mf CF;apply Control.for_skip_advance_total.
     eapply H with(m:=Z.to_nat(N-(i+1)))(m0:=mf)(i:=i+1).
     + rewrite REM;apply Z2Nat.inj_lt;lia.
     + reflexivity.
     + lia.
     + exact CF.
   - assert(EQ:i=N)by lia;subst i.
     assert(T:Z.ltb N N=false)by(apply Z.ltb_ge;lia);rewrite T in TEST.
     eapply Control.for_false_pure_total;[reflexivity|exact TEST|reflexivity|apply END;exact C].
 }
 intros i m B C;eapply AUX;[reflexivity|exact B|exact C].
Qed.
Theorem loop_total:forall old e m b p Q f k,
 Context old e m DS(base_rho b p)->Lookups e->ZeroArray(Vptr b p)old->
 (forall mf,Context old e mf DS(rho b p N)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f Loop k e m).
Proof.
 intros old e m b p Q f k C ENV ZA END;unfold Loop;apply Control.for_start_total;[discriminate|].
 eapply init_i_total;[exact C|exact ENV|].
 intros mf CF;apply Control.skip_sequence_total.
 eapply loop_skip_total;[exact ENV|exact ZA|exact END|unfold N;lia|exact CF].
Qed.
Print Assumptions loop_total.
