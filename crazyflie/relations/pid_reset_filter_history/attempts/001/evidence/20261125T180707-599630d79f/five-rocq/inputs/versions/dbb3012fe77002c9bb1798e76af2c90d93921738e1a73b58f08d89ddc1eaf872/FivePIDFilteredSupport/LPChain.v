From Stdlib Require Import List ZArith Lia FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FivePIDSupport Require Import Contract Bits Memory.
From FiveLPSupport Require Import Contract Numerics.
From FivePIDFilteredSupport Require Import LPGeometry LPLocals LPBody.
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
Definition LPStrongPost(original:mem)(b:block)(p:ptrofs)(s:Snapshot)(x:float32)(v:val)(mf:mem):Prop:=
 v=Vsingle(lp_output s x)/\LPMemory mf b p(lp_updated s x)/\Frame original mf b p lp_dirty/\(forall bb,Mem.valid_block original bb->Mem.valid_block mf bb)/\KeepAccess original mf/\LPKeep original mf b p.
Theorem lp_body_total:forall original e m bp bx bd bo b p x initial,
 LPDomain initial x->LPLive original e m bp bx bd bo b p x initial None None->
 Total.total FiveCrazyfliePID.Execution.ge(LPStrongPost original b p initial x)(State FiveCrazyfliePID.Source.f_lpf2pApply(fn_body FiveCrazyfliePID.Source.f_lpf2pApply)Kstop e m).
Proof.
 intros original e m bp bx bd bo b p x initial DOMAIN START.
 pose proof(lp_numerical initial x DOMAIN)as NUM;pose proof(proj1(num_raw _ _ NUM))as RAW_FINITE.
 cbv[raw]in RAW_FINITE.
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
 let rec run C:=
 lazymatch goal with|-Total.total ?ge ?Q(State ?f ?st ?k ?env ?mm)=>
 let code:=eval cbv[FiveCrazyfliePID.Source.f_lpf2pApply fn_body lp_tail tail_at]in st in change(Total.total ge Q(State f code k env mm))end;
 lazymatch goal with
 | |-Total.total _ _ (State _ (Ssequence _ _) _ _ _)=>apply Control.sequence_total;run C
 | |-Total.total _ _ (State _ Sskip(Kseq _ _) _ _)=>apply Control.skip_sequence_total;run C
 | |-Total.total _ _ (State _ (Sifthenelse _ _ _) _ _ _)=>
 eapply finite_guard_total;[exact C|exact RAW_FINITE|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 | |-Total.total _ _ (State _ (Sdo(Eassign ?lhs _ _)) _ _ _)=>
 lazymatch lhs with
 |Efield _ _ _=>let index:=field_index lhs in eapply object_assignment_total with(j:=index);[exact C|lia|vm_compute;auto 10|reflexivity|reflexivity|evaluate C|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 |Evar ?id _=>let local_kind:=lazymatch id with FiveCrazyfliePID.Source._delay_element_0=>constr:(RawTarget)|FiveCrazyfliePID.Source._output=>constr:(OutputTarget)end in
 eapply local_assignment_total with(target:=local_kind);[exact C|reflexivity|reflexivity|evaluate C|let mf:=fresh "m"in let NEW:=fresh "LIVE"in intros mf NEW;run NEW]
 end
 | |-Total.total _ _ (State _ (Sreturn _) Kstop _ _)=>
 eapply live_return_total;[exact C|];let mf:=fresh "m"in let MEM:=fresh "MEM"in let FRA:=fresh "FRAME"in let VALID:=fresh "VALID"in intros mf MEM FRA VALID ACCESS KEEP;
 apply Total.total_final;unfold LPStrongPost;split;[cbv[lp_output raw];reflexivity|split;[|exact(conj FRA(conj VALID(conj ACCESS KEEP)))]];
 lazymatch type of C with LPLive _ _ _ _ _ _ _ _ _ _ ?ss _ _=>
 assert(SNAPSHOT:ss=lp_updated initial x)by(apply functional_extensionality;let j:=fresh "j"in intro j;
 do 7(destruct j as[|j];[cbv[lp_updated put Nat.eq_dec nat_rec nat_rect raw];reflexivity|]);cbv[lp_updated put Nat.eq_dec nat_rec nat_rect];reflexivity);
 rewrite <-SNAPSHOT;exact MEM end
 end in run START.
Qed.
Theorem lp_call_total:forall b p s x m,LPMemory m b p s->LPDomain s x->Total.total FiveCrazyfliePID.Execution.ge(LPStrongPost m b p s x)(Callstate(Internal FiveCrazyfliePID.Source.f_lpf2pApply)[Vptr b p;Vsingle x]Kstop m).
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
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=mb).
 - cbn[FiveCrazyfliePID.Source.f_lpf2pApply fn_params fn_vars var_names];repeat constructor;simpl;intuition discriminate.
 - change(Cexec.do_alloc_variables FiveCrazyfliePID.Execution.ge empty_env m lp_vars=(e,ma));exact ALLOC.
 - change(Cexec.sem_bind_parameters FiveCrazyfliePID.Execution.ge Control.quiet e ma lp_params[Vptr b p;Vsingle x]=Some mb);exact BIND.
 - eapply lp_body_total;[exact DOMAIN|exact LIVE].
Qed.
Print Assumptions lp_call_total.

Lemma lp_source_identity:FiveCrazyfliePID.Source.f_lpf2pApply=FiveCrazyflieLPF2P.Source.f_lpf2pApply.
Proof. reflexivity. Qed.
