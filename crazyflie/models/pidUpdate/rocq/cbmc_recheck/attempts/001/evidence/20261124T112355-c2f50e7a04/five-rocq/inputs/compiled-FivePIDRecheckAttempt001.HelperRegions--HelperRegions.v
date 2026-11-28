From Stdlib Require Import List Bool Arith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csem Smallstep.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDTerminationSupport Require Import TargetTermination.
Require FivePIDTermination.Proof.
From PprzTrigRelationSupport Require Import Total.
From FivePIDRecheck Require Import Spec.
From FivePIDRecheckAttempt001 Require Import Tracked.
Import ListNotations.
Local Open Scope nat_scope.
Module C:=FivePIDTermination.Proof.
Module T:=TargetTermination.
Local Transparent C.ge.
Definition bc(b:block):nat:=
 if Pos.eqb b(C.symbol_block Source.___FLOAT_BITS)then 100 else
 if Pos.eqb b(C.symbol_block Source._fminf)then 1000 else
 if Pos.eqb b(C.symbol_block Source._fmaxf)then 1000 else 5000.
Definition sc(id:ident):nat:=match Genv.find_symbol(Genv.globalenv C.ast_prog)id with Some b=>bc b|None=>0 end.
Lemma cost_binding:forall id b,Genv.find_symbol Execution.ge id=Some b->sc id=bc b.
Proof. intros id b FIND;unfold sc;change(Genv.find_symbol C.ge id=Some b)in FIND;rewrite C.ge_base in FIND;rewrite FIND;reflexivity. Qed.
Definition rank:=T.state_rank bc sc.
Definition source:=T.source_state bc sc C.allowed.
Fixpoint clean_cont(k:cont):Prop:=match k with
 Kstop=>True|Kcall f _ _ _ rest=>In f helper_functions/\clean_cont rest|
 Kdo rest|Kseq _ rest|Kifthenelse _ _ rest|Kwhile1 _ _ rest|Kwhile2 _ _ rest|
 Kdowhile1 _ _ rest|Kdowhile2 _ _ rest|Kfor2 _ _ _ rest|Kfor3 _ _ _ rest|Kfor4 _ _ _ rest|
 Kswitch1 _ rest|Kswitch2 rest|Kreturn rest=>clean_cont rest end.
Definition clean(s:Csem.state):Prop:=match s with
 State f _ k _ _|ExprState f _ k _ _=>In f helper_functions/\clean_cont k|
 Callstate(Internal f)_ k _=>In f helper_functions/\clean_cont k|
 Callstate(External _ _ _ _)_ _ _=>False|Returnstate _ k _=>clean_cont k|Stuckstate=>True end.
Lemma helper_not_pid:forall f,In f helper_functions->f<>Source.f_pidUpdate.
Proof. intros f H;destruct H as[<-|[<-|[<-|[<-|[]]]]];discriminate. Qed.
Lemma helper_control:forall ge Q s,Total.total ge Q s->clean s->SourceControl s.
Proof.
 intros ge Q s TOTAL CL;destruct s as[f st k e m|f a k e m|fd args k m|v k m|];cbn[clean SourceControl]in *.
 - right;exact(proj1 CL).
 - split;[right;exact(proj1 CL)|intros EQ;subst f;exfalso;eapply helper_not_pid;[exact(proj1 CL)|reflexivity]].
 - destruct fd;[right;exact(proj1 CL)|contradiction].
 - exact I.
 - destruct(Total.total_progress _ _ _ TOTAL)as[[v[m EQ]]|[t[n STEP]]];[discriminate|destruct STEP as[ES|SS];inversion ES||inversion SS].
Qed.

Lemma small_call:forall v fd,Genv.find_funct Execution.ge v=Some fd->T.pointer_cost bc v<5000->
 (exists f,fd=Internal f /\In f helper_functions) /\
 T.activation_rank bc sc fd+2<1+T.pointer_cost bc v.
Proof.
 intros v fd FIND SMALL;change(Genv.find_funct C.ge v=Some fd)in FIND;rewrite C.ge_base in FIND.
 destruct v as[|iv|lv|dv|fv|b off];cbn[T.pointer_cost]in SMALL;cbn[Genv.find_funct]in FIND;try discriminate.
 cbn[Genv.find_funct]in FIND;destruct(Ptrofs.eq_dec off Ptrofs.zero);try discriminate;subst off.
 unfold bc in SMALL.
 destruct(Pos.eqb b(C.symbol_block Source.___FLOAT_BITS))eqn:BITS.
 - apply Pos.eqb_eq in BITS;subst b.
   assert(FD:fd=Internal Source.f___FLOAT_BITS)by(vm_compute in FIND;inversion FIND;reflexivity);subst fd.
   split;[exists Source.f___FLOAT_BITS;split;[reflexivity|left;reflexivity]|vm_compute;lia].
 - destruct(Pos.eqb b(C.symbol_block Source._fminf))eqn:MIN.
   + apply Pos.eqb_eq in MIN;subst b.
     assert(FD:fd=Internal Source.f_fminf)by(vm_compute in FIND;inversion FIND;reflexivity);subst fd.
     split;[exists Source.f_fminf;split;[reflexivity|right;left;reflexivity]|vm_compute;lia].
   + destruct(Pos.eqb b(C.symbol_block Source._fmaxf))eqn:MAX;[|lia].
     apply Pos.eqb_eq in MAX;subst b.
     assert(FD:fd=Internal Source.f_fmaxf)by(vm_compute in FIND;inversion FIND;reflexivity);subst fd.
     split;[exists Source.f_fmaxf;split;[reflexivity|right;right;left;reflexivity]|vm_compute;lia].
Qed.
Lemma source_step:forall s t n,source s->Csem.step Execution.ge s t n->source n.
Proof.
 intros s t n S STEP;unfold source in *.
 eapply T.source_step;[exact cost_binding| | | |exact S|exact STEP].
 - change(forall v fd,Genv.find_funct C.ge v=Some fd->C.allowed fd);exact C.allowed_call.
 - exact C.internal_body.
 - change(forall f,C.allowed(Internal f)->forall m e mf,alloc_variables C.ge empty_env m(fn_params f++fn_vars f)e mf->T.env_no_functions e);exact C.internal_env.
Qed.

Lemma estep_rank:forall s t n,source s->rank s<5000->estep Execution.ge s t n->rank n<rank s.
Proof.
 intros s t n INV SMALL STEP;unfold source in INV;unfold rank in *.
 inversion STEP;subst;cbn[T.source_state]in INV;repeat match goal with H:_/\_|-_=>destruct H end;cbn[T.state_rank]in SMALL|-*.
 - assert(DEC:T.expression_rank bc sc(C a')<T.expression_rank bc sc(C a)).
   { eapply T.context_rank_decreases;[eassumption|eassumption|eapply T.lred_designators;[exact cost_binding|eassumption|eassumption]|eapply T.lred_rank_decreases;eassumption]. }lia.
 - assert(DEC:T.expression_rank bc sc(C a')<T.expression_rank bc sc(C a)).
   { eapply T.context_rank_decreases;[eassumption|eassumption|eapply T.rred_designators;eassumption|eapply T.rred_rank_decreases;eassumption]. }lia.
 - inversion H;subst.
   pose proof(proj1(T.call_context_additive_mut bc sc) _ _ _ H0 _ _ _ ltac:(eassumption)Vundef)as ADD.
   match goal with CA:cast_arguments _ _ _ _|-_=>pose proof(T.cast_arguments_rank bc sc _ _ _ _ CA)as AR end.
   cbn[T.expression_rank T.function_cost]in ADD;rewrite ?AR in ADD.
   match goal with FF:Genv.find_funct _ ?vf=Some ?fd|-_=>
   pose proof(proj2(small_call vf fd FF ltac:(lia)))as BUD end.
   cbn[T.continuation_rank];lia.
 - lia.
Qed.
Lemma step_rank:forall s t n,source s->rank s<5000->Csem.step Execution.ge s t n->rank n<rank s.
Proof.
 intros s t n INV SMALL[ES|SS];[eapply estep_rank;eauto|].
 unfold rank,source in *;eapply T.sstep_rank_decreases;eauto.
Qed.

Lemma clean_call_cont:forall k,clean_cont k->clean_cont(call_cont k).
Proof. induction k;cbn[clean_cont call_cont];intuition. Qed.
Lemma clean_estep:forall s t n,source s->rank s<5000->clean s->estep Execution.ge s t n->clean n.
Proof.
 intros s t n INV SMALL CL STEP;unfold source in INV;unfold rank in SMALL.
 inversion STEP;subst;cbn[clean clean_cont]in CL|-*;try exact CL;try exact I.
 cbn[T.source_state]in INV;repeat match goal with H:_/\_|-_=>destruct H end.
 cbn[T.state_rank]in SMALL;inversion H;subst.
 pose proof(proj1(T.call_context_additive_mut bc sc) _ _ _ H0 _ _ _ ltac:(eassumption)Vundef)as ADD.
 cbn[T.expression_rank T.function_cost]in ADD.
 match goal with FF:Genv.find_funct _ ?vf=Some ?fd|-_=>
 destruct(small_call vf fd FF ltac:(lia))as[[called[FD GOOD]]BUD];subst fd end.
 cbn[clean clean_cont];split;[exact GOOD|];split;assumption.
Qed.
Lemma clean_sstep:forall s t n,source s->clean s->sstep Execution.ge s t n->clean n.
Proof.
 intros s t n INV CL STEP;unfold source in INV;inversion STEP;subst;
 cbn[T.source_state T.core_stmt]in INV;cbn[clean clean_cont]in CL|-*;
 try tauto;try contradiction;try exact I;try(apply clean_call_cont;tauto).
 all:try(destruct b;cbn[clean];exact CL).
Qed.
Lemma clean_step:forall s t n,source s->rank s<5000->clean s->Csem.step Execution.ge s t n->clean n.
Proof. intros s t n SS SMALL CL[ES|STEP];[eapply clean_estep;eauto|eapply clean_sstep;eauto]. Qed.
Theorem decorate_helper:forall Q s,Total.total Execution.ge Q s->source s->rank s<5000->clean s->Tracked.total Execution.ge Q s.
Proof.
 intros Q s TOTAL;induction TOTAL as[v m POST|s EXISTS NEXT IH];intros SOURCE SMALL CLEAN.
 - apply Tracked.final;exact POST.
 - apply Tracked.next.
   + eapply helper_control;[apply Total.total_next;[exact EXISTS|exact NEXT]|exact CLEAN].
   + exact EXISTS.
   + intros t n STEP;apply(IH t n STEP).
     * eapply source_step;eauto.
     * pose proof(step_rank s t n SOURCE SMALL STEP);lia.
     * eapply clean_step;eauto.
Qed.
Theorem helper_entry:forall f,In f helper_functions->forall args m,
 source(Callstate(Internal f)args Kstop m)/\rank(Callstate(Internal f)args Kstop m)<5000/\clean(Callstate(Internal f)args Kstop m).
Proof.
 intros f GOOD args m;split.
 - unfold source;cbn[T.source_state];split;[|constructor].
   destruct GOOD as[<-|[<-|[<-|[<-|[]]]]];
   first[solve[exists Source.___FLOAT_BITS;cbn[C.allowed Source.global_definitions In];repeat first[left;reflexivity|right]]|solve[exists Source._fminf;cbn[C.allowed Source.global_definitions In];repeat first[left;reflexivity|right]]|solve[exists Source._fmaxf;cbn[C.allowed Source.global_definitions In];repeat first[left;reflexivity|right]]|solve[exists Source._constrain;cbn[C.allowed Source.global_definitions In];repeat first[left;reflexivity|right]]].
 - split.
   + destruct GOOD as[<-|[<-|[<-|[<-|[]]]]];vm_compute;lia.
   + exact(conj GOOD I).
Qed.
Print Assumptions decorate_helper.
