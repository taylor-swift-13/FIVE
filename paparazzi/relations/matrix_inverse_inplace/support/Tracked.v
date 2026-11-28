From Stdlib Require Import List ZArith Lia Classical.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress AtomicDenotation AtomicProgress CallfreeExecution PhaseComposition FactorShell.
From FiveInv2Case Require Import Certificates BuiltinFabs.
From FiveMatrixInplaceSupport Require Import Contract MathGuards.
Import ListNotations.
Definition G(ge:Csem.genv)(s:Csem.state):Prop:=match s with ExprState _ a _ e m=>fp_math_guarded ge e m a|_=>True end.
Definition MCP(ge:Csem.genv)(P:Csem.state->Prop)(target:Csem.state):Prop:=certificate ge P target/\forall s,P s->G ge s.
Lemma mc_prepend:forall ge P initial middle target,unique_transition ge initial middle->G ge initial->MCP ge P target->P middle->MCP ge(fun s=>s=initial\/P s)target.
Proof. intros ge P initial middle target U GI[C MG]PM;split;[eapply prepend_certificate;eauto|intros s[->|PS];[exact GI|apply MG;exact PS]]. Qed.
Lemma mc_join:forall ge P Q middle target,MCP ge P middle->MCP ge Q target->Q middle->MCP ge(fun s=>P s\/Q s)target.
Proof. intros ge P Q middle target[PC PG][QC QG]QI;split;[eapply join_certificate;eauto|intros s[PS|QS];[apply PG|apply QG];assumption]. Qed.
Lemma lred_type:forall ge e a m b mf,lred ge e a m b mf->typeof b=typeof a.
Proof. intros;inversion H;subst;reflexivity. Qed.
Lemma rred_type:forall ge a m t b mf,rred ge a m t b mf->typeof b=typeof a.
Proof. intros;inversion H;subst;reflexivity. Qed.
Lemma estep_expr_type:forall ge f a k e m t b mf,Csem.estep ge(ExprState f a k e m)t(ExprState f b k e mf)->typeof b=typeof a.
Proof. intros ge f a k e m t b mf ST;inversion ST;subst;try discriminate;eapply context_type_eq;eauto using lred_type,rred_type. Qed.
Definition AtomicInv(ge:Csem.genv)(f:function)(k:cont)(e:env)(ty:type)(v:val)(mf:mem)(s:Csem.state):Prop:=exists a m,s=ExprState f a k e m/\typeof a=ty/\atomic_expr a=true/\atomic_eval ge e m a=Some(v,mf)/\atomic_math_guarded ge e m a.
Lemma atomic_inv_literal:forall ge f k e ty v mf a m,typeof a=ty->atomic_eval ge e m a=Some(v,mf)->literal RV a=true->ExprState f a k e m=ExprState f(Eval v ty)k e mf.
Proof. intros ge f k e ty v mf a m TY EV L;destruct(literal_r_inv _ L)as[w[tw EQ]];subst a;cbn[atomic_eval pure_rval]in EV;inversion EV;subst;exact eq_refl. Qed.
Lemma atomic_inv_step:forall ge f k e ty v mf s t next,AtomicInv ge f k e ty v mf s->s<>ExprState f(Eval v ty)k e mf->Csem.step ge s t next->AtomicInv ge f k e ty v mf next.
Proof. intros ge f k e ty v mf s t next[a[m[-> [TY[AT[EV MG]]]]]]NF STEP.
 destruct(literal RV a)eqn:L;[exfalso;apply NF;eapply atomic_inv_literal;eauto|].
 destruct STEP as[ES|SS];[|inversion SS;subst;discriminate].
 destruct(atomic_defined_estep ge f a k e m t next v mf AT EV ES)as[b[mb[EQ[TT[AB EB]]]]].
 destruct(atomic_math_estep ge f a k e m t next v mf AT EV MG ES)as[c[mc[EQ2 GC]]];rewrite EQ in EQ2;inversion EQ2;subst c mc.
 exists b,mb;split;[exact EQ|];split;[rewrite(estep_expr_type ge f a k e m t b mb ltac:(rewrite<-EQ;exact ES));exact TY|].
 split;[exact AB|];split;[exact EB|exact GC]. Qed.
Lemma atomic_mc:forall ge f k e ty v mf,MCP ge(AtomicInv ge f k e ty v mf)(ExprState f(Eval v ty)k e mf).
Proof. intros ge f k e ty v mf;split.
 - split.
 + intros s INV;pose proof INV as ORIGINAL;destruct(classic(s=ExprState f(Eval v ty)k e mf))as[EQ|NE];[left;exact EQ|].
   destruct INV as[a[m[-> [TY[AT[EV MG]]]]]].
   assert(L:literal RV a=false)by(destruct(literal RV a)eqn:L;[exfalso;apply NE;eapply atomic_inv_literal;eauto|reflexivity]).
   destruct(immediate_has_step ge f a k e m L ltac:(pose proof(atomic_not_stuck ge e m a v mf AT EV)as NS;exact(NS RV(fun x=>x)a(ctx_top RV)eq_refl)))as[t[next ST]].
   right;exists t,next;split;[exact ST|eapply atomic_inv_step;[exact ORIGINAL|exact NE|exact ST]].
 + intros;eapply atomic_inv_step;eauto.
 - intros s[a[m[-> [_[_[_ MG]]]]]];exact(proj1 MG). Qed.
Lemma do_start_unique:forall ge f a k e m,unique_transition ge(State f(Sdo a)k e m)(ExprState f a(Kdo k)e m).
Proof. intros;split;[right;constructor|intros;exact(do_step_unique _ _ _ _ _ _ _ _ H)]. Qed.
Lemma do_value_unique:forall ge f v ty k e m,unique_transition ge(ExprState f(Eval v ty)(Kdo k)e m)(State f Sskip k e m).
Proof. intros;split;[right;constructor|intros t next[ES|SS];[pose proof(estep_not_val _ _ _ _ _ _ _ _ ES);discriminate|inversion SS;subst;auto]]. Qed.
Lemma return_start_unique:forall ge f a k e m,unique_transition ge(State f(Sreturn(Some a))k e m)(ExprState f a(Kreturn k)e m).
Proof. intros;split;[right;constructor|intros t next[ES|SS];[inversion ES|inversion SS;subst;auto;repeat match goal with H:_\/_|-_=>destruct H end;discriminate]]. Qed.
Lemma return_value_unique:forall ge f v ty k e m result mf,sem_cast v ty(fn_return f)m=Some result->Mem.free_list m(blocks_of_env ge e)=Some mf->unique_transition ge(ExprState f(Eval v ty)(Kreturn k)e m)(Returnstate result(call_cont k)mf).
Proof. intros ge f v ty k e m result mf CAST FREE;split;[right;eapply step_return_2;eauto|].
 intros t next[ES|SS];[pose proof(estep_not_val _ _ _ _ _ _ _ _ ES);discriminate|].
 inversion SS;subst;match goal with C:sem_cast _ _ _ _=Some _,F:Mem.free_list _ _=Some _|-_=>rewrite CAST in C;inversion C;subst;rewrite FREE in F;inversion F;subst;split;reflexivity end. Qed.
Lemma if_value_unique:forall ge f v ty yes no k e m choice,bool_val v ty m=Some choice->unique_transition ge(ExprState f(Eval v ty)(Kifthenelse yes no k)e m)(State f(if choice then yes else no)k e m).
Proof. intros ge f v ty yes no k e m choice BV;split;[right;eapply step_ifthenelse_2;exact BV|].
 intros t next[ES|SS];[pose proof(estep_not_val _ _ _ _ _ _ _ _ ES);discriminate|].
 inversion SS;subst;match goal with B:bool_val _ _ _=Some _|-_=>rewrite BV in B;inversion B;subst;split;reflexivity end. Qed.
Lemma do_mc_prefix:forall ge f e k a m v mf P target,atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->atomic_math_guarded ge e m a->MCP ge P target->P(State f Sskip k e mf)->exists Q,MCP ge Q target/\Q(State f(Sdo a)k e m).
Proof. intros ge f e k a m v mf P target AT EV MG END EP.
 pose proof(mc_prepend ge P _ _ target(do_value_unique ge f v(typeof a)k e mf)ltac:(exact I)END EP)as MID.
 assert(AI:AtomicInv ge f(Kdo k)e(typeof a)v mf(ExprState f a(Kdo k)e m))by(exists a,m;split;[reflexivity|];split;[reflexivity|];split;[exact AT|];split;[exact EV|exact MG]).
 pose proof(mc_join ge _ _ _ target(atomic_mc ge f(Kdo k)e(typeof a)v mf)MID(or_introl eq_refl))as JOIN.
 pose proof(mc_prepend ge _ _ _ target(do_start_unique ge f a k e m)ltac:(exact I)JOIN(or_introl AI))as ALL.
 eexists;split;[exact ALL|left;reflexivity]. Qed.
Lemma seq_mc_prefix:forall ge f a b k e m P target,MCP ge P target->P(State f a(Kseq b k)e m)->exists Q,MCP ge Q target/\Q(State f(Ssequence a b)k e m).
Proof. intros;pose proof(mc_prepend ge P _ _ target(seq_unique ge f a b k e m)ltac:(exact I)H H0)as ALL;eexists;split;[exact ALL|left;reflexivity]. Qed.
Lemma skipseq_mc_prefix:forall ge f a k e m P target,MCP ge P target->P(State f a k e m)->exists Q,MCP ge Q target/\Q(State f Sskip(Kseq a k)e m).
Proof. intros;pose proof(mc_prepend ge P _ _ target(skipseq_unique ge f a k e m)ltac:(exact I)H H0)as ALL;eexists;split;[exact ALL|left;reflexivity]. Qed.

Lemma atomic_mc_prefix:forall ge f e k a m v mf P target,atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->atomic_math_guarded ge e m a->MCP ge P target->P(ExprState f(Eval v(typeof a))k e mf)->exists Q,MCP ge Q target/\Q(ExprState f a k e m).
Proof. intros ge f e k a m v mf P target AT EV MG END EP.
 assert(AI:AtomicInv ge f k e(typeof a)v mf(ExprState f a k e m))by(exists a,m;split;[reflexivity|];split;[reflexivity|];split;[exact AT|];split;[exact EV|exact MG]).
 pose proof(mc_join ge _ P _ target(atomic_mc ge f k e(typeof a)v mf)END EP)as ALL;eexists;split;[exact ALL|left;exact AI]. Qed.
Lemma assign_then_mc:forall ge f e k a tail m v mf P target,atomic_expr a=true->atomic_eval ge e m a=Some(v,mf)->atomic_math_guarded ge e m a->MCP ge P target->P(State f tail k e mf)->exists Q,MCP ge Q target/\Q(State f(Ssequence(Sdo a)tail)k e m).
Proof. intros ge f e k a tail m v mf P target AT EV MG END EP.
 destruct(skipseq_mc_prefix ge f tail k e mf P target END EP)as[Q[CQ IQ]].
 destruct(do_mc_prefix ge f e(Kseq tail k)a m v mf Q target AT EV MG CQ IQ)as[R[CR IR]].
 eapply seq_mc_prefix;[exact CR|exact IR]. Qed.
Lemma return_mc:forall ge f e m v ty result mf,sem_cast v ty(fn_return f)m=Some result->Mem.free_list m(blocks_of_env ge e)=Some mf->exists P,MCP ge P(Returnstate result Kstop mf)/\P(State f(Sreturn(Some(Eval v ty)))Kstop e m).
Proof. intros ge f e m v ty result mf CAST FREE.
 assert(FIN:MCP ge(fun s=>s=Returnstate result Kstop mf)(Returnstate result Kstop mf)).
 { split;[split;intros;subst;try contradiction;left;reflexivity|intros s->;exact I]. }
 pose proof(mc_prepend ge _ _ _ _(return_value_unique ge f v ty Kstop e m result mf CAST FREE)ltac:(exact I)FIN eq_refl)as ONE.
 pose proof(mc_prepend ge _ _ _ _(return_start_unique ge f(Eval v ty)Kstop e m)ltac:(exact I)ONE(or_introl eq_refl))as ALL.
 eexists;split;[exact ALL|left;reflexivity]. Qed.
Lemma fabs_phase_guard:forall ge e caller k yes no fnid detid fnblock detblock x m s,
 BuiltinFabs.phase e caller k yes no fnid detid fnblock detblock x m s->G ge s.
Proof. intros ge e caller k yes no fnid detid fnblock detblock x m s PH.
 destruct PH as[[fs[ds EQ]]|[EQ|[EQ|EQ]]];subst s;try exact I.
 - destruct fs,ds;cbn[G BuiltinFabs.pre_state compare_abs BuiltinFabs.call_expr read_res fp_math_guarded fp_math_guarded_list];repeat split;intros v w V W;destruct v,w;exact I.
 - cbn[G BuiltinFabs.target compare_abs fp_math_guarded];repeat split;intros v w V W;destruct v,w;exact I. Qed.
Lemma fixed_compare_guard:forall ge e m x,fp_math_guarded ge e m(compare_abs(Eval(Vsingle x)tfloat)).
Proof. intros;cbn[compare_abs fp_math_guarded];repeat split;intros v w V W;destruct v,w;exact I. Qed.
