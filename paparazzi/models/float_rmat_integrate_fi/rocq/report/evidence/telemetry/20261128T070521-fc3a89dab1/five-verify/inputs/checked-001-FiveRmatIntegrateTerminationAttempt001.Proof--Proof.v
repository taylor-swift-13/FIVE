From FiveRmatIntegrateTermination Require Import Spec.
From FiveRmatIntegrateProof Require Import ClosureTermination.
Theorem all_successors_terminate : Spec.AllSuccessorsTerminate.
Proof. exact ClosureTermination.all_successor_termination. Qed.
Print Assumptions all_successors_terminate.
