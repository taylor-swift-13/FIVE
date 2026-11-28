From Stdlib Require Import List.
From compcert Require Import Coqlib Floats Values Memory Events Ctypes Csyntax Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation CallfreeExecution ContinuationLift.
From FiveLowpassSupport Require Import Straightline.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Bits.
From FiveLPSupport Require Import Bits.
From FiveCrazyflieLPF2P Require Import Source Execution.
From FiveLPRecheck Require Import Spec.
From FiveLPRecheckAttempt001 Require Import Tracked.
Import ListNotations.
Definition Owner(s:Csem.state):Prop:=match s with
 |State f _ _ _ _|ExprState f _ _ _ _=>f=FiveCrazyflieLPF2P.Source.f___FLOAT_BITS
 |Callstate(Internal f)_ _ _=>f=FiveCrazyflieLPF2P.Source.f___FLOAT_BITS
 |Callstate(External _ _ _ _)_ _ _=>False|_=>True end.
Lemma owner_step:forall s t n,normal_state s=true->Owner s->Csem.step FiveCrazyflieLPF2P.Execution.ge s t n->Owner n.
Proof.
 intros s t n N O[ES|SS].
 - inversion ES;subst;cbn[Owner]in *;try exact O;try exact I.
   exfalso;eapply normal_no_callred;eauto.
 - inversion SS;subst;cbn[normal_state]in N;try discriminate;cbn[Owner]in *;auto.
Qed.
Lemma owner_control:forall s result,Owner s->state_eval FiveCrazyflieLPF2P.Execution.ge s=Some result->SourceControl s.
Proof.
 intros s result O EV;destruct s as[f st k e m|f a k e m|fd args k m|v k m|];cbn[Owner]in O;cbn[SourceControl];try exact I;try discriminate EV.
 - right;exact O.
 - split;[right;exact O|intro EQ;rewrite O in EQ;vm_compute in EQ;discriminate].
 - destruct fd;[right;exact O|contradiction].
Qed.
Lemma owner_plug:forall base s,Owner s->Owner(plug_state base s).
Proof. intros base s;destruct s;cbn[Owner SourceControl plug_state];tauto. Qed.
Lemma plug_control:forall base s,SourceControl s->SourceControl(plug_state base s).
Proof. intros base s;destruct s;cbn[Owner SourceControl plug_state];tauto. Qed.
Lemma helper_total_cont:forall Q initial base value mf,
 normal_state initial=true->call_names initial->Owner initial->
 state_eval FiveCrazyflieLPF2P.Execution.ge initial=Some(value,mf)->is_call_cont base->
 Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(Returnstate value base mf)->
 Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(plug_state base initial).
Proof.
 intros Q initial base value mf N CN OWN EV BASE END.
 pose proof(normal_all_successors_terminate FiveCrazyflieLPF2P.Execution.ge initial N)as AC.
 revert N CN OWN EV;induction AC as[s AC IH];intros N CN OWN EV.
 assert(INV:execution_invariant FiveCrazyflieLPF2P.Execution.ge s).
 { split;[exact N|split;[exact CN|exists(value,mf);exact EV]]. }
 destruct(invariant_progress FiveCrazyflieLPF2P.Execution.ge s INV)as[[v[m EQ]]|[t[next STEP]]].
 - subst s;cbn[state_eval]in EV;injection EV as V M;subst v m;exact END.
 - assert(NR:~normal_return s).
   { intros[v[m EQ]];subst s;eapply Total.final_nostep;exact STEP. }
   apply Tracked.next.
   + apply plug_control;eapply owner_control;eauto.
   + exists t,(plug_state base next);eapply plug_normal_step;eauto.
   + intros tr target LIFTED.
     destruct(plug_step_inverse FiveCrazyflieLPF2P.Execution.ge base s tr target BASE N NR LIFTED)as[raw[EQ RAW]];subst target.
     destruct(normal_step_forward FiveCrazyflieLPF2P.Execution.ge s tr raw(value,mf)N EV RAW)as[NN EN].
     apply(IH raw);[exists tr;exact RAW|exact NN| |eapply owner_step;eauto|exact EN].
     exact(normal_step_names FiveCrazyflieLPF2P.Execution.ge s tr raw N CN RAW).
 all:match goal with|-?G=>idtac "OPEN" G end.
Qed.
Theorem bits_tracked:forall x m base Q,is_call_cont base->
 (forall mf,OldFrame m mf->Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(Returnstate(Vint(Float32.to_bits x))base mf))->
 Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(Callstate(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)[Vsingle x]base m).
Proof.
 intros x m base Q BASE END;destruct(FiveLPSupport.Bits.bits_evaluator x m)as[mf[EV FRAME]].
 change(Tracked.total FiveCrazyflieLPF2P.Execution.ge Q(plug_state base(FiveLPSupport.Bits.bits_entry x m))).
 eapply helper_total_cont;[apply FiveLPSupport.Bits.bits_normal|apply FiveLPSupport.Bits.bits_names|reflexivity|exact EV|exact BASE|].
 apply END;exact FRAME.
Qed.
