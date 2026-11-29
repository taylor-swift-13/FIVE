From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveTiltTwistProof Require Import QuatMemory Locals Pointers MainState MainExpr MainShape MainInvoke.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Ltac formula :=
 repeat first[
 apply ff_one |
 eapply ff_bin;[cbn;auto| |] |
 match goal with |-FloatForm ?done(Evalof(Efield(Evalof(Evar ?id _)_) ?fid tfloat)tfloat)=>
 let i:=eval vm_compute in(if Pos.eqb fid QS._x then 0%nat else if Pos.eqb fid QS._y then 1%nat else 2%nat)in
 apply(ff_local done id i);[vm_compute;auto 10|lia|vm_compute;auto 30]end].
Theorem entry_total:forall m bt pt bw pw bq pq,
 QMemory m bt pt->QMemory m bw pw->QMemory m bq pq->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr bt pt;Vptr bw pw;Vptr bq pq]m).
Proof.
 intros original bt pt bw pw bq pq T W Q.
 assert(OB:Objects original(inputs bt pt bw pw bq pq)).
 { intros id b p[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;assumption. }
 destruct(initialize original bt pt bw pw bq pq OB)as[e[ma[m[AL[BIND L]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;apply Control.sequence_total.
   eapply local_assignment with(id:=QS._z)(i:=0%nat);[exact L|vm_compute;auto 10|lia|apply rhs_double|].
   intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply local_assignment with(id:=QS._z)(i:=1%nat);[exact L1|vm_compute;auto 10|lia|apply rhs_double|].
   intros m2 L2;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply local_assignment with(id:=QS._z)(i:=2%nat);[exact L2|vm_compute;auto 10|lia|apply rhs_double|].
   intros m3 L3;apply Control.skip_sequence_total;apply Control.sequence_total.
   eapply invert_call with(bq:=bq)(pq:=pq).
   + exact L3.
   + right;right;left;reflexivity.
   + vm_compute;intros;intuition congruence.
   + intros m4 L4;apply Control.skip_sequence_total;apply Control.sequence_total.
     eapply vector_call.
     * exact L4.
     * intros i I;apply in_or_app;left;apply fields_in;exact I.
     * intros i I;apply in_or_app;right;destruct i as[|[|[|i]]];cbn;try lia;auto.
     * vm_compute;intros;intuition congruence.
     * intros m5 L5;apply Control.skip_sequence_total;apply Control.sequence_total.
       apply Control.sequence_total.
       eapply local_assignment with(id:=QS._axis)(i:=0%nat);[exact L5|vm_compute;auto 10|lia|apply rhs_float;formula|].
       intros m6 L6;apply Control.skip_sequence_total;apply Control.sequence_total.
       eapply local_assignment with(id:=QS._axis)(i:=1%nat);[exact L6|vm_compute;auto 10|lia|apply rhs_float;formula|].
       intros m7 L7;apply Control.skip_sequence_total.
       eapply local_assignment with(id:=QS._axis)(i:=2%nat);[exact L7|vm_compute;auto 10|lia|apply rhs_float;formula|].
       intros m8 L8;apply Control.skip_sequence_total;apply Control.sequence_total.
       eapply external_assignment with(id:=QS._tilt)(target:=bt)(p:=pt)(i:=0%nat);[exact L8|left;reflexivity|lia|formula|].
       intros m9 L9;apply Control.skip_sequence_total;apply Control.sequence_total.
       eapply external_assignment with(id:=QS._tilt)(target:=bt)(p:=pt)(i:=1%nat);[exact L9|left;reflexivity|lia|formula|].
       intros m10 L10;apply Control.skip_sequence_total;apply Control.sequence_total.
       eapply external_assignment with(id:=QS._tilt)(target:=bt)(p:=pt)(i:=2%nat);[exact L10|left;reflexivity|lia|formula|].
       intros m11 L11;apply Control.skip_sequence_total;apply Control.sequence_total.
       eapply external_assignment with(id:=QS._tilt)(target:=bt)(p:=pt)(i:=3%nat);[exact L11|left;reflexivity|lia|formula|].
       intros m12 L12;apply Control.skip_sequence_total;apply Control.sequence_total.
       eapply normalize_call;[exact L12|].
       intros m13 L13;apply Control.skip_sequence_total.
       eapply chain_call;[exact L13|].
       intros m14 L14;destruct(free_locals _ _ _ _ (ml_locals _ _ _ _ _ L14))as[mf FREE].
       eapply Control.skip_call_total;[exact I|exact FREE|constructor;exact I].
Qed.
Print Assumptions entry_total.
