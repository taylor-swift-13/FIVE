From FiveVarianceTermination Require Import Spec.
From FiveVarianceProof Require Import Entry.
From PprzTrigRelationSupport Require Import Total.
Theorem all_successors_terminate:Spec.AllSuccessorsTerminate.
Proof. intros args m PRE;apply(Total.total_termination _ (fun v mf=>v=Values.Vsingle FiveVarianceProof.Domain.ActualResult/\FiveVarianceProof.Memory.Frame m mf));apply entry_total;exact PRE. Qed.
Print Assumptions all_successors_terminate.
