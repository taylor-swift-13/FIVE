
from pathlib import Path
case=Path('paparazzi/models/float_quat_normalize')
template=Path('paparazzi/models/float_mat_inv_3d/rocq/execution_correspondence/problem/Closure.v').read_text()
rest=template[template.index('Theorem source_step_invariant:'):].replace('Execution.','QE.').replace('Source.','QS.').replace('ge allowed budget','ge allowed budget')
head=r"""From Stdlib Require Import List Bool.
From compcert Require Import Coqlib AST Values Memory Events Globalenvs Ctypes Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveQuatNormalize Require Import Source Execution.
From FiveQuatProof Require Import ClosureTermination QuatMemory.
From FiveGuidanceSemantics Require Import SemanticsSupport SourceClosure.
Import ListNotations.
Module QS:=FiveQuatNormalize.Source.
Module QE:=FiveQuatNormalize.Execution.
Definition ge:=QE.ge.
Definition allowed(fd:Csyntax.fundef):Prop:=
 match fd with
 | Internal f=>In f[QS.f_five_sqrtf;QS.f_float_quat_norm;QS.f_float_quat_normalize]
 | External ef _ _ _=>executable_builtin ef=true
 end.
Definition budget(_:type)(_:Csyntax.fundef):Prop:=True.
Definition SS:=SourceClosure.source_state ge allowed budget.
Lemma compatible_call:forall tyargs,
 tyargs=[tfloat]\/tyargs=[qptr]->
 SourceClosure.valid_call ge allowed budget(Tfunction tyargs tfloat cc_default)tfloat.
Proof.
 intros tyargs TYPES vf fd tas ret cc FIND CLASS TYPE.
 cbn[classify_fun]in CLASS;inversion CLASS;subst tas ret cc.
 assert(IN:ClosureTermination.allowed fd)by(eapply ClosureTermination.allowed_call;exact FIND).
 destruct IN as[id IN];unfold QS.global_definitions in IN.
 repeat destruct IN as[IN|IN];try contradiction;inversion IN;subst;
 destruct TYPES as[TYPES|TYPES];subst tyargs;cbn[type_of_fundef]in TYPE;try discriminate TYPE;
 split;[cbn[allowed];auto|exact I].
Qed.
Lemma internal_body:forall f,allowed(Internal f)->SourceClosure.core_stmt ge allowed budget(fn_body f).
Proof.
 intros f AL;destruct AL as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst f;
 cbn[fn_body QS.f_five_sqrtf QS.f_float_quat_norm QS.f_float_quat_normalize SourceClosure.core_stmt SourceClosure.core_expr SourceClosure.core_exprlist SourceClosure.nv];
 repeat split;try reflexivity;try exact I;
 apply compatible_call;auto.
Qed.
Lemma external_supported:forall ef args ret cc,allowed(External ef args ret cc)->executable_builtin ef=true.
Proof. auto. Qed.
Theorem entry_source:forall args m,SS(QE.entry args m).
Proof. intros;split;[unfold allowed;right;right;left;reflexivity|constructor]. Qed.
Theorem domain_preservation:forall args m,
 QE.entry args m=Callstate(Internal QS.f_float_quat_normalize)args Kstop m/\SS(QE.entry args m).
Proof. intros;split;[reflexivity|apply entry_source]. Qed.
"""
(case/'rocq/support/Closure.v').write_text(head+rest+r"""
Theorem reachable_step_correspondence:forall args m t reached tr next,
 star Csem.step QE.ge(QE.entry args m)t reached ->
 (closed_step tt reached tr next <-> Csem.step QE.ge reached tr next).
Proof. intros;apply one_step_correspondence;eapply source_reachable;eauto. Qed.
Theorem normal_result_memory_correspondence:forall args m t v mf b ofs n,
 (star closed_step tt(QE.entry args m)t(Returnstate v Kstop mf) <->
 star Csem.step QE.ge(QE.entry args m)t(Returnstate v Kstop mf))/\
 QE.observe_bytes mf b ofs n=Mem.loadbytes mf b ofs n.
Proof. intros;split;[apply whole_execution_correspondence|reflexivity]. Qed.
Print Assumptions reachable_step_correspondence.
Print Assumptions normal_result_memory_correspondence.
""")
