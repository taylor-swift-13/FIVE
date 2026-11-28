From Stdlib Require Import List Arith Lia Wellfounded.
From compcert Require Import Values Memory Events Ctypes Cop Csyntax Csem Cstrategy Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation PureProgress.
From FivePaparazziUpdateMedianFilterFSupport Require Import ExpressionRank Certified.

Lemma paren_immediate : forall ge e m a tc ty v vc,
 simple a=true -> pure_rval ge e m a=Some v ->
 sem_cast v(typeof a)tc m=Some vc ->
 imm_safe ge e RV(Eparen a tc ty)m.
Proof.
 intros ge e m a tc ty v vc SI EV CAST.
 destruct(literal RV a)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[x[tx EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst.
   eapply imm_safe_rred with(C:=fun x=>x);[eapply red_paren;exact CAST|constructor].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Eparen x tc ty);[constructor;constructor|exact LIT|].
   exact(pure_not_stuck ge e m a v SI EV RV(fun x=>x)a(ctx_top RV)eq_refl).
Qed.
Lemma paren_not_stuck : forall ge e m a tc ty v vc,
 simple a=true -> pure_rval ge e m a=Some v ->
 sem_cast v(typeof a)tc m=Some vc ->
 Csem.not_stuck ge e(Eparen a tc ty)m.
Proof.
 intros ge e m a tc ty v vc SI EV CAST from C sub CT EQ.
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst sub;eapply paren_immediate;eauto.
 - inversion EQ;subst;eapply pure_not_stuck;[exact SI|exact EV|eassumption|reflexivity].
Qed.

(** Exact inversion of all contexts of a parenthesized expression. *)
Lemma paren_estep_cases : forall ge f a tc ty k e m t next,
 simple a=true -> Csem.estep ge(ExprState f(Eparen a tc ty)k e m)t next ->
 next=Stuckstate \/
 (exists v ta, a=Eval v ta /\
   exists vc,sem_cast v ta tc m=Some vc /\ next=ExprState f(Eval vc ty)k e m) \/
 (exists a' m',next=ExprState f(Eparen a' tc ty)k e m' /\
   Csem.estep ge(ExprState f a k e m)t(ExprState f a' k e m')).
Proof.
 intros ge f a tc ty k e m t next SI STEP;inversion STEP;subst.
 - match goal with CT:Csem.context LV RV ?C,EQ:?C ?sub=Eparen a tc ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst end.
   right;right;do 2 eexists;split;[reflexivity|eapply step_lred;eauto].
 - match goal with CT:Csem.context RV RV ?C,EQ:?C ?sub=Eparen a tc ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;subst end.
   + match goal with RR:rred _ _ _ _ _ _|-_=>inversion RR;subst end.
     match goal with CAST:sem_cast ?vv ?tt _ _=Some ?vc|-_=>
     right;left;exists vv,tt;split;[reflexivity|exists vc;split;[exact CAST|reflexivity]] end.
   + match goal with EQ:Eparen _ _ _=Eparen _ _ _|-_=>inversion EQ;subst end.
     right;right;do 2 eexists;split;[reflexivity|eapply step_rred;eauto].
 - match goal with CT:Csem.context RV RV ?C,EQ:?C ?sub=Eparen a tc ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;subst end.
   + match goal with CR:callred _ _ _ _ _ _|-_=>inversion CR end.
   + match goal with EQ:Eparen _ _ _=Eparen _ _ _|-_=>inversion EQ;subst end.
     exfalso;match goal with CT:Csem.context RV RV ?C,CR:callred ge ?a0 _ _ _ _,SI:simple(?C ?a0)=true|-_=>
     pose proof(simple_context_hole _ _ _ CT a0 SI)as BAD;inversion CR;subst;discriminate end.
 - left;reflexivity.
Qed.

Theorem paren_total : forall ge f a tc ty k e m v vc,
 simple a=true -> pure_rval ge e m a=Some v ->
 sem_cast v(typeof a)tc m=Some vc ->
 total ge(ExprState f(Eval vc ty)k e m) ->
 total ge(ExprState f(Eparen a tc ty)k e m).
Proof.
 intros ge f.
 apply(well_founded_induction(well_founded_ltof _ expression_rank)
  (fun a=>forall tc ty k e m v vc,simple a=true -> pure_rval ge e m a=Some v ->
   sem_cast v(typeof a)tc m=Some vc -> total ge(ExprState f(Eval vc ty)k e m) ->
   total ge(ExprState f(Eparen a tc ty)k e m))).
 intros a IH tc ty k e m v vc SI EV CAST DONE.
 assert(NS:Csem.not_stuck ge e(Eparen a tc ty)m)by(eapply paren_not_stuck;eauto).
 apply total_advance.
 - pose proof(paren_immediate ge e m a tc ty v vc SI EV CAST)as IM.
   inversion IM;subst;try discriminate;eexists;eexists;left;eauto using step_lred,step_rred,Csem.step_call.
 - intros t next[ES|SS].
   + destruct(paren_estep_cases ge f a tc ty k e m t next SI ES)
     as[STUCK|[[vv[tt[AE[vvc[CS NE]]]]]|[a'[m'[NE CHILD]]]]].
     * subst next;inversion ES;subst;exfalso.
       match goal with N:~imm_safe _ _ ?K ?sub _,CT:Csem.context K RV ?C,EQ:?C ?sub=Eparen _ _ _|-_=>
       apply N;exact(NS K C sub CT(eq_sym EQ))end.
     * subst a;cbn[pure_rval]in EV;injection EV as VE;subst vv.
       cbn[typeof]in CS,CAST;rewrite CAST in CS;injection CS as CE;subst vvc;subst next;exact DONE.
     * subst next.
       destruct(simple_estep ge f a k e m t(ExprState f a' k e m')SI CHILD)
        as[BAD|[ax[EQ[TY[SA DEN]]]]];[discriminate|].
       inversion EQ;subst ax m'.
       refine(IH a' _ tc ty k e m v vc SA _ _ DONE).
       -- unfold ltof;eapply expression_local_step_rank;exact CHILD.
       -- rewrite <-DEN;exact EV.
       -- rewrite TY;exact CAST.
   + inversion SS.
Qed.
Lemma paren_value_certificate : forall ge f e a tc ty m v vc,
 simple a=true -> pure_rval ge e m a=Some v ->
 sem_cast v(typeof a)tc m=Some vc ->
 value_certificate ge f e(Eparen a tc ty)m vc m.
Proof. intros;unfold value_certificate;intros;eapply paren_total;eauto. Qed.
Print Assumptions paren_total.

Lemma seqand_immediate : forall ge e m a r ty v b,
 simple a=true -> pure_rval ge e m a=Some v -> bool_val v(typeof a)m=Some b ->
 imm_safe ge e RV(Eseqand a r ty)m.
Proof.
 intros ge e m a r ty v b SI EV BV;destruct(literal RV a)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[x[tx EQ]];subst a.
   cbn[pure_rval]in EV;inversion EV;subst.
   destruct b.
   + eapply imm_safe_rred with(C:=fun x=>x);[eapply red_seqand_true;exact BV|constructor].
   + eapply imm_safe_rred with(C:=fun x=>x);[eapply red_seqand_false;exact BV|constructor].
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Eseqand x r ty);[constructor;constructor|exact LIT|].
   exact(pure_not_stuck ge e m a v SI EV RV(fun x=>x)a(ctx_top RV)eq_refl).
Qed.
Lemma seqand_not_stuck : forall ge e m a r ty v b,
 simple a=true -> pure_rval ge e m a=Some v -> bool_val v(typeof a)m=Some b ->
 Csem.not_stuck ge e(Eseqand a r ty)m.
Proof.
 intros ge e m a r ty v b SI EV BV from C sub CT EQ.
 inversion CT;subst;cbn in EQ;try discriminate.
 - subst sub;eapply seqand_immediate;eauto.
 - inversion EQ;subst;eapply pure_not_stuck;[exact SI|exact EV|eassumption|reflexivity].
Qed.
Lemma seqand_estep_cases : forall ge f a r ty k e m t next,
 simple a=true -> Csem.estep ge(ExprState f(Eseqand a r ty)k e m)t next ->
 next=Stuckstate \/
 (exists v ta b, a=Eval v ta /\ bool_val v ta m=Some b /\
  next=if b then ExprState f(Eparen r type_bool ty)k e m
            else ExprState f(Eval(Vint Integers.Int.zero)ty)k e m) \/
 (exists a' m',next=ExprState f(Eseqand a' r ty)k e m' /\
   Csem.estep ge(ExprState f a k e m)t(ExprState f a' k e m')).
Proof.
 intros ge f a r ty k e m t next SI STEP;inversion STEP;subst.
 - match goal with CT:Csem.context LV RV ?C,EQ:?C ?sub=Eseqand a r ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;inversion EQ;subst end.
   right;right;do 2 eexists;split;[reflexivity|eapply step_lred;eauto].
 - match goal with CT:Csem.context RV RV ?C,EQ:?C ?sub=Eseqand a r ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;subst end.
   + match goal with RR:rred _ _ _ _ _ _|-_=>inversion RR;subst end.
     * match goal with BV:bool_val ?vv ?tt _=Some true|-_=>right;left;exists vv,tt,true;repeat split;eauto end.
     * match goal with BV:bool_val ?vv ?tt _=Some false|-_=>right;left;exists vv,tt,false;repeat split;eauto end.
   + match goal with EQ:Eseqand _ _ _=Eseqand _ _ _|-_=>inversion EQ;subst end.
     right;right;do 2 eexists;split;[reflexivity|eapply step_rred;eauto].
 - match goal with CT:Csem.context RV RV ?C,EQ:?C ?sub=Eseqand a r ty|-_=>
   inversion CT;subst;cbn in EQ;try discriminate;subst end.
   + match goal with CR:callred _ _ _ _ _ _|-_=>inversion CR end.
   + match goal with EQ:Eseqand _ _ _=Eseqand _ _ _|-_=>inversion EQ;subst end.
     exfalso;match goal with CT:Csem.context RV RV ?C,CR:callred ge ?a0 _ _ _ _,SI:simple(?C ?a0)=true|-_=>
     pose proof(simple_context_hole _ _ _ CT a0 SI)as BAD;inversion CR;subst;discriminate end.
 - left;reflexivity.
Qed.
Theorem seqand_total : forall ge f a r ty k e m v b,
 simple a=true -> pure_rval ge e m a=Some v -> bool_val v(typeof a)m=Some b ->
 total ge(if b then ExprState f(Eparen r type_bool ty)k e m
               else ExprState f(Eval(Vint Integers.Int.zero)ty)k e m) ->
 total ge(ExprState f(Eseqand a r ty)k e m).
Proof.
 intros ge f.
 apply(well_founded_induction(well_founded_ltof _ expression_rank)
  (fun a=>forall r ty k e m v b,simple a=true -> pure_rval ge e m a=Some v ->
   bool_val v(typeof a)m=Some b ->
   total ge(if b then ExprState f(Eparen r type_bool ty)k e m
               else ExprState f(Eval(Vint Integers.Int.zero)ty)k e m) ->
   total ge(ExprState f(Eseqand a r ty)k e m))).
 intros a IH r ty k e m v b SI EV BV DONE.
 assert(NS:Csem.not_stuck ge e(Eseqand a r ty)m)by(eapply seqand_not_stuck;eauto).
 apply total_advance.
 - pose proof(seqand_immediate ge e m a r ty v b SI EV BV)as IM.
   inversion IM;subst;try discriminate;eexists;eexists;left;eauto using step_lred,step_rred,Csem.step_call.
 - intros t next[ES|SS].
   + destruct(seqand_estep_cases ge f a r ty k e m t next SI ES)
     as[STUCK|[[vv[tt[bb[AE[BS NE]]]]]|[a'[m'[NE CHILD]]]]].
     * subst next;inversion ES;subst;exfalso.
       match goal with N:~imm_safe _ _ ?K ?sub _,CT:Csem.context K RV ?C,EQ:?C ?sub=Eseqand _ _ _|-_=>
       apply N;exact(NS K C sub CT(eq_sym EQ))end.
     * subst a;cbn[pure_rval]in EV;injection EV as VE;subst vv.
       cbn[typeof]in BS,BV;rewrite BV in BS;injection BS as BE;subst bb;subst next;exact DONE.
     * subst next.
       destruct(simple_estep ge f a k e m t(ExprState f a' k e m')SI CHILD)
        as[BAD|[ax[EQ[TY[SA DEN]]]]];[discriminate|].
       inversion EQ;subst ax m'.
       refine(IH a' _ r ty k e m v b SA _ _ DONE).
       -- unfold ltof;eapply expression_local_step_rank;exact CHILD.
       -- rewrite <-DEN;exact EV.
       -- rewrite TY;exact BV.
   + inversion SS.
Qed.
Lemma seqand_value_certificate : forall ge f e a r ty m v b result,
 simple a=true -> pure_rval ge e m a=Some v -> bool_val v(typeof a)m=Some b ->
 (b=true -> value_certificate ge f e(Eparen r type_bool ty)m result m) ->
 (b=false -> result=Vint Integers.Int.zero) ->
 value_certificate ge f e(Eseqand a r ty)m result m.
Proof.
 intros ge f e a r ty m v b result SI EV BV RIGHT ZERO k DONE.
 eapply seqand_total;[exact SI|exact EV|exact BV|].
 destruct b;[apply RIGHT;auto|rewrite(ZERO eq_refl)in DONE;exact DONE].
Qed.
Print Assumptions seqand_total.
Print Assumptions seqand_value_certificate.
