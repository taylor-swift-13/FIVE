
from pathlib import Path
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support/Body.v')
p.write_text(r"""From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveQuatOfRmatProof Require Import QuatMemory Matrix Locals Live Init Expressions Calls Syntax Conditions.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveQuatOfRmat.Source.
Module QE:=FiveQuatOfRmat.Execution.
Lemma outputs_total:forall original e sq sw qb qp wb wp m b,
 Live original e sq sw qb qp wb wp m(branch_ready b)->b<4->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_of_rmat(outputs b)Kstop e m).
Proof.
 intros original e sq sw qb qp wb wp m b L B.
 assert(FIN:forall mf,Live original e sq sw qb qp wb wp mf(branch_ready b)->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_of_rmat Sskip Kstop e mf)).
 { intros mf LF;destruct(free_locals _ _ _ _ (lv_locals LF))as[fin FREE].
   eapply Control.skip_call_total;[exact I|exact FREE|constructor;exact I]. }
 unfold outputs,output_stmt;apply Control.sequence_total.
 eapply output_assignment_total;[exact L|lia|apply output_formula;lia|].
 intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply output_assignment_total;[exact L1|lia|apply output_formula;lia|].
 intros m2 L2;apply Control.skip_sequence_total;apply Control.sequence_total.
 eapply output_assignment_total;[exact L2|lia|apply output_formula;lia|].
 intros m3 L3;apply Control.skip_sequence_total.
 eapply output_assignment_total;[exact L3|lia|apply output_formula;lia|exact FIN].
Qed.
Lemma branch_total:forall original e sq sw qb qp wb wp m b,
 Live original e sq sw qb qp wb wp m[QS._tr]->b<4->
 Total.total QE.ge(fun _ _=>True)(State QS.f_float_quat_of_rmat(branch b)Kstop e m).
Proof.
 intros original e sq sw qb qp wb wp m b L B.
 unfold branch;apply Control.sequence_total;unfold root_stmt.
 eapply sqrt_assignment_total;[exact L|apply two_scalar|apply sqrt_formula;exact B|].
 intros m1 L1;apply Control.skip_sequence_total;apply Control.sequence_total;unfold factor_stmt.
 eapply local_assignment_total.
 - exact L1.
 - apply four_scalar.
 - unfold factor_rhs;eapply rhs_mixed;[cbn;tauto|apply form_local;left;reflexivity].
 - intros m2 L2;apply Control.skip_sequence_total;eapply outputs_total;[exact L2|exact B].
Qed.
Lemma branches_total:forall original e sq sw qb qp wb wp m,
 Live original e sq sw qb qp wb wp m[QS._tr]->
 Total.total QE.ge(fun _ _=>True)
 (State QS.f_float_quat_of_rmat(Sifthenelse cond0(branch 0)
 (Sifthenelse cond1(branch 1)(Sifthenelse cond2(branch 2)(branch 3))))Kstop e m).
Proof.
 intros original e sq sw qb qp wb wp m L.
 eapply simple_if_total;[exact L|apply cond0_compare|apply branch_total with(original:=original)(sq:=sq)(sw:=sw)(qb:=qb)(qp:=qp)(wb:=wb)(wp:=wp);[exact L|lia]|].
 unfold cond1;eapply and_if_total.
 - exact L.
 - apply cmp_fields;[apply form_matrix with(i:=0);lia|apply form_matrix with(i:=4);lia].
 - apply cmp_fields;[apply form_matrix with(i:=0);lia|apply form_matrix with(i:=8);lia].
 - reflexivity.
 - eapply branch_total;[exact L|lia].
 - eapply simple_if_total;[exact L|apply cond2_compare| |].
   + eapply branch_total;[exact L|lia].
   + eapply branch_total;[exact L|lia].
Qed.
Theorem entry_total:forall original qb qp wb wp,
 QMemory original qb qp->MMemory original wb wp->
 Total.total QE.ge(fun _ _=>True)(QE.entry[Vptr qb qp;Vptr wb wp]original).
Proof.
 intros original qb qp wb wp QM MM.
 destruct(initialize original qb qp wb wp QM MM)as[e[ma[m[sq[sw[AL[BIND L]]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite body_shape;unfold body;apply Control.sequence_total;unfold trace_stmt.
   eapply local_assignment_total.
   + exact L.
   + vm_compute;auto 30.
   + apply rhs_float;exact trace_formula.
   + intros m1 L1;apply Control.skip_sequence_total;eapply branches_total;exact L1.
Qed.
Print Assumptions entry_total.
""")
