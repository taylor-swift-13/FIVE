(* Local source-domain closure includes the original Sfor and post-increment rules.
   No termination or source safety assumption is used for correspondence. *)
From Stdlib Require Import Bool List ZArith.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Determinism Ctypes Cop Csyntax Csem Cexec.
From FiveGuidanceSemantics Require Import SemanticsSupport.

Scheme expr_core_ind := Induction for expr Sort Prop
with exprlist_core_ind := Induction for exprlist Sort Prop.
Combined Scheme expr_exprlist_ind from expr_core_ind,exprlist_core_ind.
Scheme context_core_ind := Induction for context Sort Prop
with contextlist_core_ind := Induction for contextlist Sort Prop.
Combined Scheme context_contextlist_ind from context_core_ind,contextlist_core_ind.
Module LoopSourceClosure.
Section CLOSURE.
Variable ge:genv.
Variable allowed:Csyntax.fundef -> Prop.
Variable call_budget:type -> Csyntax.fundef -> Prop.
Definition nv (ty:type):Prop := type_is_volatile ty=false.
Definition valid_call (tyf tyout:type):Prop :=
 forall vf fd tyargs tyres cc,
 Genv.find_funct ge vf=Some fd ->
 classify_fun tyf=fun_case_f tyargs tyres cc ->
 type_of_fundef fd=Tfunction tyargs tyres cc -> allowed fd /\ call_budget tyout fd.
Fixpoint core_expr (a:expr):Prop :=
 match a with
 | Eval _ ty | Eloc _ _ _ ty | Evar _ ty | Esizeof _ ty | Ealignof _ ty => nv ty
 | Efield a _ ty | Evalof a ty | Ederef a ty | Eaddrof a ty
 | Eunop _ a ty | Ecast a ty | Eparen a _ ty => nv ty /\ core_expr a
 | Epostincr _ a ty => nv ty /\ nv(incrdecr_type ty) /\ core_expr a
 | Ebinop _ a b ty | Eassign a b ty | Ecomma a b ty
 | Eseqand a b ty | Eseqor a b ty => nv ty /\ core_expr a /\ core_expr b
 | Eassignop _ a b tyres ty => nv ty /\ nv tyres /\ core_expr a /\ core_expr b
 | Econdition a b c ty => nv ty /\ core_expr a /\ core_expr b /\ core_expr c
 | Ecall a al ty => nv ty /\ core_expr a /\ core_exprlist al /\ valid_call(typeof a) ty
 | Ebuiltin ef _ al ty => nv ty /\ executable_builtin ef=true /\ core_exprlist al
 end
with core_exprlist (al:exprlist):Prop :=
 match al with Enil => True | Econs a al => core_expr a /\ core_exprlist al end.

Ltac unpack := repeat match goal with H:_ /\ _ |- _ => destruct H end.
Lemma core_nv: forall a, core_expr a -> nv(typeof a).
Proof. destruct a; simpl; intros; unpack; tauto. Qed.
Lemma core_no_builtin_mut:
 (forall a,core_expr a -> no_builtin a=true) /\
 (forall al,core_exprlist al -> no_builtin_list al=true).
Proof.
 apply expr_exprlist_ind; simpl; intros; unpack; try contradiction;
 repeat match goal with |- _ && _=true => apply Bool.andb_true_iff;split end; auto.
Qed.
Lemma context_type_equal_mut:
 (forall from to C, context from to C -> forall a b,
 typeof a=typeof b -> typeof(C a)=typeof(C b)) /\
 (forall from C, contextlist from C -> True).
Proof.
 apply context_contextlist_ind; simpl; intros; auto.
Qed.
Lemma core_context_mut:
 (forall from to C, context from to C -> forall a b,
 core_expr(C a) -> core_expr a /\
 (typeof a=typeof b -> core_expr b -> core_expr(C b))) /\
 (forall from C, contextlist from C -> forall a b,
 core_exprlist(C a) -> core_expr a /\
 (typeof a=typeof b -> core_expr b -> core_exprlist(C b))).
Proof.
 apply context_contextlist_ind; simpl; intros; unpack; try contradiction;
 try (split; auto; intros; repeat split; auto; fail).
 all: try match goal with IH:forall a b, _ |- _ =>
   specialize(IH a b ltac:(assumption)); destruct IH as [HO HR];
   split; auto; intros; repeat split; auto end.
 all: try match goal with CT:Csem.context _ _ ?C, VC:valid_call(typeof(?C ?A)) _ |- _ =>
   rewrite <-(proj1 context_type_equal_mut _ _ _ CT _ _ ltac:(assumption)); assumption end.
all: assert(VC:valid_call(typeof(C b)) ty) by (rewrite <-(proj1 context_type_equal_mut k RV C c a b H);exact H3).
 all: destruct(VC vf fd tyargs tyres cc H5 H6 H7);assumption.
Qed.
Lemma core_context_hole: forall from to C, context from to C -> forall a,
 core_expr(C a) -> core_expr a.
Proof. intros; exact(proj1(proj1 core_context_mut _ _ _ H a a H0)). Qed.
Lemma core_context_replace: forall from to C, context from to C -> forall a b,
 core_expr(C a) -> typeof a=typeof b -> core_expr b -> core_expr(C b).
Proof. intros; eapply(proj2(proj1 core_context_mut _ _ _ H a b H0));eauto. Qed.

Lemma lred_type: forall e a m a' m', lred ge e a m a' m' -> typeof a'=typeof a.
Proof. intros; inversion H; subst; simpl; auto. Qed.
Lemma rred_type: forall a m t a' m', rred ge a m t a' m' -> typeof a'=typeof a.
Proof. intros; inversion H; subst; simpl; auto. Qed.
Lemma core_lred: forall e a m a' m',
 core_expr a -> lred ge e a m a' m' -> core_expr a'.
Proof. intros; inversion H0; subst; simpl in *; unpack; auto. Qed.
Lemma nv_deref_silent: forall ty m b ofs bf t v,
 nv ty -> deref_loc ge ty m b ofs bf t v -> t=E0.
Proof. intros; inversion H0; subst; unfold nv in *; congruence. Qed.
Lemma nv_assign_silent: forall ty m b ofs bf v t m' v',
 nv ty -> assign_loc ge ty m b ofs bf v t m' v' -> t=E0.
Proof. intros; inversion H0; subst; unfold nv in *; congruence. Qed.
Lemma core_rred: forall a m t a' m',
 core_expr a -> rred ge a m t a' m' -> t=E0 /\ core_expr a'.
Proof.
 intros a m t a' m' CO RED; inversion RED; subst; simpl in CO; unpack;
 try contradiction; split; simpl; eauto using nv_deref_silent,nv_assign_silent;
 try (repeat split; auto; fail).
 - destruct b; simpl; repeat split; auto.
 - eapply(proj1(executable_builtin_silent _ _ _ _ _ _ _ ltac:(eassumption) ltac:(eassumption))).
Qed.
Lemma core_callred: forall a m fd args ty,
 core_expr a -> callred ge a m fd args ty -> allowed fd /\ call_budget ty fd /\ nv ty /\ typeof a=ty.
Proof.
 intros a m fd args ty CO RED; inversion RED; subst; simpl in CO; unpack;
 destruct(H6 vf fd tyargs tyres cconv H H2 H1);repeat split;auto.
Qed.

Fixpoint core_stmt (s:statement):Prop :=
 match s with
 | Sskip | Sreturn None => True
 | Sdo a | Sreturn(Some a) => core_expr a
 | Ssequence a b => core_stmt a /\ core_stmt b
 | Sifthenelse a b c => core_expr a /\ core_stmt b /\ core_stmt c
 | Sfor init test incr body => core_stmt init /\ core_expr test /\ core_stmt incr /\ core_stmt body
 | _ => False end.
Inductive core_cont:cont -> Prop :=
 | core_stop: core_cont Kstop
 | core_seq: forall s k, core_stmt s -> core_cont k -> core_cont(Kseq s k)
 | core_do: forall k, core_cont k -> core_cont(Kdo k)
 | core_return: forall k, core_cont k -> core_cont(Kreturn k)
 | core_if: forall a b k, core_stmt a -> core_stmt b -> core_cont k -> core_cont(Kifthenelse a b k)
 | core_for2: forall test incr body k,
   core_expr test -> core_stmt incr -> core_stmt body -> core_cont k ->
   core_cont(Kfor2 test incr body k)
 | core_for3: forall test incr body k,
   core_expr test -> core_stmt incr -> core_stmt body -> core_cont k ->
   core_cont(Kfor3 test incr body k)
 | core_for4: forall test incr body k,
   core_expr test -> core_stmt incr -> core_stmt body -> core_cont k ->
   core_cont(Kfor4 test incr body k)
 | core_call: forall f e C ty k,
   context RV RV C -> nv ty ->
   (forall a, typeof a=ty -> core_expr a -> core_expr(C a)) ->
   core_cont k -> core_cont(Kcall f e C ty k).

Definition source_state (s:Csem.state):Prop :=
 match s with
 | State _ stmt k _ _ => core_stmt stmt /\ core_cont k
 | ExprState _ a k _ _ => core_expr a /\ core_cont k
 | Callstate fd _ k _ => allowed fd /\ core_cont k
 | Returnstate _ k _ => core_cont k
 | Stuckstate => True end.
Hypothesis internal_body: forall f, allowed(Internal f) -> core_stmt(fn_body f).
Hypothesis external_supported: forall ef args ret cc,
 allowed(External ef args ret cc) -> executable_builtin ef=true.

Lemma source_callback_free: forall s,source_state s -> callback_free_state s.
Proof.
 destruct s; simpl; intros; unpack; auto.
 - eapply(proj1 core_no_builtin_mut);eauto.
 - destruct fd; simpl;auto;eauto.
Qed.
Lemma core_call_cont: forall k,core_cont k -> core_cont(call_cont k).
Proof. induction 1;simpl;auto using core_cont. Qed.
Lemma source_estep: forall s t s',source_state s -> estep ge s t s' -> t=E0 /\ source_state s'.
Proof.
 intros s t s' INV STEP; inversion STEP; subst; simpl in INV;unpack.
 - split;auto;simpl;split;auto.
   eapply core_context_replace;[eassumption|eassumption|symmetry;eapply lred_type;eauto|].
   eapply core_lred;[eapply core_context_hole;eauto|eauto].
 - pose proof(core_context_hole _ _ _ H0 _ H1) as CA.
   destruct(core_rred _ _ _ _ _ CA H) as [TR CO];split;auto;simpl;split;auto.
   eapply core_context_replace;[eassumption|eassumption|symmetry;eapply rred_type;eauto|eauto].
 - pose proof(core_context_hole _ _ _ H0 _ H1) as CA.
   destruct(core_callred _ _ _ _ _ CA H) as [ALLOW [BUD [NV TY]]].
   split;auto;simpl;split;auto.
   eapply core_call;[eassumption|exact NV| |eassumption].
   intros a0 HT CO;eapply core_context_replace;[eassumption|eassumption|congruence|eassumption].
 - split;auto;exact I.
Qed.
Lemma source_sstep: forall s t s',source_state s -> sstep ge s t s' -> t=E0 /\ source_state s'.
Proof.
 intros s t s' INV STEP;inversion STEP;subst;simpl in INV;unpack;try contradiction;
 split;auto;simpl;try (repeat split;eauto using core_cont,core_call_cont,internal_body;fail).
 all: try match goal with CC:core_cont(Kseq _ _) |- _ => inversion CC;subst;auto end.
 all: try match goal with CC:core_cont(Kdo _) |- _ => inversion CC;subst;auto end.
 all: try match goal with CC:core_cont(Kifthenelse _ _ _) |- _ => inversion CC;subst;auto end.
 all: try match goal with CC:core_cont(Kfor2 _ _ _ _) |- _ => inversion CC;subst;simpl;repeat split;eauto using core_cont end.
 all: try match goal with CC:core_cont(Kfor3 _ _ _ _) |- _ => inversion CC;subst;simpl;repeat split;eauto using core_cont end.
 all: try match goal with CC:core_cont(Kfor4 _ _ _ _) |- _ => inversion CC;subst;simpl;repeat split;eauto using core_cont end.
 all: try match goal with CC:core_cont(Kreturn _) |- _ => inversion CC;subst;eauto using core_call_cont end.
 all: try match goal with CC:core_cont(Kcall _ _ _ _ _) |- _ => inversion CC;subst;auto end.
 all: try match goal with CC:core_cont ?K |- _ => tryif is_var K then fail else (inversion CC;subst;auto) end.
 all: try solve [split;[assumption|apply core_seq;[simpl;repeat split;auto|assumption]]].
 - destruct b;auto.
 - eapply(proj1(executable_builtin_silent _ _ _ _ _ _ _ ltac:(eapply external_supported;eauto) ltac:(eassumption))).
Qed.
Theorem source_step_invariant: forall s t s',source_state s -> Csem.step ge s t s' -> t=E0 /\ source_state s'.
Proof. intros s t s' INV [ES|SS];eauto using source_estep,source_sstep. Qed.
Theorem source_silent:forall s,source_state s -> silent_state ge s.
Proof. intros s INV t s' STEP;exact(proj1(source_step_invariant _ _ _ INV STEP)). Qed.
Theorem source_do_step_exact:forall cb asm w s t s',source_state s ->
 ((exists rule, In(TR rule t s')(Cexec.do_step ge cb asm w s)) <-> Csem.step ge s t s').
Proof. intros;apply pure_do_step_exact;eauto using source_callback_free,source_silent. Qed.
End CLOSURE.
End LoopSourceClosure.

From compcert Require Import Csyntaxdefs Smallstep.
From FiveVariance Require Import Source Execution.
Import ListNotations.
Module QS:=FiveVariance.Source.
Module QE:=FiveVariance.Execution.
Definition ge:=QE.ge.
Definition allowed(fd:Csyntax.fundef):Prop:=
 match fd with
 | Internal f=>In f[QS.f_variance_f;QS.f_covariance_f]
 | External ef _ _ _=>executable_builtin ef=true
 end.
Definition budget(_:type)(_:Csyntax.fundef):Prop:=True.
Definition SS:=LoopSourceClosure.source_state ge allowed budget.
Definition ast_prog:AST.program Csyntax.fundef type :=
 {|AST.prog_defs:=QS.global_definitions;
   AST.prog_public:=QS.public_idents;AST.prog_main:=QS._main|}.
Lemma source_ast:program_of_program QS.prog=ast_prog.
Proof.
 unfold QS.prog,Csyntaxdefs.mkprogram,program_of_program.
 destruct(Csyntaxdefs.build_composite_env' QS.composites I);reflexivity.
Qed.
Lemma ge_base:genv_genv ge=Genv.globalenv ast_prog.
Proof.
 unfold ge,QE.ge,Csem.globalenv.
 cbv beta iota zeta delta [genv_genv];rewrite source_ast;reflexivity.
Qed.
Lemma allowed_call:forall v fd,Genv.find_funct ge v=Some fd ->
 exists id,In(id,Gfun fd)QS.global_definitions.
Proof.
 intros v fd FIND;rewrite ge_base in FIND.
 exact(Genv.find_funct_inversion ast_prog v FIND).
Qed.
Lemma compatible_call:
 LoopSourceClosure.valid_call ge allowed budget
 (Tfunction [tptr tfloat;tptr tfloat;tuint] tfloat cc_default) tfloat.
Proof.
 intros vf fd tas tyres cc FIND CLASS TYPE.
 cbn[classify_fun]in CLASS;inversion CLASS;subst tas tyres cc.
 destruct(allowed_call _ _ FIND)as[id IN];unfold QS.global_definitions in IN.
 repeat destruct IN as[IN|IN];try contradiction;inversion IN;subst;
 cbn[type_of_fundef]in TYPE;try discriminate TYPE.
 all: split;[cbn[allowed In];auto 10|exact I].
Qed.
Local Opaque LoopSourceClosure.valid_call.
Lemma internal_body:forall f,allowed(Internal f)->LoopSourceClosure.core_stmt ge allowed budget(fn_body f).
Proof.
 intros f AL;destruct AL as[EQ|[EQ|BAD]];try contradiction;subst f;
 cbn[fn_body QS.f_variance_f QS.f_covariance_f LoopSourceClosure.core_stmt LoopSourceClosure.core_expr LoopSourceClosure.core_exprlist LoopSourceClosure.nv];
 repeat split;try reflexivity;try exact I;
 apply compatible_call.
Qed.
Lemma external_supported:forall ef args ret cc,allowed(External ef args ret cc)->executable_builtin ef=true.
Proof. auto. Qed.
Theorem entry_source:forall args m,SS(QE.entry args m).
Proof. intros;split;[cbn[allowed In];auto 10|constructor]. Qed.
Theorem domain_preservation:forall args m,
 QE.entry args m=Callstate(Internal QS.f_variance_f)args Kstop m/\SS(QE.entry args m).
Proof. intros;split;[reflexivity|apply entry_source]. Qed.
Theorem source_step_invariant:forall s t s',SS s -> Csem.step ge s t s' -> t=E0 /\ SS s'.
Proof. exact(LoopSourceClosure.source_step_invariant ge allowed budget internal_body external_supported). Qed.
Theorem one_step_correspondence:forall cb asm w s t s',SS s ->
 ((exists rule,In(TR rule t s')(Cexec.do_step ge cb asm w s)) <-> Csem.step ge s t s').
Proof. exact(LoopSourceClosure.source_do_step_exact ge allowed budget internal_body external_supported). Qed.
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
