From compcert Require Import Values.
From FiveVarianceRefutation Require Import Spec.
From FiveVarianceProof Require Import Domain Entry.
From PprzTrigRelationSupport Require Import Total.
Theorem zero_variance_refutation:Spec.ZeroVarianceRefutation.
Proof.
 intros args m PRE;pose proof(entry_total args m PRE)as T;split.
 - destruct(total_returns _ _ _ T)as[tr[v[mf[PATH[EQ FRAME]]]]];subst v;exists tr,mf;exact PATH.
 - intros tr v mf PATH;split.
   + exact(proj1(Total.total_result _ _ _ _ _ _ T PATH)).
   + split;[exact actual_nan|exact actual_not_zero].
Qed.
Print Assumptions zero_variance_refutation.
