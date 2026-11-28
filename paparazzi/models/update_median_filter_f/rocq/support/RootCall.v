From Stdlib Require Import List Arith Lia Wellfounded Bool FunctionalExtensionality.
From compcert Require Import Values Memory Events Globalenvs Ctypes Cop Csyntax Csem Cstrategy Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress.
From FivePaparazziUpdateMedianFilterFSupport Require Import ExpressionRank Certified.
Import ListNotations.

(** Ordinary pure operands and the actual CompCert argument casts. *)
Inductive pure_arguments (ge:genv) (e:env) (m:mem) : exprlist -> list type -> list val -> Prop :=
| pure_args_nil : pure_arguments ge e m Enil [] []
| pure_args_cons : forall a al ty tys v w ws,
    simple a=true -> pure_rval ge e m a=Some v ->
    sem_cast v(typeof a)ty m=Some w -> pure_arguments ge e m al tys ws ->
    pure_arguments ge e m(Econs a al)(ty::tys)(w::ws).

Lemma arguments_context_safe : forall ge e m from C,
 contextlist from C -> forall a tys vs,
 pure_arguments ge e m(C a)tys vs -> imm_safe ge e from a m.
Proof.
 intros ge e m from C CT;induction CT;intros a tys vs AR;inversion AR;subst.
 - eapply pure_not_stuck;eauto.
 - eapply IHCT;eauto.
Qed.

Lemma arguments_ready_or_step : forall ge e m al tys vs,
 pure_arguments ge e m al tys vs ->
 cast_arguments m al tys vs \/
 exists C a,contextlist RV C /\ al=C a /\ literal RV a=false /\ imm_safe ge e RV a m.
Proof.
 intros ge e m al tys vs AR;induction AR.
 - left;constructor.
 - destruct(literal RV a)eqn:LIT.
   + destruct(literal_r_inv _ LIT)as[v0[ty0 EQ]];subst a.
     cbn[pure_rval]in H0;inversion H0;subst v0.
     destruct IHAR as[READY|[C[b[CT[EQ[NL SAFE]]]]]].
     * left;constructor;auto.
     * right;exists(fun x=>Econs(Eval v ty0)(C x)),b.
       split;[constructor;assumption|]. split;[simpl;congruence|auto].
   + right;exists(fun x=>Econs x al),a;repeat split;auto.
     * constructor;constructor.
     * eapply pure_not_stuck;eauto;constructor.
Qed.

Lemma root_call_immediate : forall ge e m fn al ty vf fd tys res cc vs,
 simple fn=true -> pure_rval ge e m fn=Some vf ->
 pure_arguments ge e m al tys vs -> Genv.find_funct ge vf=Some fd ->
 type_of_fundef fd=Tfunction tys res cc -> classify_fun(typeof fn)=fun_case_f tys res cc ->
 imm_safe ge e RV(Ecall fn al ty)m.
Proof.
 intros ge e m fn al ty vf fd tys res cc vs SF EF AR FIND FT CL.
 destruct(literal RV fn)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[v0[ty0 EQ]];subst fn.
   cbn[pure_rval]in EF;inversion EF;subst v0.
   destruct(arguments_ready_or_step _ _ _ _ _ _ AR)as[READY|[C[a[CT[EQ[NL SAFE]]]]]].
   + eapply imm_safe_callred with(C:=fun x=>x);[|constructor].
     eapply red_call;eauto.
   + subst al;eapply lift_immediate with(from:=RV)(C:=fun x=>Ecall(Eval vf ty0)(C x)ty);eauto.
     constructor;assumption.
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ecall x al ty);eauto.
   + constructor;constructor.
   + eapply pure_not_stuck;eauto;constructor.
Qed.

Lemma root_call_not_stuck : forall ge e m fn al ty vf fd tys res cc vs,
 simple fn=true -> pure_rval ge e m fn=Some vf ->
 pure_arguments ge e m al tys vs -> Genv.find_funct ge vf=Some fd ->
 type_of_fundef fd=Tfunction tys res cc -> classify_fun(typeof fn)=fun_case_f tys res cc ->
 not_stuck ge e(Ecall fn al ty)m.
Proof.
 intros ge e m fn al ty vf fd tys res cc vs SF EF AR FIND FT CL kind C a CT EQ.
 inversion CT;subst;simpl in EQ;try discriminate.
 - subst a;eapply root_call_immediate;eauto.
 - inversion EQ;subst;eapply pure_not_stuck;eauto.
 - inversion EQ;subst;eapply arguments_context_safe;eauto.
Qed.

(** Replacing a single pure subexpression preserves every casted argument. *)
Lemma arguments_replace : forall ge e m from C,
 contextlist from C -> forall a a' tys vs,
 typeof a=typeof a' -> simple a=true -> simple a'=true ->
 pure_eq ge e m from a a' ->
 pure_arguments ge e m(C a)tys vs -> pure_arguments ge e m(C a')tys vs.
Proof.
 intros ge e m from C CT;induction CT;intros a a' tys vs TY SA SA' DEN AR;inversion AR;subst.
 - econstructor.
   + eapply simple_context_replace;eauto.
   + rewrite <-(pure_context_congr ge e m _ _ _ H a a' TY DEN);eauto.
   + rewrite <-(context_type_eq _ _ _ H a a' TY);eauto.
   + eauto.
 - econstructor;eauto.
Qed.

Lemma arguments_hole_simple : forall ge e m from C,
 contextlist from C -> forall a tys vs,
 pure_arguments ge e m(C a)tys vs -> simple a=true.
Proof.
 intros ge e m from C CT;induction CT;intros a tys vs AR;inversion AR;subst.
 - eapply simple_context_hole;eauto.
 - eapply IHCT;eauto.
Qed.

Print Assumptions root_call_not_stuck.

Inductive prepared (ge:genv)(e:env)(m:mem) : expr -> fundef -> list val -> type -> Prop :=
| prepared_call : forall fn al ty vf fd tys res cc vs,
 simple fn=true -> pure_rval ge e m fn=Some vf ->
 pure_arguments ge e m al tys vs -> Genv.find_funct ge vf=Some fd ->
 type_of_fundef fd=Tfunction tys res cc -> classify_fun(typeof fn)=fun_case_f tys res cc ->
 prepared ge e m(Ecall fn al ty)fd vs ty.

Lemma prepared_hole : forall ge e m from C,
 context from RV C -> forall a fd vs ty,
 prepared ge e m(C a)fd vs ty ->
 simple a=true \/ (from=RV /\ (forall z,C z=z) /\ exists fn al,a=Ecall fn al ty).
Proof.
 intros ge e m from C CT a fd vs ty PREP;inversion PREP;subst.
 inversion CT;subst;simpl in *;try discriminate.
 - right;repeat split;auto;eauto.
 - match goal with EQ:Ecall _ _ _=Ecall _ _ _ |- _=>inversion EQ;subst end.
   left;eapply simple_context_hole;eauto.
 - match goal with EQ:Ecall _ _ _=Ecall _ _ _ |- _=>inversion EQ;subst end.
   left;eapply arguments_hole_simple;eauto.
Qed.

Lemma prepared_replace : forall ge e m from C,
 context from RV C -> forall a a' fd vs ty,
 typeof a=typeof a' -> simple a=true -> simple a'=true ->
 pure_eq ge e m from a a' -> prepared ge e m(C a)fd vs ty ->
 prepared ge e m(C a')fd vs ty.
Proof.
 intros ge e m from C CT a a' fd vs ty TY SA SA' DEN PREP;inversion PREP;subst.
 inversion CT;subst;simpl in *;try discriminate.
 all: try match goal with EQ:Ecall _ _ _ = ?x |- _ => is_var x;subst x;discriminate end.
 all: try match goal with EQ:?x = Ecall _ _ _ |- _ => is_var x;subst x;discriminate end.
 - match goal with EQ:Ecall _ _ _=Ecall _ _ _ |- _=>inversion EQ;subst end.
   econstructor;eauto.
   + eapply simple_context_replace;eauto.
   + match goal with CC:Csem.context from RV _ |- _=>rewrite <-(pure_context_congr ge e m _ _ _ CC a a' TY DEN);eauto end.
   + match goal with CC:Csem.context from RV _ |- _=>rewrite <-(context_type_eq _ _ _ CC a a' TY);eauto end.
 - match goal with EQ:Ecall _ _ _=Ecall _ _ _ |- _=>inversion EQ;subst end.
   econstructor;eauto using arguments_replace.
Qed.

Lemma pure_arguments_cast : forall ge e m al tys vs,
 pure_arguments ge e m al tys vs -> forall ws,
 cast_arguments m al tys ws -> vs=ws.
Proof.
 intros ge e m al tys vs AR;induction AR;intros ws0 CA;inversion CA;subst;auto.
 cbn[pure_rval]in H0;inversion H0;subst.
 f_equal;[idtac;try congruence;try (simpl in *;congruence)|eapply IHAR;eauto].
Qed.

Lemma prepared_callred : forall ge e m a fd vs ty fd' vs' ty',
 prepared ge e m a fd vs ty -> callred ge a m fd' vs' ty' ->
 fd'=fd /\ vs'=vs /\ ty'=ty.
Proof.
 intros ge e m a fd vs ty fd' vs' ty' PREP CR;inversion PREP;subst;inversion CR;subst.
 cbn[pure_rval typeof]in *.
 match goal with A:Some _=Some _,B:classify_fun _=_,D:classify_fun _=_ |- _=>
   inversion A;subst;rewrite B in D;inversion D;subst end.
 split;[congruence|split;auto]. symmetry;eapply pure_arguments_cast;eauto.
Qed.

Lemma prepared_not_stuck : forall ge e m a fd vs ty,
 prepared ge e m a fd vs ty -> not_stuck ge e a m.
Proof. intros;inversion H;subst;eapply root_call_not_stuck;eauto. Qed.

Theorem prepared_estep : forall ge f a k e m fd vs ty t next,
 prepared ge e m a fd vs ty -> Csem.estep ge(ExprState f a k e m)t next ->
 (exists a', next=ExprState f a' k e m /\ prepared ge e m a' fd vs ty) \/
 next=Callstate fd vs(Kcall f e(fun x=>x)ty k)m.
Proof.
 intros ge f a k e m fd vs ty t next PREP ES;inversion ES;subst.
 - match goal with CT:Csem.context LV RV ?C,LR:lred _ _ ?sub _ _ _ |- _=>
   destruct(prepared_hole _ _ _ _ _ CT sub _ _ _ PREP)as[SA|[BAD _]];[|discriminate] end.
   match goal with LR:lred _ _ _ _ _ _ |- _=>destruct(pure_lred _ _ _ _ _ _ LR)as[ME[TY[SA' DEN]]];subst end.
   left;eexists;split;[reflexivity|].
   match goal with CT:Csem.context LV RV ?C,LR:lred _ _ ?sub _ ?sub' _ |- _=>
     exact(prepared_replace ge e m LV C CT sub sub' fd vs ty(eq_sym TY)SA SA' DEN PREP) end.
 - match goal with CT:Csem.context RV RV ?C,RR:rred _ ?sub _ _ _ _ |- _=>
   destruct(prepared_hole _ _ _ _ _ CT sub _ _ _ PREP)as[SA|[_[TOP[fn[al EQ]]]]]
   end.
   + match goal with RR:rred _ ?sub _ _ _ _ |- _=>
     destruct(pure_rred ge e sub m _ _ _ SA RR)as[ME[TT[TY[SA' DEN]]]];subst;
     left;eexists;split;[reflexivity|];
     match goal with CT:Csem.context RV RV ?C,RR:rred _ ?sub _ _ ?sub' _ |- _=>
       exact(prepared_replace ge e m RV C CT sub sub' fd vs ty(eq_sym TY)SA SA' DEN PREP) end end.
   + subst;match goal with RR:rred _ _ _ _ _ _ |- _=>inversion RR end.
 - match goal with CT:Csem.context RV RV ?C,CR:callred _ ?sub _ _ _ _ |- _=>
   destruct(prepared_hole _ _ _ _ _ CT sub _ _ _ PREP)as[SA|[_[TOP[fn[al EQ]]]]]
   end.
   + match goal with CR:callred _ _ _ _ _ _ |- _=>inversion CR;subst;discriminate end.
   + right.
     assert(CID:C=(fun x:expr=>x)).
     { apply functional_extensionality;exact TOP. }
     subst C.
     match goal with CR:callred _ _ _ _ _ _ |- _=>
       destruct(prepared_callred _ _ _ _ _ _ _ _ _ _ PREP CR)as[FD[VS TY]];subst end.
     reflexivity.
 - exfalso;match goal with NS:~imm_safe _ _ _ _ _,CT:Csem.context _ RV _ |- _=>
   apply NS;eapply prepared_not_stuck;eauto end.
Qed.

Theorem prepared_total : forall ge f a k e m fd vs ty,
 prepared ge e m a fd vs ty ->
 total ge(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->
 total ge(ExprState f a k e m).
Proof.
 intros ge f.
 apply(well_founded_induction(well_founded_ltof _ expression_rank)
   (fun a=>forall k e m fd vs ty,prepared ge e m a fd vs ty ->
    total ge(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->
    total ge(ExprState f a k e m))).
 intros a IH k e m fd vs ty PREP NEXT;apply total_advance.
 - pose proof(prepared_not_stuck _ _ _ _ _ _ _ PREP)as NS.
   specialize(NS RV(fun x=>x)a(ctx_top RV)eq_refl).
   inversion NS;subst.
   + inversion PREP.
   + eexists;eexists;left;eauto using Csem.step_lred.
   + eexists;eexists;left;eauto using Csem.step_rred.
   + eexists;eexists;left;eauto using Csem.step_call.
 - intros t next[ES|SS].
   + destruct(prepared_estep _ _ _ _ _ _ _ _ _ _ _ PREP ES)as[[a'[EQ PREP']]|EQ];subst next;auto.
     eapply IH;eauto. unfold ltof;eapply expression_local_step_rank;eauto.
   + inversion PREP;subst;inversion SS.
Qed.
Print Assumptions prepared_total.

Corollary pure_root_call_total : forall ge f e m fn al ty vf fd tys res cc vs k,
 simple fn=true -> pure_rval ge e m fn=Some vf ->
 pure_arguments ge e m al tys vs -> Genv.find_funct ge vf=Some fd ->
 type_of_fundef fd=Tfunction tys res cc -> classify_fun(typeof fn)=fun_case_f tys res cc ->
 total ge(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->
 total ge(ExprState f(Ecall fn al ty)k e m).
Proof. intros;eapply prepared_total;[econstructor;eauto|assumption]. Qed.
Print Assumptions pure_root_call_total.
