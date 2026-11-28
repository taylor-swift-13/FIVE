From Stdlib Require Import List ZArith Lia Reals Lra FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits BitsCalls BitExpressions Selectors CallMemory Constrain FloatClass Roundoff Memory Locals Atomic CallAssign.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDSupport Require Import Body Chain.
From Flocq.IEEE754 Require Import Binary.
From FivePIDRecheckSupport Require Import MathGuards.
From FivePIDRecheck Require Import Spec.
From FivePIDRecheckAttempt001 Require Import Tracked TrackedControl TrackedBody.
Local Transparent Float32.neg.
Lemma finite_neg_inv:forall x,finite32(Float32.neg x)->finite32 x.
Proof. intros x H;unfold finite32,Float32.neg in H;rewrite is_finite_Bopp in H;exact H. Qed.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque Execution.ge.
Local Transparent Float32.of_bits Float32.of_int Float32.zero Float32.cmp.
Theorem pid_body_source_total:forall original e m bp bm byaw bo bd b p y initial,
 Domain initial y->Live original e m bp bm byaw bo bd b p y initial None None->
 Tracked.total Execution.ge(StrongPost original b p initial y)(State Source.f_pidUpdate(fn_body Source.f_pidUpdate)Kstop e m).
Proof.
 intros original e m bp bm byaw bo bd b p y initial DOMAIN START.
 pose proof(domain_numerical initial y DOMAIN)as NUM.
 destruct DOMAIN as[DES[PRE[INT[GAINS[LI[LU[DT[FINITE MEAS]]]]]]]].
 destruct NUM as[NE ND NDER NST NRAW NI NP NOD NOI NFF NSP NSPDI NSPDII NALL NOUT].
 pose proof(finite_neg_inv _ (proj1 ND))as MEASURE_DIFFERENCE_FINITE.
 cbv[error derivative delta integral_step integral_raw integral outP outD outI outFF sumP sumPD sumPDI sumPDIF output]in NE,ND,NDER,NST,NRAW,NI,NP,NOD,NOI,NFF,NSP,NSPDI,NSPDII,NALL,NOUT.
 rewrite ?LI,?LU,?DT in NE,ND,NDER,NST,NRAW,NI,NP,NOD,NOI,NFF,NSP,NSPDI,NSPDII,NALL,NOUT.
 pose proof(proj1 NDER)as DERIV_FINITE.
 pose proof(proj1 NRAW)as RAW_FINITE.
 rewrite ?LI,?LU,?DT in DERIV_FINITE,RAW_FINITE.
 repeat match goal with H:Bounded _ _|-_=>let F:=fresh "FINITE_VALUE"in let B:=fresh "VALUE_BOUND"in destruct H as[F B];cbv[error derivative delta integral_step integral_raw integral outP outD outI outFF sumP sumPD sumPDI sumPDIF output]in F;rewrite ?LI,?LU,?DT in F end.
 let rec finite:=cbv[put Nat.eq_dec nat_rec nat_rect];rewrite ?LI,?LU,?DT;first[assumption|exact li_finite|exact lu_finite|exact h_finite|exact zero_finite|apply neg_finite;finite]in
 let field_index a:=lazymatch a with
 |Efield _ Source._desired _=>constr:(0%nat)|Efield _ Source._error _=>constr:(1%nat)
 |Efield _ Source._prevMeasured _=>constr:(2%nat)|Efield _ Source._integ _=>constr:(3%nat)|Efield _ Source._deriv _=>constr:(4%nat)
 |Efield _ Source._kp _=>constr:(5%nat)|Efield _ Source._ki _=>constr:(6%nat)|Efield _ Source._kd _=>constr:(7%nat)|Efield _ Source._kff _=>constr:(8%nat)
 |Efield _ Source._outP _=>constr:(9%nat)|Efield _ Source._outI _=>constr:(10%nat)|Efield _ Source._outD _=>constr:(11%nat)|Efield _ Source._outFF _=>constr:(12%nat)
 |Efield _ Source._iLimit _=>constr:(13%nat)|Efield _ Source._outputLimit _=>constr:(14%nat)|Efield _ Source._dt _=>constr:(15%nat)end in
 let select_target id:=lazymatch id with Source._output=>constr:(OutputTarget)|Source._delta=>constr:(DeltaTarget)end in
 let binary :=first[apply float_add|apply float_sub|apply float_mul|apply float_div]in
 let rec evaluate C:=first[reflexivity|
 lazymatch type of C with Live ?orig ?env ?mm ?pp ?me ?yaw ?outb ?db ?objb ?pos ?yy ?ss ?ov ?dv=>
 lazymatch goal with|-PureDenotation.pure_rval _ _ _ ?a=Some(Vsingle _)=>
 lazymatch a with
 |Eval _ _=>reflexivity
 |Ebinop _ _ _ _=>eapply pure_float_binop;[reflexivity|reflexivity|evaluate C|evaluate C|binary]
 |Eunop Oneg _ _=>eapply pure_float_neg;[reflexivity|evaluate C]
 |Evalof(Evar Source._measured _) _=>eapply local_float_value with(bb:=me);[exact(local_measured _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(local_measured_load _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))]
 |Evalof(Evar Source._output _) _=>eapply local_float_value with(bb:=outb);[exact(local_output _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]
 |Evalof(Evar Source._delta _) _=>eapply local_float_value with(bb:=db);[exact(local_delta _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))|exact(live_delta _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]
 |Evalof ?lhs _=>let j:=field_index lhs in
 let V:=fresh "READ"in pose proof(field_read_value env mm pp objb pos ss j
 (local_pid _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))
 (local_pid_load _ _ _ _ _ _ _ _ _ _ _(live_locals _ _ _ _ _ _ _ _ _ _ _ _ _ _ C))
 (live_object _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)ltac:(lia))as V;
 cbv[put Nat.eq_dec nat_rec nat_rect]in V;rewrite ?LI,?LU,?DT in V;exact V
 end end end] in
 let rec check_math C:=first[TrackedControl.trivial_math|
 lazymatch goal with
 | |- _/\_=>split;[check_math C|check_math C]
 | |-forall vl vr:val,PureDenotation.pure_rval Execution.ge ?env ?mm ?a=Some vl->PureDenotation.pure_rval Execution.ge ?env ?mm ?b=Some vr->fp_binary_math_guard ?op vl vr=>
 let L:=fresh "LEFT_READ"in let R:=fresh "RIGHT_READ"in
 eassert(PureDenotation.pure_rval Execution.ge env mm a=Some(Vsingle _))as L by(evaluate C);
 eassert(PureDenotation.pure_rval Execution.ge env mm b=Some(Vsingle _))as R by(evaluate C);
 let vl:=fresh "vl"in let vr:=fresh "vr"in let EL:=fresh "LEFT_EQ"in let ER:=fresh "RIGHT_EQ"in intros vl vr EL ER;
 rewrite L in EL;rewrite R in ER;inversion EL;inversion ER;subst;cbn[fp_binary_math_guard];first[finite|split;[finite|rewrite h_real;lra]]
 | |-fp_binary_math_guard _ _ _=>cbn[fp_binary_math_guard];first[finite|split;[finite|rewrite h_real;lra]]
 | |-fp_math_guarded Execution.ge ?env ?mm(Eunop Oneg ?a _)=>
 cbn[fp_math_guarded];split;[check_math C|];let V:=fresh "READ"in eassert(PureDenotation.pure_rval Execution.ge env mm a=Some(Vsingle _))as V by(evaluate C);
 let z:=fresh "z"in let EQ:=fresh "READ_EQ"in intros z EQ;rewrite V in EQ;inversion EQ;subst;cbn[fp_unary_math_guard];finite
 | |-fp_math_guarded Execution.ge ?env ?mm(Ebinop ?op ?a ?b _)=>
 cbn[fp_math_guarded];split;[check_math C|];split;[check_math C|];let L:=fresh "LEFT_READ"in let R:=fresh "RIGHT_READ"in
 eassert(PureDenotation.pure_rval Execution.ge env mm a=Some(Vsingle _))as L by(evaluate C);
 eassert(PureDenotation.pure_rval Execution.ge env mm b=Some(Vsingle _))as R by(evaluate C);
 let vl:=fresh "vl"in let vr:=fresh "vr"in let EL:=fresh "LEFT_EQ"in let ER:=fresh "RIGHT_EQ"in intros vl vr EL ER;
 rewrite L in EL;rewrite R in ER;inversion EL;inversion ER;subst;cbn[fp_binary_math_guard];first[finite|split;[finite|rewrite h_real;lra]]
 end]in
 let rec run C:=
 lazymatch goal with|-Tracked.total ?ge ?Q(State ?f ?st ?k ?env ?mm)=>
 let code:=eval cbv[Source.f_pidUpdate fn_body pid_head pid_tail tail_at]in st in change(Tracked.total ge Q(State f code k env mm))end;
 lazymatch goal with
 | |-Tracked.total _ _ (State _ (Ssequence _ _) _ _ _)=>eapply TrackedControl.sequence_total;[typeclasses eauto|run C]
 | |-Tracked.total _ _ (State _ Sskip(Kseq _ _) _ _)=>apply TrackedControl.skip_sequence_total;run C
 | |-Tracked.total _ _ (State _ (Sifthenelse ?cond _ _) _ _ _)=>
 lazymatch cond with
 |Evalof(Evar Source._isYawAngle _) _=>eapply TrackedBody.yaw_false_total;[typeclasses eauto|exact C|run C]
 |Evalof(Efield _ Source._enableDFilter _) _=>eapply TrackedBody.enable_false_total;[typeclasses eauto|exact C|run C]
 |Ebinop Ogt _ _ _=>eapply TrackedBody.field_nan_false_total;[typeclasses eauto|exact C|cbn[put];finite|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Ebinop One(Evalof(Efield _ Source._iLimit _)_) _ _=>eapply TrackedBody.limit_true_total with(j:=13%nat)(L:=li);[typeclasses eauto|exact C|lia|cbn[put];exact LI|apply li_guard_value|run C]
 |Ebinop One(Evalof(Efield _ Source._outputLimit _)_) _ _=>eapply TrackedBody.limit_true_total with(j:=14%nat)(L:=lu);[typeclasses eauto|exact C|lia|cbn[put];exact LU|apply lu_guard_value|run C]end
 | |-Tracked.total _ _ (State _ (Sdo(Eassign ?lhs(Ecall _ _ _) _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply TrackedBody.object_call_total with(j:=index);[typeclasses eauto|exact C|lia|vm_compute;auto 20|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|evaluate C|evaluate C|evaluate C|finite|finite|finite|check_math C|check_math C|check_math C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;rewrite ?constrained_li,?constrained_lu in NEW by finite;run NEW]
 |Evar ?id _=>let local_kind:=select_target id in eapply TrackedBody.local_call_total with(target:=local_kind);[typeclasses eauto|exact C|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|evaluate C|evaluate C|evaluate C|finite|finite|finite|check_math C|check_math C|check_math C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;rewrite ?constrained_li,?constrained_lu in NEW by finite;run NEW]end
 | |-Tracked.total _ _ (State _ (Sdo(Eassign ?lhs _ _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply TrackedBody.object_assignment_total with(j:=index);[typeclasses eauto|exact C|lia|vm_compute;auto 20|reflexivity|reflexivity|evaluate C|check_math C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Evar ?id _=>let local_kind:=select_target id in eapply TrackedBody.local_assignment_total with(target:=local_kind);[typeclasses eauto|exact C|reflexivity|reflexivity|evaluate C|check_math C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]end
 | |-Tracked.total _ _ (State _ (Sdo(Eassignop _ ?lhs _ _ _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply TrackedBody.object_assignop_total with(j:=index);[typeclasses eauto|exact C|lia|vm_compute;auto 20|reflexivity|reflexivity|evaluate C|check_math C|binary|check_math C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Evar ?id _=>let local_kind:=select_target id in eapply TrackedBody.local_assignop_total with(target:=local_kind);[typeclasses eauto|exact C|
 first[exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)|exact(live_delta _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]|reflexivity|reflexivity|evaluate C|check_math C|binary|check_math C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]end
 | |-Tracked.total _ _ (State _ (Sreturn _) Kstop _ _)=>
 eapply TrackedBody.live_return_total;[typeclasses eauto|exact C|];let mf:=fresh "m"in let MEM:=fresh "MEM"in let FRAME:=fresh "FRAME"in let VALID:=fresh "VALID"in intros mf MEM FRAME VALID;
 apply Tracked.final;unfold StrongPost;split;[
 cbv[output outP outD outI outFF integral error derivative];rewrite ?LI,?LU,?DT;reflexivity|split;[|split;assumption]];
 lazymatch type of C with Live _ _ _ _ _ _ _ _ _ _ _ ?ss _ _=>
 assert(SNAPSHOT:ss=updated initial y)by(apply functional_extensionality;let j:=fresh "j"in intro j;
 do 13(destruct j as[|j];[cbv[updated put Nat.eq_dec nat_rec nat_rect error derivative integral outP outD outI outFF];rewrite ?LI,?LU,?DT;reflexivity|]);cbv[updated put Nat.eq_dec nat_rec nat_rect];reflexivity);
 rewrite <-SNAPSHOT;exact MEM end
 end in
 run START.
Qed.
Print Assumptions pid_body_source_total.

Theorem pid_call_source_total:forall b p s y m,
 PidMemory m b p s->Domain s y->Tracked.total Execution.ge(StrongPost m b p s y)
 (Execution.entry[Vptr b p;Vsingle y;Vint Int.zero]m).
Proof.
 intros b p s y m MEM DOMAIN.
 destruct(pid_locals_allocate m b p y)as[e[ma[mb[bp[bm[byaw[bo[bd[ALLOC[BIND[LOC FRAME]]]]]]]]]]].
 assert(LIVE:Live m e mb bp bm byaw bo bd b p y s None None).
 { constructor.
   - exact LOC.
   - eapply pid_after_old;eauto.
   - intros bb z VB OUT;exact(old_bytes _ _ FRAME bb z 1 VB).
   - intros bb VB;exact(old_valid _ _ FRAME bb VB).
   - exact(pid_valid _ _ _ _ MEM).
   - exact I.
   - exact I. }
 unfold Execution.entry;eapply TrackedControl.internal_function_total with(e:=e)(m1:=ma)(m2:=mb).
 - cbn[Source.f_pidUpdate fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - change(Cexec.do_alloc_variables Execution.ge empty_env m local_vars=(e,ma));exact ALLOC.
 - change(Cexec.sem_bind_parameters Execution.ge Control.quiet e ma local_params[Vptr b p;Vsingle y;Vint Int.zero]=Some mb);exact BIND.
 - eapply pid_body_source_total;[exact DOMAIN|exact LIVE].
Qed.
Theorem runtime_source_control:Spec.RuntimeSourceControl.
Proof.
 intros args m[b[p[s[y[ARGS[MEM DOM]]]]]];subst args;intros t st PATH.
 eapply Tracked.every_prefix;[eapply pid_call_source_total;eauto|exact PATH].
Qed.
Print Assumptions runtime_source_control.
