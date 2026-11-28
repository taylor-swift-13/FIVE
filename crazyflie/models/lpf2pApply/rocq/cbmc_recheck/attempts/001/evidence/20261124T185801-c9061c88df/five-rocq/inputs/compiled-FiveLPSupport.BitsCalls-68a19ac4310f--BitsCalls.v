From Stdlib Require Import List Classical.
From compcert Require Import Floats Values Memory Events Ctypes Csem Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation CallfreeExecution ContinuationLift.
From FiveLowpassSupport Require Import Straightline.
From PprzTrigRelationSupport Require Import Total.
From FivePIDSupport Require Import Bits BitsCalls.
From FiveLPSupport Require Import Bits.
From FiveCrazyflieLPF2P Require Import Source Execution.
Import ListNotations.
Theorem bits_total_cont:forall x m base Q,is_call_cont base->
 (forall mf,OldFrame m mf->Total.total FiveCrazyflieLPF2P.Execution.ge Q(Returnstate(Vint(Float32.to_bits x))base mf))->
 Total.total FiveCrazyflieLPF2P.Execution.ge Q(Callstate(Internal FiveCrazyflieLPF2P.Source.f___FLOAT_BITS)[Vsingle x]base m).
Proof.
 intros x m base Q BASE END;destruct(bits_evaluator x m)as[mf[EV FRAME]].
 change(Total.total FiveCrazyflieLPF2P.Execution.ge Q(plug_state base(bits_entry x m))).
 eapply normal_total_cont;[apply bits_normal|apply bits_names|exact EV|exact BASE|].
 apply END;exact FRAME.
Qed.
Print Assumptions bits_total_cont.
