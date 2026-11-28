From Stdlib Require Import Bool List Arith Lia Wellfounded.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csem Cexec Cstrategy Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation AtomicProgress.
From FivePIDSupport Require Import Atomic.
From FivePIDRecheckSupport Require Import MathGuards.
From FiveCrazyflieLPF2P Require Import Source Execution.
From FiveLPRecheckAttempt001 Require Import Tracked TrackedControl.
Local Open Scope nat_scope.
Theorem atomic_do_prefix_total:forall Q e k a m v mf,
 atomic_expr a=true->atomic_eval FiveCrazyflieLPF2P.Execution.ge e m a=Some(v,mf)->atomic_math_guarded FiveCrazyflieLPF2P.Execution.ge e m a->
 Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(State FiveCrazyflieLPF2P.Source.f_lpf2pApply Sskip k e mf)->
 Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(ExprState FiveCrazyflieLPF2P.Source.f_lpf2pApply a(Kdo k)e m).
Proof.
 intros Q e k;apply(well_founded_induction(well_founded_ltof _ Atomic.atomic_rank)(fun a=>forall m v mf,
 atomic_expr a=true->atomic_eval FiveCrazyflieLPF2P.Execution.ge e m a=Some(v,mf)->atomic_math_guarded FiveCrazyflieLPF2P.Execution.ge e m a->
 Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(State FiveCrazyflieLPF2P.Source.f_lpf2pApply Sskip k e mf)->Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(ExprState FiveCrazyflieLPF2P.Source.f_lpf2pApply a(Kdo k)e m))).
 intros a IH m v mf AT EV MG END;destruct(Cexec.is_val a)eqn:VAL.
 - destruct a;try discriminate VAL;cbn[atomic_eval pure_rval]in EV;inversion EV;subst;apply TrackedControl.do_value_total;exact END.
 - apply Tracked.next.
   + apply TrackedControl.expression_control;exact(proj1 MG).
   + eapply Atomic.atomic_nonvalue_progress;eauto;intros w ty EQ;rewrite EQ in VAL;discriminate.
   + intros t next[ES|SS].
     * destruct(atomic_defined_estep FiveCrazyflieLPF2P.Execution.ge FiveCrazyflieLPF2P.Source.f_lpf2pApply a(Kdo k)e m t next v mf AT EV ES)as[a'[m'[NEXT[TR[AT' EV']]]]];subst next.
       destruct(atomic_math_estep _ _ _ _ _ _ _ _ _ _ AT EV MG ES)as[b[mb[EQ MG']]];inversion EQ;subst b mb.
       eapply IH;[unfold ltof;eapply Atomic.atomic_reduction_rank;exact ES|exact AT'|exact EV'|exact MG'|exact END].
     * inversion SS;subst;discriminate VAL.
Qed.
Print Assumptions atomic_do_prefix_total.
