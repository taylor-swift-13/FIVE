From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Values Memory Events Ctypes Csyntax Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import AtomicDenotation CallfreeExecution.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveTiltTwistProof Require Import Atomic.
Inductive Straight:statement->Prop:=
| straight_skip:Straight Sskip
| straight_do:forall a,atomic_expr a=true->Straight(Sdo a)
| straight_seq:forall a b,Straight a->Straight b->Straight(Ssequence a b).
Lemma straight_normal:forall s,Straight s->forall ge e ret m out mf,
 stmt_eval ge e ret s m=Some(out,mf)->out=Nnormal.
Proof.
 intros s H;induction H;intros ge e ret m out mf EV;cbn[stmt_eval]in EV.
 - inversion EV;reflexivity.
 - destruct(atomic_eval ge e m a)as[[v mm]|];try discriminate;inversion EV;reflexivity.
 - destruct(stmt_eval ge e ret a m)as[[oo mm]|]eqn:A;try discriminate.
   rewrite(IHStraight1 _ _ _ _ _ _ A)in EV;eapply IHStraight2;eauto.
Qed.
Theorem straight_total:forall s,Straight s->forall ge Q f e k m mf,
 stmt_eval ge e(fn_return f)s m=Some(Nnormal,mf)->
 Total.total ge Q(State f Sskip k e mf)->
 Total.total ge Q(State f s k e m).
Proof.
 intros s H;induction H;intros ge Q f e k m mf EV END.
 - cbn[stmt_eval]in EV;inversion EV;subst;exact END.
 - cbn[stmt_eval]in EV;destruct(atomic_eval ge e m a)as[[v mm]|]eqn:A;try discriminate;inversion EV;subst.
   apply Control.do_total;eapply Atomic.atomic_do_prefix_total;eauto.
 - cbn[stmt_eval]in EV;destruct(stmt_eval ge e(fn_return f)a m)as[[oo mm]|]eqn:A;try discriminate.
   assert(oo=Nnormal)by(eapply straight_normal;[eassumption|exact A]);subst oo.
   apply Control.sequence_total;eapply IHStraight1;[exact A|].
   apply Control.skip_sequence_total;eapply IHStraight2;[exact EV|exact END].
Qed.
