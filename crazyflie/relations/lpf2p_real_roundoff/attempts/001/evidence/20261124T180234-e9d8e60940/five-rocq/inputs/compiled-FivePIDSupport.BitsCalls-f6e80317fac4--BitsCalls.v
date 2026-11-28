From Stdlib Require Import List Classical.
From compcert Require Import Floats Values Memory Events Ctypes Csem Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation CallfreeExecution ContinuationLift.
From FiveLowpassSupport Require Import Straightline.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Bits.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Lemma normal_total_cont:forall ge Q initial base value mf,
 normal_state initial=true->call_names initial->
 state_eval ge initial=Some(value,mf)->is_call_cont base->
 Total.total ge Q(Returnstate value base mf)->
 Total.total ge Q(plug_state base initial).
Proof.
 intros ge Q initial base value mf N CN EV BASE END.
 pose proof(normal_all_successors_terminate ge initial N)as AC.
 revert N CN EV;induction AC as[s AC IH];intros N CN EV.
 assert(INV:execution_invariant ge s).
 { split;[exact N|split;[exact CN|exists(value,mf);exact EV]]. }
 destruct(invariant_progress ge s INV)as[[v[m EQ]]|[t[next STEP]]].
 - subst s;cbn[state_eval]in EV;injection EV as V M;subst v m;exact END.
 - assert(NR:~normal_return s).
   { intros[v[m EQ]];subst s;eapply Total.final_nostep;exact STEP. }
   apply Total.total_next.
   + exists t,(plug_state base next);eapply plug_normal_step;eauto.
   + intros tr target LIFTED.
     destruct(plug_step_inverse ge base s tr target BASE N NR LIFTED)as[raw[EQ RAW]];subst target.
     destruct(normal_step_forward ge s tr raw(value,mf)N EV RAW)as[NN EN].
     apply(IH raw);[exists tr;exact RAW|exact NN| |exact EN].
     exact(normal_step_names ge s tr raw N CN RAW).
Qed.
Theorem bits_total_cont:forall x m base Q,is_call_cont base->
 (forall mf,OldFrame m mf->Total.total Execution.ge Q(Returnstate(Vint(Float32.to_bits x))base mf))->
 Total.total Execution.ge Q(Callstate(Internal Source.f___FLOAT_BITS)[Vsingle x]base m).
Proof.
 intros x m base Q BASE END;destruct(bits_evaluator x m)as[mf[EV FRAME]].
 change(Total.total Execution.ge Q(plug_state base(bits_entry x m))).
 eapply normal_total_cont;[apply bits_normal|apply bits_names|exact EV|exact BASE|].
 apply END;exact FRAME.
Qed.
Print Assumptions normal_total_cont.
Print Assumptions bits_total_cont.
