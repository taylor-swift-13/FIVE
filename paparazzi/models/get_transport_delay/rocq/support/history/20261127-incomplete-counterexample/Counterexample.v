From Stdlib Require Import List ZArith Lia String.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceSemantics Require Import SemanticsSupport.
From FiveShared.verification Require Import Obligations.
From FivePaparazziGetTransportDelay Require Import Source Execution.
From FivePaparazziGetTransportDelaySupport Require Import Inputs Expressions.
Import ListNotations.
Local Open Scope Z_scope.
Fixpoint zero_cells(n:nat)(m:mem)(b:block):mem:=
 match n with O=>m|S k=>
 match Mem.store Mfloat32(zero_cells k m b)b(4+4*Z.of_nat k)(Vsingle Float32.zero)with Some mf=>mf|None=>m end end.
Definition allocated:=Mem.alloc Mem.empty 0 84.
Definition object_block:=snd allocated.
Definition zeros:=zero_cells 20(fst allocated)object_block.
Definition initmem:=match Mem.store Mint8unsigned zeros object_block 0(Vint(Int.repr 20))with Some ma=>
 match Mem.store Mint8unsigned ma object_block 1(Vint Int.zero)with Some mb=>mb|None=>ma end|None=>zeros end.
Definition args:list val:=[Vptr object_block Ptrofs.zero].
Definition initial:=entry args initmem.
Lemma initialized_endpoint : initialized_precondition args initmem.
Proof.
 exists object_block,Ptrofs.zero,0,20;split;[reflexivity|];split;[unfold Ring;lia|].
 unfold Memory;split;[vm_compute;intuition discriminate|];split;[vm_compute;reflexivity|];split;[vm_compute;reflexivity|].
 intros i I;exists Float32.zero;assert(C:0<=i<=20)by lia;apply bounded_cases in C.
 repeat match goal with H:_ \/ _|-_=>destruct H end;subst i;try lia;vm_compute;reflexivity.
Qed.
Definition next(s:Csem.state):option Csem.state:=
 match closed_transitions s with TR _ [] s'::_=>match s' with Stuckstate=>None|_=>Some s' end|_=>None end.
Fixpoint replay(n:nat)(s:Csem.state):Csem.state:=
 match n with O=>s|S k=>match next s with Some s'=>replay k s'|None=>s end end.
Fixpoint replay_valid(n:nat)(s:Csem.state):Prop:=
 match n with O=>True|S k=>match next s with Some s'=>callback_free_state s /\ replay_valid k s'|None=>True end end.
Lemma next_sound : forall s s',next s=Some s' ->callback_free_state s ->Csem.step ge s E0 s'.
Proof.
 intros s s' NS CF;unfold next,closed_transitions,transitions in NS.
 destruct(Cexec.do_step ge no_external no_external Execution.quiet_world s)as[|tr rest]eqn:DS;try discriminate.
 destruct tr as[rule t target];destruct t;try discriminate;destruct target;inversion NS;subst s'.
 all:eapply supported_nonstuck_transition;[exact CF|rewrite DS;left;reflexivity|discriminate].
Qed.
Lemma replay_path : forall n s,replay_valid n s ->star Csem.step ge s E0(replay n s).
Proof.
 induction n;intros s OK;[constructor|];cbn[replay replay_valid]in *.
 destruct(next s)as[s'|]eqn:N;[|constructor];destruct OK as[CF OK].
 eapply star_step;[eapply next_sound;eauto|apply IHn;exact OK|reflexivity].
Qed.
Definition failing:=replay 100 initial.
Lemma replay_checked : replay_valid 100 initial.
Proof. vm_compute;repeat split;exact I. Qed.
Definition tag(s:Csem.state):nat:=match s with State _ _ _ _ _=>0|ExprState _ _ _ _ _=>1|Callstate _ _ _ _=>2|Returnstate _ _ _=>3|Stuckstate=>4 end.
Eval vm_compute in tag failing.
Definition failing_expression:=match failing with ExprState _ a _ _ _=>a|_=>Eval Vundef tvoid end.
Eval vm_compute in failing_expression.
