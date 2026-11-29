From FiveVarianceNoError Require Import Spec.
From FiveVarianceProof Require Import Entry Witness.
From PprzTrigRelationSupport Require Import Total.
Theorem no_error:Spec.NoError.
Proof. intros args m PRE;apply(Total.total_no_error _ (fun v mf=>v=Values.Vsingle FiveVarianceProof.Domain.ActualResult/\FiveVarianceProof.Memory.Frame m mf));apply entry_total;exact PRE. Qed.
Theorem domain_inhabited:exists args m,Domain.ValidInputs args m.
Proof. exact Witness.domain_inhabited. Qed.
Print Assumptions no_error.
Print Assumptions domain_inhabited.
