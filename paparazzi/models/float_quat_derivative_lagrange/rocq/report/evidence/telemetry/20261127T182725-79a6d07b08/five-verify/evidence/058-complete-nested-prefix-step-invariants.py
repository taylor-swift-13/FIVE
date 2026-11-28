
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text();s=s.replace('End PREFIX.',r"""
Lemma literal_lred_absurd:forall from C a a' mf v ty,
 context from RV C->from=LV->C a=Csyntax.Eval v ty->lred QE.ge e a m a' mf->False.
Proof. intros from C a a' mf v ty CT EQ EX LR;subst from;inversion CT;discriminate. Qed.
Lemma literal_rred_absurd:forall C a a' tr mf v ty,
 context RV RV C->C a=Csyntax.Eval v ty->rred QE.ge a m tr a' mf->False.
Proof. intros C a a' tr mf v ty CT EX RR;inversion CT;cbn in EX;try discriminate;subst a;inversion RR. Qed.
Lemma waiting_lred:forall a ty,Waiting a ty->forall from C sub sub' mf,
 context from RV C->from=LV->a=C sub->lred QE.ge e sub m sub' mf->
 mf=m/\Waiting(C sub')ty.
Proof.
 intros a ty W;induction W;intros from C sub sub' mf CT KIND EX LR.
 - destruct(call_lred QE.ge e m from C sub sub' mf fd args tfloat CT KIND LR ltac:(rewrite<-EX;exact H))as[MM[PC R]].
   split;[exact MM|];destruct PC as[rf'[ar'[vf[vs[EQ REST]]]]];rewrite EQ;constructor;exists rf',ar',vf,vs;auto.
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;exfalso;eapply literal_lred_absurd;[exact H|exact KIND|reflexivity|exact LR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H KIND eq_refl LR)as[MM WW];split;[exact MM|constructor;exact WW].
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;destruct(k_lred _ _ _ _ _ H H0 KIND LR)as[MM KS];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 KIND eq_refl LR)as[MM WW];split;[exact MM|constructor;assumption].
 - inversion CT;subst;cbn in EX;try discriminate;try congruence.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 KIND eq_refl LR)as[MM WW];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(h_lred _ _ _ _ _ H H0 KIND LR)as[MM HS];split;[exact MM|constructor;assumption].
Qed.
Lemma waiting_rred:forall a ty,Waiting a ty->forall C sub sub' tr mf,
 context RV RV C->a=C sub->rred QE.ge sub m tr sub' mf->
 mf=m/\Waiting(C sub')ty.
Proof.
 intros a ty W;induction W;intros C sub sub' tr mf CT EX RR.
 - destruct(call_rred QE.ge e m C sub sub' mf tr fd args tfloat CT RR ltac:(rewrite<-EX;exact H))as[MM[PC R]].
   split;[exact MM|];destruct PC as[rf'[ar'[vf[vs[EQ REST]]]]];rewrite EQ;constructor;exists rf',ar',vf,vs;auto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
   + inversion EX;subst;exfalso;eapply literal_rred_absurd;[exact H|reflexivity|exact RR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H eq_refl RR)as[MM WW];split;[exact MM|constructor;exact WW].
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
   + inversion EX;subst;destruct(k_rred _ _ _ _ _ H H0 RR)as[MM KS];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl RR)as[MM WW];split;[exact MM|constructor;assumption].
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl RR)as[MM WW];split;[exact MM|constructor;assumption].
   + inversion EX;subst;destruct(h_rred _ _ _ _ _ H H0 RR)as[MM HS];split;[exact MM|constructor;assumption].
Qed.
Lemma simple_context_immediate:forall from C a ty v,
 context from RV C->simple(C a)=true->pure_rval QE.ge e m(C a)=Some v->imm_safe QE.ge e from a m.
Proof.
 intros from C a ty v CT SI RV.
 pose proof(big_context_hole _ _ _ CT a QE.ge e m SI ltac:(unfold big_defined;eexists;eapply(proj1(pure_eval_big _ QE.ge e m SI));exact RV))as BIG.
 destruct from;cbn[big_defined]in BIG.
 - destruct BIG as[b[p[bf EV]]];eapply(proj2(big_immediate QE.ge e m));exact EV.
 - destruct BIG as[v' EV];eapply(proj1(big_immediate QE.ge e m));exact EV.
Qed.
Lemma waiting_context_immediate:forall a ty,Waiting a ty->forall from C sub,
 context from RV C->a=C sub->imm_safe QE.ge e from sub m.
Proof.
 intros a ty W;induction W;intros from C sub CT EX.
 - eapply call_context_defined;[exact CT|rewrite<-EX;exact H].
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;apply waiting_immediate;constructor;exact W.
   + inversion EX;subst;eapply simple_context_immediate with(ty:=tint)(v:=Vint(Int.repr 1));[exact H|reflexivity|reflexivity].
   + inversion EX;subst;eapply IHW;eauto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;apply waiting_immediate;constructor;assumption.
   + inversion EX;subst;destruct(k_data _ H)as[SI[TY RV]].
     eapply simple_context_immediate with(ty:=tfloat)(v:=Vsingle kval);[exact H0|exact SI|apply RV;apply frame_refl].
   + inversion EX;subst;eapply IHW;eauto.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;apply waiting_immediate;constructor;assumption.
   + inversion EX;subst;eapply IHW;eauto.
   + inversion EX;subst;destruct(h_data _ H)as[SI[TY RV]].
     eapply simple_context_immediate with(ty:=tdouble)(v:=Vfloat(Float.neg half));[exact H0|exact SI|apply RV].
Qed.
End PREFIX.
""")
p.write_text(s)
