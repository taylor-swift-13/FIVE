From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From FiveGuidanceAllOrder Require Import PureDenotation CallfreeExecution.
From FiveGuidanceEntry Require Import StackCleanup FunctionAllocation.
From FiveLowpassSupport Require Import Straightline.
From FivePIDSupport Require Import Contract Bits CallMemory.
From FivePIDResetSupport Require Import Contract Memory Locals Body.
Import ListNotations.
Local Open Scope Z_scope.
Theorem call_evaluator:forall m b p x,ResetMemory m b p->exists mf,
 state_eval RE.ge(RE.entry[Vptr b p;Vsingle x]m)=Some(Vundef,mf)/\Post m b p x Vundef mf/\SourceWrites m b p x mf.
Proof. intros m b p x M;destruct(locals_allocate m b p x)as[e[ma[mb[bp[bx[AL[BIND[L FRAME]]]]]]]].
 assert(MB:ResetMemory mb b p)by(eapply reset_after_old;eauto).
 assert(VB:Mem.valid_block m b)by(eapply reset_valid;eauto).
 destruct(body_evaluates m e mb bp bx b p x MB L VB)as[m1[m2[m3[m4[S1[S2[S3[S4[BODY[PB L4]]]]]]]]]].
 destruct(free_environment RE.ge e m4(local_sep _ _ _ _ _ _ _ _ L4))as[mf[FM REST]].
 { exact(local_free _ _ _ _ _ _ _ _ L4). }
 assert(OUT:forall bb,Mem.valid_block m bb->forall id ty,e!id=Some(bb,ty)->False).
 { intros bb V id ty LOOK;eapply local_fresh;[exact L4|exact V|exact LOOK]. }
 assert(ACCESS:forall ch bb z perm,Mem.valid_access m ch bb z perm->Mem.valid_access mf ch bb z perm).
 { intros ch bb z perm VA;apply(proj2 REST ch bb z perm).
 - apply OUT;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[exact VA|constructor].
 - apply(post_access _ _ _ _ _ _ PB);eapply old_access;[exact FRAME|exact VA]. }
 assert(POST:Post m b p x Vundef mf).
 { constructor.
 - reflexivity.
 - constructor;[exact(reset_offset _ _ _ M)| |exact(reset_align _ _ _ M)].
   intros z RG;assert(VA:Mem.valid_access m Mint8unsigned b z Writable).
   { split;[intros q Q;apply(reset_range _ _ _ M);cbn[size_chunk]in Q;lia|change(1|z);exists z;lia]. }
   apply(proj1(ACCESS Mint8unsigned b z Writable VA));cbn[size_chunk];lia.
 - intros j J;rewrite(proj1 REST Mfloat32 b(base p+float_offset j)(OUT b VB));exact(post_fields _ _ _ _ _ _ PB j J).
 - intros j J;erewrite free_environment_bytes_frame by(exact FM||exact(OUT b VB));exact(post_field_bytes _ _ _ _ _ _ PB j J).
 - intros bb z V X;erewrite free_environment_bytes_frame by(exact FM||exact(OUT bb V));
   rewrite(post_frame _ _ _ _ _ _ PB bb z(old_valid _ _ FRAME bb V)X);exact(old_bytes _ _ FRAME bb z 1 V).
 - intros ch bb z V X;rewrite(proj1 REST ch bb z(OUT bb V));
   rewrite(post_load_frame _ _ _ _ _ _ PB ch bb z(old_valid _ _ FRAME bb V)X);exact(old_load _ _ FRAME ch bb z V).
 - intros bb V;apply(free_list_valid _ _ _ FM);apply(post_valid _ _ _ _ _ _ PB);exact(old_valid _ _ FRAME bb V).
 - exact ACCESS. }
 exists mf;split.
 - change(match Cexec.do_alloc_variables RE.ge empty_env m vars with(e1,m0)=>
 match Cexec.sem_bind_parameters RE.ge PureDenotation.quiet_world e1 m0 vars[Vptr b p;Vsingle x]with
 |Some mi=>match stmt_eval RE.ge e1 tvoid(fn_body RS.f_pidReset)mi with
 |Some(out,ms)=>cont_eval RE.ge e1 tvoid Kstop out ms|None=>None end|None=>None end end=Some(Vundef,mf)).
   rewrite AL,BIND,BODY;cbn[cont_eval];rewrite FM;reflexivity.
 - split;[exact POST|unfold SourceWrites;exists e,ma,mb,m1,m2,m3,m4;repeat split;assumption].
Qed.
Lemma call_normal:forall b p x m,normal_state(RE.entry[Vptr b p;Vsingle x]m)=true.
Proof. intros;vm_compute;reflexivity. Qed.
Lemma call_names_valid:forall b p x m,call_names(RE.entry[Vptr b p;Vsingle x]m).
Proof. intros;change(list_norepet[RS._pid;RS._actual]);constructor.
 - simpl;intros[EQ|BAD];[vm_compute in EQ;discriminate|contradiction].
 - constructor;[simpl;tauto|constructor]. Qed.
Theorem reset_no_error:forall args m,Precondition args m->FiveShared.verification.Obligations.no_error RE.ge(RE.entry args m).
Proof. intros args m[b[p[x[ARGS M]]]];subst args;destruct(call_evaluator m b p x M)as[mf[EV REST]];
 eapply defined_evaluator_no_error;[apply call_normal|apply call_names_valid|exact EV]. Qed.
Theorem reset_call_summary:CallSummary.
Proof. intros b p x m M;destruct(call_evaluator m b p x M)as[mf[EV[POST PREFIX]]];exists mf;split;[|exact(conj POST PREFIX)].
 unfold Returns;eapply defined_evaluator_return_exists;[apply call_normal|apply call_names_valid|exact EV]. Qed.
Theorem reset_all_returns:EveryCallSummary.
Proof. intros b p x m M v mf[t PATH];destruct(call_evaluator m b p x M)as[expected[EV[POST PREFIX]]];
 destruct(defined_evaluator_exact_return RE.ge _ _ _ t v mf(call_normal b p x m)EV PATH)as[VALUE MEMORY];subst v mf;exact POST. Qed.
Theorem reset_nonvacuity:Nonvacuous.
Proof. intros m x;destruct(Mem.alloc m 0 96)as[ma b]eqn:AL;exists ma,b;split;[reflexivity|].
 assert(M:ResetMemory ma b Ptrofs.zero).
 { constructor.
 - change(0<=0/\0+96<=18446744073709551615);lia.
 - intros z Z;eapply Mem.perm_implies;[eapply Mem.perm_alloc_2;eauto|constructor].
 - change(4|0);exists 0;lia. }
 split;[exact M|exists b,Ptrofs.zero,x;auto]. Qed.
Print Assumptions reset_no_error.
Print Assumptions reset_call_summary.
Print Assumptions reset_all_returns.
Print Assumptions reset_nonvacuity.
