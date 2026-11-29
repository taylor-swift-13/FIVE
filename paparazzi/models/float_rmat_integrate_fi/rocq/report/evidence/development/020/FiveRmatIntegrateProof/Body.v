From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveRmatIntegrateProof Require Import Memory Matrix Rates MainState MainExpressions MainCalls.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveRmatIntegrate.Source. Module QE:=FiveRmatIntegrate.Execution.
Definition act(i:nat):=Sdo(Eassign(LocalArray.local_cell QS._exp_omega_dt i)(MainExpressions.rhs i)tfloat).
Fixpoint init_from(i n:nat):statement:=match n with
 |0%nat=>MainCalls.calls|S n'=>Ssequence(act i)(init_from(S i)n')end.
Lemma source_body:fn_body QS.f_float_rmat_integrate_fi=init_from 0 9.
Proof. reflexivity. Qed.
Theorem entry_total:forall original rm rp omega wp dt,
 MMemory original rm rp->RMemory original omega wp->
 (forall i,(i<9)%nat->Mem.valid_access original Mfloat32 rm(offset rp i)Writable)->
 Mem.range_perm original rm(base rp)(base rp+36)Cur Writable->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr rm rp;Vptr omega wp;Vsingle dt]original).
Proof.
 intros original rm rp omega wp dt MM RM WRITE WR.
 destruct(MainState.initialize original rm rp omega wp dt MM RM WRITE)as[e[ma[m[sr[sw[sd[exp[out[AL[BIND L]]]]]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite source_body;cbn[init_from];unfold act.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L|lia|].
   intros m1 L1;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L1|lia|].
   intros m2 L2;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L2|lia|].
   intros m3 L3;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L3|lia|].
   intros m4 L4;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L4|lia|].
   intros m5 L5;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L5|lia|].
   intros m6 L6;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L6|lia|].
   intros m7 L7;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L7|lia|].
   intros m8 L8;apply Control.skip_sequence_total.
   apply Control.sequence_total;eapply MainExpressions.assignment_total;[exact L8|lia|].
   intros m9 L9;apply Control.skip_sequence_total.
   eapply MainCalls.calls_total;[exact L9|exact WR].
Qed.
Print Assumptions entry_total.
