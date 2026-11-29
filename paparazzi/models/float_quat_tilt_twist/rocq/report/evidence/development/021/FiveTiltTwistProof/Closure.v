From Stdlib Require Import List Bool.
From compcert Require Import Coqlib AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveTiltTwist Require Import Source Execution.
From FiveTiltTwistProof Require Import ClosureTermination QuatMemory.
From FiveGuidanceSemantics Require Import SemanticsSupport SourceClosure.
Import ListNotations.
Module QS:=FiveTiltTwist.Source.
Module QE:=FiveTiltTwist.Execution.
Definition ge:=QE.ge.
Definition allowed(fd:Csyntax.fundef):Prop:=
 match fd with
 | Internal f=>In f[QS.f_five_sqrtf;QS.f_float_quat_norm;QS.f_float_quat_normalize;QS.f_float_quat_inv_comp;QS.f_float_quat_wrap_shortest;QS.f_float_quat_inv_comp_norm_shortest;QS.f_float_quat_invert;QS.f_float_quat_vmult;QS.f_float_quat_tilt_twist]
 | External ef _ _ _=>executable_builtin ef=true
 end.
Definition budget(_:type)(_:Csyntax.fundef):Prop:=True.
Definition SS:=SourceClosure.source_state ge allowed budget.
Definition signatures:list(list type*type):=
 [([tfloat],tfloat);([qptr],tfloat);([qptr],tvoid);([qptr;qptr;qptr],tvoid);([qptr;qptr],tvoid);([tptr(Tstruct QS._FloatVect3 noattr);qptr;tptr(Tstruct QS._FloatVect3 noattr)],tvoid)].
Lemma compatible_call:forall tyargs ret,
 In(tyargs,ret)signatures->
 SourceClosure.valid_call ge allowed budget(Tfunction tyargs ret cc_default)ret.
Proof.
 intros tyargs ret TYPES vf fd tas tyres cc FIND CLASS TYPE.
 cbn[classify_fun]in CLASS;inversion CLASS;subst tas tyres cc.
 assert(IN:ClosureTermination.allowed fd)by(eapply ClosureTermination.allowed_call;exact FIND).
 destruct IN as[id IN];unfold QS.global_definitions in IN.
 repeat destruct IN as[IN|IN];try contradiction;inversion IN;subst;
 destruct TYPES as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]];try contradiction;
 inversion EQ;subst;cbn[type_of_fundef]in TYPE;try discriminate TYPE.
 all: split;[cbn[allowed In];auto 15|exact I].
Qed.
Local Opaque SourceClosure.valid_call.
Lemma internal_body:forall f,allowed(Internal f)->SourceClosure.core_stmt ge allowed budget(fn_body f).
Proof.
 intros f AL;destruct AL as[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|[EQ|BAD]]]]]]]]];try contradiction;subst f;
 cbn[fn_body QS.f_five_sqrtf QS.f_float_quat_norm QS.f_float_quat_normalize QS.f_float_quat_inv_comp QS.f_float_quat_wrap_shortest QS.f_float_quat_inv_comp_norm_shortest QS.f_float_quat_invert QS.f_float_quat_vmult QS.f_float_quat_tilt_twist SourceClosure.core_stmt SourceClosure.core_expr SourceClosure.core_exprlist SourceClosure.nv];
 repeat split;try reflexivity;try exact I;
 apply compatible_call;cbn[signatures In];auto 15.
Qed.
Lemma external_supported:forall ef args ret cc,allowed(External ef args ret cc)->executable_builtin ef=true.
Proof. auto. Qed.
Theorem entry_source:forall args m,SS(QE.entry args m).
Proof. intros;split;[cbn[allowed In];auto 15|constructor]. Qed.
Theorem domain_preservation:forall args m,
 QE.entry args m=Callstate(Internal QS.f_float_quat_tilt_twist)args Kstop m/\SS(QE.entry args m).
Proof. intros;split;[reflexivity|apply entry_source]. Qed.
Theorem source_step_invariant:forall s t s',SS s -> Csem.step ge s t s' -> t=E0 /\ SS s'.
Proof. exact(SourceClosure.source_step_invariant ge allowed budget internal_body external_supported). Qed.
Theorem one_step_correspondence:forall cb asm w s t s',SS s ->
 ((exists rule,In(TR rule t s')(Cexec.do_step ge cb asm w s)) <-> Csem.step ge s t s').
Proof. exact(SourceClosure.source_do_step_exact ge allowed budget internal_body external_supported). Qed.
Definition closed_step := QE.model_step QE.no_external QE.no_external QE.quiet_world.
Theorem source_reachable:forall args m t reached,
 star Csem.step ge(QE.entry args m)t reached -> SS reached.
Proof.
 intros args m t reached PATH.
 pose proof(entry_source args m) as INIT.
 induction PATH;auto;apply IHPATH;exact(proj2(source_step_invariant _ _ _ INIT H)).
Qed.
Theorem whole_execution_correspondence:forall args m t final,
 star closed_step tt(QE.entry args m)t final <->
 star Csem.step ge(QE.entry args m)t final.
Proof.
 intros args m t final;split;intro PATH;
 pose proof(entry_source args m) as INIT;
 revert INIT;induction PATH;intros INV;[constructor| |constructor|].
 - pose proof(proj1(one_step_correspondence QE.no_external QE.no_external QE.quiet_world _ _ _ INV)H)as STEP.
   eapply star_step;[exact STEP|apply IHPATH;exact(proj2(source_step_invariant _ _ _ INV STEP))|assumption].
 - eapply star_step.
   + apply(proj2(one_step_correspondence QE.no_external QE.no_external QE.quiet_world _ _ _ INV));exact H.
   + apply IHPATH;exact(proj2(source_step_invariant _ _ _ INV H)).
   + assumption.
Qed.
Theorem invalid_operation_correspondence:forall args m t reached,
 star Csem.step ge(QE.entry args m)t reached ->
 (QE.source_error reached <->
 ~QE.normal_return reached /\ nostep closed_step tt reached).
Proof.
 intros args m t reached PATH.
 pose proof(source_reachable _ _ _ _ PATH)as INV.
 unfold QE.source_error;split;intros[N STOP];split;auto;intros tr nxt STEP;apply(STOP tr nxt).
 - apply(proj1(one_step_correspondence QE.no_external QE.no_external QE.quiet_world _ _ _ INV));exact STEP.
 - apply(proj2(one_step_correspondence QE.no_external QE.no_external QE.quiet_world _ _ _ INV));exact STEP.
Qed.
Print Assumptions one_step_correspondence.
Print Assumptions whole_execution_correspondence.
Print Assumptions invalid_operation_correspondence.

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
