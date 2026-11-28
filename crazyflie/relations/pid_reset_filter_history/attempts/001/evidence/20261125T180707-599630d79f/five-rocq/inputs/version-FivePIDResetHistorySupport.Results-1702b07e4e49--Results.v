From Stdlib Require Import List ZArith Lia.
From compcert Require Import Integers Floats AST Values Memory.
From FivePIDResetHistory Require Import Spec.
From FivePIDResetHistorySupport Require Import Contract Memory Numerics Effects Execution Views Conditions Driver Witness Bridge.
Import ListNotations.
Theorem every_execution:Spec.EveryExecution.
Proof. intros m q H d;pose proof(analyze m q H d)as FC;constructor.
 - split;[exact(fact_va _ _ _ FC)|exact(fact_vb _ _ _ FC)].
 - split;[exact(initial_a _ _ (fact_a4 _ _ _ FC))|exact(initial_b _ _ (fact_a4 _ _ _ FC))].
 - apply before_images;exact H.
 - apply history_words;exact H.
 - apply output_words;exact H.
 - apply fields_words;exact H.
 - apply final_objects;exact H.
 - apply byte_frame;exact H.
 - apply global_frame;exact H.
 - exact(effect_valid _ _ _ (tails m q d FC 0%nat ltac:(lia))).
 - destruct(output_words m q H d)as[A B];apply equality_false;assumption.
Qed.
Theorem execution_exists:Spec.ExecutionExists.
Proof. intros m q H;destruct(driver_exists m q H)as[d _];exists d;split;[apply every_execution;exact H|apply safety;exact H]. Qed.
Lemma actual_counterexample:exists m q(d:Driver q m),Admissible m q/\Observed q m d/\run_a q m d<>run_b q m d.
Proof.
 destruct(Witness.nonvacuity Mem.empty)as[q[allocated[first[m[ALLOC[A[B H]]]]]]].
 destruct(driver_exists m q H)as[d _];exists m,q,d;split;[exact H|split;[apply every_execution;exact H|]].
 pose proof(analyze m q H d)as FC;rewrite(fact_va _ _ _ FC),(fact_vb _ _ _ FC);intro EQ;injection EQ as EQ;apply expected_nonzero;exact EQ.
Qed.
Theorem counterexample:Spec.Counterexample.
Proof. destruct actual_counterexample as[m[q[d[H[OBS NE]]]]];split.
 - intro ALL;apply NE;apply ALL;exact H.
 - exists m,q,d;auto.
Qed.
Print Assumptions every_execution.
Print Assumptions execution_exists.
Print Assumptions counterexample.
