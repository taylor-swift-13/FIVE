From Stdlib Require Import Bool List Arith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation AtomicProgress.
From FiveGuidanceSemantics Require Import WeightedTermination.
Local Open Scope nat_scope.
Definition atomic_rank:=expression_rank(fun _=>0%nat).
Lemma atomic_nonvalue_progress:forall ge f a k e m v mf,
 atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->
 (forall w ty,a<>Eval w ty)->exists t s',Csem.step ge(ExprState f a k e m)t s'.
Proof.
 intros ge f a k e m v mf AT EV NV.
 pose proof(atomic_not_stuck ge e m a v mf AT EV RV(fun x=>x)a(ctx_top RV)eq_refl)as IM.
 inversion IM;subst.
 - exfalso;eapply NV;reflexivity.
 - eexists;eexists;left;eapply Csem.step_lred;eauto.
 - eexists;eexists;left;eapply Csem.step_rred;eauto.
 - assert(BAD:atomic_expr e0=true)by(eapply atomic_context_hole;eauto).
   inversion H;subst;discriminate.
Qed.
Lemma atomic_reduction_rank:forall ge f a k e m t a' m',
 Csem.estep ge(ExprState f a k e m)t(ExprState f a' k e m')->atomic_rank a'<atomic_rank a.
Proof.
 intros;inversion H;subst;unfold atomic_rank;
 eapply context_rank_decreases;eauto using lred_rank_decreases,rred_rank_decreases.
Qed.
Theorem atomic_do_prefix_total:forall ge Q f e k a m v mf,
 atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->
 Total.total ge Q(State f Sskip k e mf)->Total.total ge Q(ExprState f a(Kdo k)e m).
Proof.
 intros ge Q f e k.
 apply(well_founded_induction(well_founded_ltof _ atomic_rank)(fun a=>forall m v mf,
 atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->
 Total.total ge Q(State f Sskip k e mf)->Total.total ge Q(ExprState f a(Kdo k)e m))).
 intros a IH m v mf AT EV END;destruct(Cexec.is_val a)eqn:VAL.
 - destruct a;try discriminate VAL;cbn[atomic_eval pure_rval]in EV;inversion EV;subst;apply Control.do_value_total;exact END.
 - apply Total.total_next.
   + eapply atomic_nonvalue_progress;eauto;intros w ty EQ;rewrite EQ in VAL;discriminate.
   + intros t next[ES|SS].
     * destruct(atomic_defined_estep ge f a(Kdo k)e m t next v mf AT EV ES)as[a'[m'[NEXT[TR[AT' EV']]]]];subst next.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact AT'|exact EV'|exact END].
     * inversion SS;subst;discriminate VAL.
Qed.
Print Assumptions atomic_do_prefix_total.
