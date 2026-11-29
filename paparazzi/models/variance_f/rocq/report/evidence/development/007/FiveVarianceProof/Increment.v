(** Generic unsigned specialization of the independently checked median
    postincrement proof. Only integer signedness changed; the unused small
    window bound is removed. No mean-specific precondition is assumed. *)
From Stdlib Require Import List Arith Lia Wellfounded ZArith.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress AtomicDenotation AtomicProgress.
From FivePaparazziUpdateMedianFilterFSupport Require Import ExpressionRank Certified.
Local Open Scope Z_scope.

From PprzTrigRelationSupport Require Import Total.
Definition value_certificate ge Q f e a m v mf:Prop:=
 forall k,Total.total ge Q(ExprState f(Eval v(typeof a))k e mf)->
 Total.total ge Q(ExprState f a k e m).
Lemma comma_immediate : forall ge e m a r ty v mf,
 atomic_expr a=true -> atomic_eval ge e m a=Some(v,mf) -> typeof r=ty ->
 imm_safe ge e RV(Ecomma a r ty)m.
Proof.
 intros ge e m a r ty v mf AT EV TY;destruct(literal RV a)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[x[tx EQ]];subst a.
   eapply imm_safe_rred with(C:=fun x=>x);[eapply red_comma;exact TY|constructor].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ecomma x r ty);[constructor;constructor|exact LIT|].
   exact(atomic_not_stuck ge e m a v mf AT EV RV(fun x=>x)a(ctx_top RV)eq_refl).
Qed.
Lemma comma_not_stuck : forall ge e m a r ty v mf,
 atomic_expr a=true -> atomic_eval ge e m a=Some(v,mf) -> typeof r=ty ->
 Csem.not_stuck ge e(Ecomma a r ty)m.
Proof.
 intros ge e m a r ty v mf AT EV TY from C sub CT EQ.
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst sub;eapply comma_immediate;eauto.
 - inversion EQ;subst;eapply atomic_not_stuck;eauto.
Qed.
Lemma comma_estep_cases : forall ge f a r ty k e m t next,
 atomic_expr a=true -> Csem.estep ge(ExprState f(Ecomma a r ty)k e m)t next ->
 next=Stuckstate \/
 (exists v ta,a=Eval v ta /\ next=ExprState f r k e m) \/
 (exists a' m',next=ExprState f(Ecomma a' r ty)k e m' /\
   Csem.estep ge(ExprState f a k e m)t(ExprState f a' k e m')).
Proof.
 intros ge f a r ty k e m t next AT STEP;inversion STEP;subst.
 - match goal with CT:Csem.context LV RV ?C,EQ:?C ?sub=Ecomma a r ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst end.
   right;right;do 2 eexists;split;[reflexivity|eapply Csem.step_lred;eauto].
 - match goal with CT:Csem.context RV RV ?C,EQ:?C ?sub=Ecomma a r ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;subst end.
   + match goal with RR:rred _ _ _ _ _ _|-_=>inversion RR;subst end.
     right;left;do 2 eexists;split;reflexivity.
   + match goal with EQ:Ecomma _ _ _=Ecomma _ _ _|-_=>inversion EQ;subst end.
     right;right;do 2 eexists;split;[reflexivity|eapply Csem.step_rred;eauto].
 - match goal with CT:Csem.context RV RV ?C,EQ:?C ?sub=Ecomma a r ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;subst end.
   + match goal with CR:callred _ _ _ _ _ _|-_=>inversion CR end.
   + match goal with EQ:Ecomma _ _ _=Ecomma _ _ _|-_=>inversion EQ;subst end.
     exfalso;match goal with CT:Csem.context RV RV ?C,CR:callred ge ?a0 _ _ _ _,AT:atomic_expr(?C ?a0)=true|-_=>
     pose proof(atomic_context_hole _ _ _ CT a0 AT)as BAD;inversion CR;subst;discriminate end.
 - left;reflexivity.
Qed.
Theorem comma_atomic_total : forall ge Q f a r ty k e m v mf,
 atomic_expr a=true -> atomic_eval ge e m a=Some(v,mf) -> typeof r=ty ->
 Total.total ge Q(ExprState f r k e mf) -> Total.total ge Q(ExprState f(Ecomma a r ty)k e m).
Proof.
 intros ge Q f.
 apply(well_founded_induction(well_founded_ltof _ expression_rank)
  (fun a=>forall r ty k e m v mf,atomic_expr a=true -> atomic_eval ge e m a=Some(v,mf) -> typeof r=ty ->
   Total.total ge Q(ExprState f r k e mf) -> Total.total ge Q(ExprState f(Ecomma a r ty)k e m))).
 intros a IH r ty k e m v mf AT EV TY DONE.
 assert(NS:Csem.not_stuck ge e(Ecomma a r ty)m)by(eapply comma_not_stuck;eauto).
 apply Total.total_next.
 - pose proof(comma_immediate ge e m a r ty v mf AT EV TY)as IM.
   inversion IM;subst;try discriminate;eexists;eexists;left;eauto using Csem.step_lred,Csem.step_rred,Csem.step_call.
 - intros t next[ES|SS].
   + destruct(comma_estep_cases ge f a r ty k e m t next AT ES)
     as[STUCK|[[vv[tt[AE NE]]]|[a'[m'[NE CHILD]]]]].
     * subst next;inversion ES;subst;exfalso.
       match goal with N:~imm_safe _ _ ?K ?sub _,CT:Csem.context K RV ?C,EQ:?C ?sub=Ecomma _ _ _|-_=>
       apply N;exact(NS K C sub CT(eq_sym EQ))end.
     * subst a;cbn[atomic_eval pure_rval]in EV;inversion EV;subst;exact DONE.
     * subst next.
       destruct(atomic_defined_estep ge f a k e m t(ExprState f a' k e m')v mf AT EV CHILD)
         as[ax[mx[EQ[TT[AT' EV']]]]].
       inversion EQ;subst ax mx.
       refine(IH a' _ r ty k e m' v mf AT' EV' TY DONE).
       unfold ltof;eapply expression_local_step_rank;exact CHILD.
   + inversion SS.
Qed.

Lemma variable_context : forall from to C,
 Csem.context from to C -> forall a id ty,C a=Evar id ty ->
 from=to /\ a=Evar id ty /\ forall z,C z=z.
Proof. intros from to C CT a id ty EQ;inversion CT;subst;simpl in EQ;try discriminate;repeat split;auto. Qed.
Lemma location_context : forall from to C,
 Csem.context from to C -> forall a b ofs bf ty,C a=Eloc b ofs bf ty ->
 from=to /\ a=Eloc b ofs bf ty /\ forall z,C z=z.
Proof. intros from to C CT a b ofs bf ty EQ;inversion CT;subst;simpl in EQ;try discriminate;repeat split;auto. Qed.

Definition incr_expanded(b:block)(old:int) :=
 Ecomma(Eassign(Eloc b Ptrofs.zero Full tuint)
   (Ebinop Oadd(Eval(Vint old)tuint)(Eval(Vint Int.one)type_int32s)tuint)tuint)
   (Eval(Vint old)tuint)tuint.

Lemma postvar_safe : forall ge e m id b,
 e!id=Some(b,tuint) ->
 Csem.not_stuck ge e(Epostincr Incr(Evar id tuint)tuint)m.
Proof.
 intros ge e m id b LOOK from C a CT EQ;inversion CT;subst;simpl in EQ;try discriminate.
 - subst a;eapply imm_safe_lred with(C:=fun x=>Epostincr Incr x tuint).
   + apply red_var_local;exact LOOK.
   + constructor;constructor.
 - inversion EQ;subst.
   match goal with CC:Csem.context _ LV ?C,EQ:Evar _ _ = ?C ?a|-_=>
   destruct(variable_context _ _ _ CC a _ _(eq_sym EQ))as[K[AE TOP]];subst end.
   eapply imm_safe_lred with(C:=fun x=>x);[apply red_var_local;exact LOOK|constructor].
Qed.

Lemma postvar_step : forall ge f e m id b k,
 e!id=Some(b,tuint) ->
 (exists t next,Csem.step ge(ExprState f(Epostincr Incr(Evar id tuint)tuint)k e m)t next) /\
 (forall t next,Csem.step ge(ExprState f(Epostincr Incr(Evar id tuint)tuint)k e m)t next ->
 next=ExprState f(Epostincr Incr(Eloc b Ptrofs.zero Full tuint)tuint)k e m).
Proof.
 intros ge f e m id b k LOOK;split.
 - eexists;eexists;left;eapply Csem.step_lred with(C:=fun x=>Epostincr Incr x tuint).
   + apply red_var_local;exact LOOK.
   + constructor;constructor.
 - intros t next[ES|SS];[|inversion SS].
   inversion ES;subst.
   + match goal with CC:Csem.context LV RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     inversion CC;subst;simpl in EQ;try discriminate;inversion EQ;subst end.
     match goal with CC:Csem.context LV LV ?C,EQ:?C ?a=Evar _ _|-_=>
     destruct(variable_context _ _ _ CC a _ _ EQ)as[K[AE TOP]];subst a end.
     match goal with LR:lred _ _ _ _ _ _|-_=>inversion LR;subst end.
     * congruence.
     * congruence.
   + match goal with CC:Csem.context RV RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     inversion CC;subst;simpl in EQ;try discriminate;subst end.
     * match goal with RR:rred _ _ _ _ _ _|-_=>inversion RR end.
     * match goal with EQ:Epostincr _ _ _=Epostincr _ _ _|-_=>inversion EQ;subst end.
       match goal with CC:Csem.context RV LV ?C,EQ:?C ?a=Evar _ _|-_=>
       destruct(variable_context _ _ _ CC a _ _ EQ)as[BAD _];discriminate end.
   + match goal with CC:Csem.context RV RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     inversion CC;subst;simpl in EQ;try discriminate;subst end.
     * match goal with CR:callred _ _ _ _ _ _|-_=>inversion CR end.
     * match goal with EQ:Epostincr _ _ _=Epostincr _ _ _|-_=>inversion EQ;subst end.
       match goal with CC:Csem.context RV LV ?C,EQ:?C ?a=Evar _ _|-_=>
       destruct(variable_context _ _ _ CC a _ _ EQ)as[BAD _];discriminate end.
   + exfalso;match goal with N:~imm_safe _ _ ?K ?a _,CC:Csem.context K RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     apply N;exact(postvar_safe ge e m id b LOOK K C a CC(eq_sym EQ))end.
Qed.

Print Assumptions comma_atomic_total.

Lemma int_deref_zero : forall ge m b old,
 Mem.load Mint32 m b 0=Some(Vint old) ->
 deref_loc ge tuint m b Ptrofs.zero Full E0(Vint old).
Proof. intros;eapply deref_loc_value;[reflexivity|reflexivity|exact H]. Qed.

Lemma postloc_safe : forall ge e m b old,
 Mem.load Mint32 m b 0=Some(Vint old) ->
 Csem.not_stuck ge e(Epostincr Incr(Eloc b Ptrofs.zero Full tuint)tuint)m.
Proof.
 intros ge e m b old LD from C a CT EQ;inversion CT;subst;simpl in EQ;try discriminate.
 - subst a;eapply imm_safe_rred with(C:=fun x=>x);[|constructor].
   eapply red_postincr;[eapply int_deref_zero;exact LD|reflexivity].
 - inversion EQ;subst.
   match goal with CC:Csem.context _ LV ?C,EQ:Eloc _ _ _ _ = ?C ?a|-_=>
   destruct(location_context _ _ _ CC a _ _ _ _(eq_sym EQ))as[K[AE TOP]];subst end.
   constructor.
Qed.
Lemma postloc_step : forall ge f e m b old k,
 Mem.load Mint32 m b 0=Some(Vint old) ->
 Csem.step ge(ExprState f(Epostincr Incr(Eloc b Ptrofs.zero Full tuint)tuint)k e m)
 E0(ExprState f(incr_expanded b old)k e m) /\
 (forall t next,Csem.step ge(ExprState f(Epostincr Incr(Eloc b Ptrofs.zero Full tuint)tuint)k e m)t next ->
 next=ExprState f(incr_expanded b old)k e m).
Proof.
 intros ge f e m b old k LD;split.
 - left;eapply Csem.step_rred with(C:=fun x=>x);[|constructor].
   eapply red_postincr;[eapply int_deref_zero;exact LD|reflexivity].
 - intros t next[ES|SS];[|inversion SS];inversion ES;subst.
   + match goal with CC:Csem.context LV RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     inversion CC;subst;simpl in EQ;try discriminate;inversion EQ;subst end.
     match goal with CC:Csem.context LV LV ?C,EQ:?C ?a=Eloc _ _ _ _|-_=>
     destruct(location_context _ _ _ CC a _ _ _ _ EQ)as[K[AE TOP]];subst a end.
     match goal with LR:lred _ _ _ _ _ _|-_=>inversion LR end.
   + match goal with CC:Csem.context RV RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     inversion CC;subst;simpl in EQ;try discriminate;subst end.
     * match goal with RR:rred _ _ _ _ _ _|-_=>inversion RR;subst end.
       match goal with D:deref_loc _ _ _ _ _ _ _ _|-_=>inversion D;subst;cbn[access_mode type_is_volatile]in *;try discriminate end.
       match goal with AM:access_mode tuint=By_value ?ch|-_=>
       change(By_value Mint32=By_value ch)in AM;inversion AM;subst ch end.
       match goal with L:Mem.loadv Mint32 ?mm _=Some ?v|-_=>change(Mem.load Mint32 mm b 0=Some v)in L;rewrite LD in L;inversion L;subst end.
       reflexivity.
     * match goal with EQ:Epostincr _ _ _=Epostincr _ _ _|-_=>inversion EQ;subst end.
       match goal with CC:Csem.context RV LV ?C,EQ:?C ?a=Eloc _ _ _ _|-_=>
       destruct(location_context _ _ _ CC a _ _ _ _ EQ)as[BAD _];discriminate end.
   + match goal with CC:Csem.context RV RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     inversion CC;subst;simpl in EQ;try discriminate;subst end.
     * match goal with CR:callred _ _ _ _ _ _|-_=>inversion CR end.
     * match goal with EQ:Epostincr _ _ _=Epostincr _ _ _|-_=>inversion EQ;subst end.
       match goal with CC:Csem.context RV LV ?C,EQ:?C ?a=Eloc _ _ _ _|-_=>
       destruct(location_context _ _ _ CC a _ _ _ _ EQ)as[BAD _];discriminate end.
   + exfalso;match goal with N:~imm_safe _ _ ?K ?a _,CC:Csem.context K RV ?C,EQ:?C ?a=Epostincr _ _ _|-_=>
     apply N;exact(postloc_safe ge e m b old LD K C a CC(eq_sym EQ))end.
Qed.

Lemma increment_atomic_eval : forall ge e m b old mf,
 Mem.store Mint32 m b 0(Vint(Int.add old Int.one))=Some mf ->
 atomic_eval ge e m(Eassign(Eloc b Ptrofs.zero Full tuint)
  (Ebinop Oadd(Eval(Vint old)tuint)(Eval(Vint Int.one)type_int32s)tuint)tuint)=
 Some(Vint(Int.add old Int.one),mf).
Proof.
 intros ge e m b old mf STORE.
 cbn[atomic_eval pure_lval pure_rval commit typeof];rewrite dec_eq_true.
 change((match Cexec.do_assign_loc ge PureDenotation.quiet_world tuint m b Ptrofs.zero Full(Vint(Int.add old Int.one))with
 |Some(_,_,m',v')=>Some(v',m')|_=>None end)=Some(Vint(Int.add old Int.one),mf)).
 assert(D:Cexec.do_assign_loc ge PureDenotation.quiet_world tuint m b Ptrofs.zero Full(Vint(Int.add old Int.one))=
  Some(PureDenotation.quiet_world,E0,mf,Vint(Int.add old Int.one))).
 { apply Cexec.do_assign_loc_complete;[|constructor].
   eapply assign_loc_value;[reflexivity|reflexivity|exact STORE]. }
 rewrite D;reflexivity.
Qed.

Theorem local_postincrement_certificate : forall ge Q f e m id b old mf,
 e!id=Some(b,tuint) -> Mem.load Mint32 m b 0=Some(Vint old) ->
 Mem.store Mint32 m b 0(Vint(Int.add old Int.one))=Some mf ->
 value_certificate ge Q f e(Epostincr Incr(Evar id tuint)tuint)m(Vint old)mf.
Proof.
 intros ge Q f e m id b old mf LOOK LOAD STORE k DONE.
 destruct(postvar_step ge f e m id b k LOOK)as[[t[next STEP]]UNIQUE].
 apply Total.total_next;[eauto|intros tr other ST;rewrite(UNIQUE tr other ST)].
 destruct(postloc_step ge f e m b old k LOAD)as[STEP2 UNIQUE2].
 apply Total.total_next;[eauto|intros tr2 other2 ST2;rewrite(UNIQUE2 tr2 other2 ST2)].
 unfold incr_expanded;eapply comma_atomic_total.
 - reflexivity.
 - eapply increment_atomic_eval;exact STORE.
 - reflexivity.
 - exact DONE.
Qed.
Print Assumptions local_postincrement_certificate.
