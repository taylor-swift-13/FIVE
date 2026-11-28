From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FivePIDSupport Require Import Contract Bits Memory.
From FiveLPSupport Require Import Contract Numerics.
From FivePIDFilteredSupport Require Import LPGeometry LPLocals LPBody LPChain.
From FivePIDRecheckSupport Require Import MathGuards.
From FivePIDFiltered Require Import Spec.
From FivePIDFilteredSupport Require Import Tracked LPControl LPTrBody Calls.
From FiveCrazyfliePID Require Import Source Execution.
Import ListNotations.
Local Open Scope Z_scope.
Local Opaque FiveCrazyfliePID.Execution.ge.
Local Arguments lc_p {original e m bp bx bd bo b p x} _.
Local Arguments lc_x {original e m bp bx bd bo b p x} _.
Local Arguments lc_d {original e m bp bx bd bo b p x} _.
Local Arguments lc_o {original e m bp bx bd bo b p x} _.
Local Arguments lc_load_p {original e m bp bx bd bo b p x} _.
Local Arguments lc_load_x {original e m bp bx bd bo b p x} _.
Fixpoint tail_at(n:nat)(st:statement):statement:=match n with O=>st|S k=>match st with Ssequence _ rest=>tail_at k rest|_=>st end end.
Definition lp_tail(n:nat):statement:=tail_at n(fn_body FiveCrazyfliePID.Source.f_lpf2pApply).
Theorem lp_body_source_total:forall original e m bp bx bd bo b p x initial,
 LPDomain initial x->LPLive original e m bp bx bd bo b p x initial None None->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge(LPStrongPost original b p initial x)(State FiveCrazyfliePID.Source.f_lpf2pApply(fn_body FiveCrazyfliePID.Source.f_lpf2pApply)Kstop e m).
Proof.
 intros original e m bp bx bd bo b p x initial DOMAIN START.
 pose proof(lp_numerical initial x DOMAIN)as NUM;pose proof(proj1(num_raw _ _ NUM))as RAW_FINITE.
 destruct NUM as[N1 N2 N3 N4 N5 N6 N7 N8 N9].
 repeat match goal with H:Bounded _ _|-_=>let F:=fresh "FINITE"in let B:=fresh "BOUND"in destruct H as[F B];cbv[m1 m2 first raw y0 y1 y2 partial lp_output]in F end.
 cbv[raw]in RAW_FINITE.
 let rec finite:=cbv[put Nat.eq_dec nat_rec nat_rect];first[assumption]in
 let field_index a:=lazymatch a with
 |Efield _ FiveCrazyfliePID.Source._a1 _=>constr:(0%nat)|Efield _ FiveCrazyfliePID.Source._a2 _=>constr:(1%nat)
 |Efield _ FiveCrazyfliePID.Source._b0 _=>constr:(2%nat)|Efield _ FiveCrazyfliePID.Source._b1 _=>constr:(3%nat)|Efield _ FiveCrazyfliePID.Source._b2 _=>constr:(4%nat)
 |Efield _ FiveCrazyfliePID.Source._delay_element_1 _=>constr:(5%nat)|Efield _ FiveCrazyfliePID.Source._delay_element_2 _=>constr:(6%nat)end in
 let rec evaluate C:=first[reflexivity|
 lazymatch type of C with LPLive ?orig ?env ?mm ?pp ?xb ?db ?ob ?obj ?pos ?xx ?ss ?dv ?ov=>
 lazymatch goal with|-PureDenotation.pure_rval _ _ _ ?a=Some(Vsingle _)=>
 lazymatch a with
 |Eval _ _=>reflexivity
 |Ebinop _ _ _ _=>eapply pure_float_binop;[reflexivity|reflexivity|evaluate C|evaluate C|reflexivity]
 |Evalof(Evar FiveCrazyfliePID.Source._sample _) _=>eapply local_float_value with(bb:=xb);[exact(lc_x(lv_locals C))|exact(lc_load_x(lv_locals C))]
 |Evalof(Evar FiveCrazyfliePID.Source._delay_element_0 _) _=>eapply local_float_value with(bb:=db);[exact(lc_d(lv_locals C))|exact(lv_d C)]
 |Evalof(Evar FiveCrazyfliePID.Source._output _) _=>eapply local_float_value with(bb:=ob);[exact(lc_o(lv_locals C))|exact(lv_o C)]
 |Evalof ?lhs _=>let j:=field_index lhs in
 let V:=fresh "READ"in pose proof(field_read_value env mm pp obj pos ss j(lc_p(lv_locals C))(lc_load_p(lv_locals C))(lv_object C)ltac:(lia))as V;
 cbv[put Nat.eq_dec nat_rec nat_rect]in V;exact V
 end end end]in
 let rec check_math C:=first[LPControl.trivial_math|
 lazymatch goal with
 | |- _/\_=>split;[check_math C|check_math C]
 | |-forall vl vr:val,PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge ?env ?mm ?a=Some vl->PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge ?env ?mm ?b=Some vr->fp_binary_math_guard ?op vl vr=>
 let L:=fresh "LEFT_READ"in let R:=fresh "RIGHT_READ"in
 eassert(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge env mm a=Some(Vsingle _))as L by(evaluate C);
 eassert(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge env mm b=Some(Vsingle _))as R by(evaluate C);
 let vl:=fresh "vl"in let vr:=fresh "vr"in let EL:=fresh "LEFT_EQ"in let ER:=fresh "RIGHT_EQ"in intros vl vr EL ER;
 rewrite L in EL;rewrite R in ER;inversion EL;inversion ER;subst;cbn[fp_binary_math_guard];finite
 | |-fp_binary_math_guard _ _ _=>cbn[fp_binary_math_guard];finite
 | |-fp_math_guarded FiveCrazyfliePID.Execution.ge ?env ?mm(Eunop Oneg ?a _)=>
 cbn[fp_math_guarded];split;[check_math C|];let V:=fresh "READ"in eassert(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge env mm a=Some(Vsingle _))as V by(evaluate C);
 let z:=fresh "z"in let EQ:=fresh "READ_EQ"in intros z EQ;rewrite V in EQ;inversion EQ;subst;cbn[fp_unary_math_guard];finite
 | |-fp_math_guarded FiveCrazyfliePID.Execution.ge ?env ?mm(Ebinop ?op ?a ?b _)=>
 cbn[fp_math_guarded];split;[check_math C|];split;[check_math C|];let L:=fresh "LEFT_READ"in let R:=fresh "RIGHT_READ"in
 eassert(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge env mm a=Some(Vsingle _))as L by(evaluate C);
 eassert(PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge env mm b=Some(Vsingle _))as R by(evaluate C);
 let vl:=fresh "vl"in let vr:=fresh "vr"in let EL:=fresh "LEFT_EQ"in let ER:=fresh "RIGHT_EQ"in intros vl vr EL ER;
 rewrite L in EL;rewrite R in ER;inversion EL;inversion ER;subst;cbn[fp_binary_math_guard];finite
 end]in
 let rec run C:=
 lazymatch goal with|-FivePIDFilteredSupport.Tracked.total ?ge ?Q(State ?f ?st ?k ?env ?mm)=>
 let code:=eval cbv[FiveCrazyfliePID.Source.f_lpf2pApply fn_body lp_tail tail_at]in st in change(FivePIDFilteredSupport.Tracked.total ge Q(State f code k env mm))end;
 lazymatch goal with
 | |-FivePIDFilteredSupport.Tracked.total _ _ (State _ (Ssequence _ _) _ _ _)=>eapply LPControl.sequence_total;[typeclasses eauto|run C]
 | |-FivePIDFilteredSupport.Tracked.total _ _ (State _ Sskip(Kseq _ _) _ _)=>apply LPControl.skip_sequence_total;run C
 | |-FivePIDFilteredSupport.Tracked.total _ _ (State _ (Sifthenelse _ _ _) _ _ _)=>
 eapply LPTrBody.finite_guard_total;[typeclasses eauto|exact C|exact RAW_FINITE|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-FivePIDFilteredSupport.Tracked.total _ _ (State _ (Sdo(Eassign ?lhs _ _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply LPTrBody.object_assignment_total with(j:=index);[typeclasses eauto|exact C|lia|vm_compute;auto 10|reflexivity|reflexivity|evaluate C|check_math C|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Evar ?id _=>let local_kind:=lazymatch id with FiveCrazyfliePID.Source._delay_element_0=>constr:(RawTarget)|FiveCrazyfliePID.Source._output=>constr:(OutputTarget)end in
 eapply LPTrBody.local_assignment_total with(target:=local_kind);[typeclasses eauto|exact C|reflexivity|reflexivity|evaluate C|check_math C|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 end
 | |-FivePIDFilteredSupport.Tracked.total _ _ (State _ (Sreturn _) Kstop _ _)=>
 eapply LPTrBody.live_return_total;[typeclasses eauto|exact C|];let mf:=fresh "m"in let MEM:=fresh "MEM"in let FRA:=fresh "FRAME"in let VALID:=fresh "VALID"in intros mf MEM FRA VALID ACCESS KEEP;
 apply FivePIDFilteredSupport.Tracked.final;unfold LPStrongPost;split;[cbv[lp_output raw];reflexivity|split;[|exact(conj FRA(conj VALID(conj ACCESS KEEP)))]];
 lazymatch type of C with LPLive _ _ _ _ _ _ _ _ _ _ ?ss _ _=>
 assert(SNAPSHOT:ss=lp_updated initial x)by(apply functional_extensionality;let j:=fresh "j"in intro j;
 do 7(destruct j as[|j];[cbv[lp_updated put Nat.eq_dec nat_rec nat_rect raw];reflexivity|]);cbv[lp_updated put Nat.eq_dec nat_rec nat_rect];reflexivity);
 rewrite <-SNAPSHOT;exact MEM end
 end in run START.
Qed.
Theorem lp_call_source_total:forall b p s x m,LPMemory m b p s->LPDomain s x->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge(LPStrongPost m b p s x)(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)[Vptr b p;Vsingle x]Kstop m).
Proof.
 intros b p s x m MEM DOMAIN;destruct(lp_locals_allocate m b p x)as[e[ma[mb[bp[bx[bd[bo[ALLOC[BIND[LOC FRAME]]]]]]]]]].
 assert(LIVE:LPLive m e mb bp bx bd bo b p x s None None).
 { constructor.
 - exact LOC.
 - eapply lp_after_old;eauto.
 - intros bb z VB OUT;exact(old_bytes _ _ FRAME bb z 1 VB).
 - intros bb VB;exact(old_valid _ _ FRAME bb VB).
 - exact(lp_valid _ _ _ _ MEM).
 - exact I.
 - exact I.
 - intros ch bb z perm VA;eapply old_access;[exact FRAME|exact VA].
 - intros ch bb z VB OUT;rewrite(old_load _ _ FRAME ch bb z VB);reflexivity. }
 eapply LPControl.internal_function_total with(e:=e)(m1:=ma)(m2:=mb).
 - cbn[FiveCrazyfliePID.Source.f_lpf2pApply fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - change(Cexec.do_alloc_variables FiveCrazyfliePID.Execution.ge empty_env m lp_vars=(e,ma));exact ALLOC.
 - change(Cexec.sem_bind_parameters FiveCrazyfliePID.Execution.ge Control.quiet e ma lp_params[Vptr b p;Vsingle x]=Some mb);exact BIND.
 - eapply lp_body_source_total;[exact DOMAIN|exact LIVE].
Qed.
Theorem lp_tracked_cont:forall b p s x m base Q,LPMemory m b p s->LPDomain s x->is_call_cont base->
 (forall v mf,LPChain.LPStrongPost m b p s x v mf->FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Returnstate v base mf))->
 FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)[Vptr b p;Vsingle x]base m).
Proof.
 intros b p s x m base Q MEM DOM BASE END.
 change(FivePIDFilteredSupport.Tracked.total FiveCrazyfliePID.Execution.ge Q(Calls.LIFT.append_state base(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)[Vptr b p;Vsingle x]Kstop m))).
 eapply Calls.append_tracked with(Q:=LPChain.LPStrongPost m b p s x);[exact(lp_call_source_total b p s x m MEM DOM)| |exact BASE|exact END].
 split;[exists FiveCrazyfliePID.Source._lpf2pApply;vm_compute;auto 80|constructor].
Qed.
