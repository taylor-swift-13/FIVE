From Stdlib Require Import List ZArith Lia Reals Lra FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits BitsCalls BitExpressions Selectors CallMemory Constrain FloatClass Roundoff Memory Locals Atomic CallAssign.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDSupport Require Import Body.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque Execution.ge.
Local Transparent Float32.of_bits Float32.of_int Float32.zero Float32.cmp.
Definition StrongPost(original:mem)(b:block)(p:ptrofs)(s:Snapshot)(y:float32)(v:val)(mf:mem):Prop:=
 v=Vsingle(output s y)/\PidMemory mf b p(updated s y)/\Frame original mf b p dirty/\
 (forall bb,Mem.valid_block original bb->Mem.valid_block mf bb).
Theorem pid_body_total:forall original e m bp bm byaw bo bd b p y initial,
 Domain initial y->Live original e m bp bm byaw bo bd b p y initial None None->
 Total.total Execution.ge(StrongPost original b p initial y)(State Source.f_pidUpdate(fn_body Source.f_pidUpdate)Kstop e m).
Proof.
 intros original e m bp bm byaw bo bd b p y initial DOMAIN START.
 pose proof(domain_numerical initial y DOMAIN)as NUM.
 destruct DOMAIN as[DES[PRE[INT[GAINS[LI[LU[DT[FINITE MEAS]]]]]]]].
 destruct NUM as[NE ND NDER NST NRAW NI NP NOD NOI NFF NSP NSPDI NSPDII NALL NOUT].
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
 let rec run C:=
 lazymatch goal with|-Total.total ?ge ?Q(State ?f ?st ?k ?env ?mm)=>
 let code:=eval cbv[Source.f_pidUpdate fn_body pid_head pid_tail tail_at]in st in change(Total.total ge Q(State f code k env mm))end;
 lazymatch goal with
 | |-Total.total _ _ (State _ (Ssequence _ _) _ _ _)=>apply Control.sequence_total;run C
 | |-Total.total _ _ (State _ Sskip(Kseq _ _) _ _)=>apply Control.skip_sequence_total;run C
 | |-Total.total _ _ (State _ (Sifthenelse ?cond _ _) _ _ _)=>
 lazymatch cond with
 |Evalof(Evar Source._isYawAngle _) _=>eapply yaw_false_total;[exact C|run C]
 |Evalof(Efield _ Source._enableDFilter _) _=>eapply enable_false_total;[exact C|run C]
 |Ebinop Ogt _ _ _=>eapply field_nan_false_total;[exact C|cbn[put];finite|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Ebinop One(Evalof(Efield _ Source._iLimit _)_) _ _=>eapply limit_true_total with(j:=13%nat)(L:=li);[exact C|lia|cbn[put];exact LI|apply li_guard_value|run C]
 |Ebinop One(Evalof(Efield _ Source._outputLimit _)_) _ _=>eapply limit_true_total with(j:=14%nat)(L:=lu);[exact C|lia|cbn[put];exact LU|apply lu_guard_value|run C]end
 | |-Total.total _ _ (State _ (Sdo(Eassign ?lhs(Ecall _ _ _) _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply object_call_total with(j:=index);[exact C|lia|vm_compute;auto 20|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|evaluate C|evaluate C|evaluate C|finite|finite|finite|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;rewrite ?constrained_li,?constrained_lu in NEW by finite;run NEW]
 |Evar ?id _=>let local_kind:=select_target id in eapply local_call_total with(target:=local_kind);[exact C|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|reflexivity|evaluate C|evaluate C|evaluate C|finite|finite|finite|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;rewrite ?constrained_li,?constrained_lu in NEW by finite;run NEW]end
 | |-Total.total _ _ (State _ (Sdo(Eassign ?lhs _ _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply object_assignment_total with(j:=index);[exact C|lia|vm_compute;auto 20|reflexivity|reflexivity|evaluate C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Evar ?id _=>let local_kind:=select_target id in eapply local_assignment_total with(target:=local_kind);[exact C|reflexivity|reflexivity|evaluate C|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]end
 | |-Total.total _ _ (State _ (Sdo(Eassignop _ ?lhs _ _ _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply object_assignop_total with(j:=index);[exact C|lia|vm_compute;auto 20|reflexivity|reflexivity|evaluate C|binary|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Evar ?id _=>let local_kind:=select_target id in eapply local_assignop_total with(target:=local_kind);[exact C|
 first[exact(live_output _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)|exact(live_delta _ _ _ _ _ _ _ _ _ _ _ _ _ _ C)]|reflexivity|reflexivity|evaluate C|binary|
 let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]end
 | |-Total.total _ _ (State _ (Sreturn _) Kstop _ _)=>
 eapply live_return_total;[exact C|];let mf:=fresh "m"in let MEM:=fresh "MEM"in let FRAME:=fresh "FRAME"in let VALID:=fresh "VALID"in intros mf MEM FRAME VALID;
 apply Total.total_final;unfold StrongPost;split;[
 cbv[output outP outD outI outFF integral error derivative];rewrite ?LI,?LU,?DT;reflexivity|split;[|split;assumption]];
 lazymatch type of C with Live _ _ _ _ _ _ _ _ _ _ _ ?ss _ _=>
 assert(SNAPSHOT:ss=updated initial y)by(apply functional_extensionality;let j:=fresh "j"in intro j;
 do 13(destruct j as[|j];[cbv[updated put Nat.eq_dec nat_rec nat_rect error derivative integral outP outD outI outFF];rewrite ?LI,?LU,?DT;reflexivity|]);cbv[updated put Nat.eq_dec nat_rec nat_rect];reflexivity);
 rewrite <-SNAPSHOT;exact MEM end
 end in
 run START.
Qed.
Print Assumptions pid_body_total.

Theorem pid_call_total:forall b p s y m,
 PidMemory m b p s->Domain s y->Total.total Execution.ge(StrongPost m b p s y)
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
 unfold Execution.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=mb).
 - cbn[Source.f_pidUpdate fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - change(Cexec.do_alloc_variables Execution.ge empty_env m local_vars=(e,ma));exact ALLOC.
 - change(Cexec.sem_bind_parameters Execution.ge Control.quiet e ma local_params[Vptr b p;Vsingle y;Vint Int.zero]=Some mb);exact BIND.
 - eapply pid_body_total;[exact DOMAIN|exact LIVE].
Qed.
Theorem total_return_exists:forall ge Q s,Total.total ge Q s->exists v mf t,
 star Csem.step ge s t(Returnstate v Kstop mf)/\Q v mf.
Proof.
 intros ge Q s TOTAL;induction TOTAL as[v m POST|s EXISTS NEXT IH].
 - exists v,m,E0;split;[constructor|exact POST].
 - destruct EXISTS as[t[mid STEP]];destruct(IH t mid STEP)as[v[mf[tr[PATH POST]]]].
   exists v,mf,(t++tr);split;[eapply star_step;[exact STEP|exact PATH|reflexivity]|exact POST].
Qed.
Print Assumptions pid_call_total.
Print Assumptions total_return_exists.
