
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text()
s=s.replace('End PREFIX.',r"""
Definition Assignment(a:expr):Prop:=exists lhs rhs ty,
 a=Eassign lhs rhs tfloat/\Slot lhs/\Waiting rhs ty.
Lemma assignment_immediate:forall lhs rhs ty,Slot lhs->Waiting rhs ty->imm_safe QE.ge e RV(Eassign lhs rhs tfloat)m.
Proof.
 intros lhs rhs ty SL W;eapply lift_immediate with(from:=RV)(C:=fun x=>Eassign lhs x tfloat).
 - exact(ctx_assign_right RV(fun x=>x)lhs tfloat(ctx_top RV)).
 - eapply waiting_literal;exact W.
 - eapply waiting_immediate;exact W.
Qed.
Lemma assignment_not_stuck:forall a,Assignment a->Csem.not_stuck QE.ge e a m.
Proof.
 intros a[lhs[rhs[ty[EQ[SL W]]]]];subst a;intros from C sub CT EX.
 inversion CT;subst;cbn in EX;try discriminate.
 - subst sub;eapply assignment_immediate;eauto.
 - inversion EX;subst;destruct(slot_data _ SL)as[SI[TY DEN]].
   pose proof(big_context_hole _ _ _ H sub QE.ge e m SI ltac:(unfold big_defined;eexists;eexists;eexists;eapply(proj2(pure_eval_big _ QE.ge e m SI));apply DEN))as BIG.
   destruct from;cbn[big_defined]in BIG.
   + destruct BIG as[b[p[bf EV]]];eapply(proj2(big_immediate QE.ge e m));exact EV.
   + destruct BIG as[v EV];eapply(proj1(big_immediate QE.ge e m));exact EV.
 - inversion EX;subst;eapply waiting_context_immediate;eauto.
Qed.
Lemma assignment_lred:forall from C a a' mf,
 context from RV C->from=LV->lred QE.ge e a m a' mf->Assignment(C a)->
 mf=m/\Assignment(C a').
Proof.
 intros from C a a' mf CT KIND LR[lhs[rhs[ty[EX[SL W]]]]].
 inversion CT;subst;cbn in EX;try discriminate;try congruence.
 - inversion EX;subst;destruct(slot_lred _ _ _ _ _ SL H KIND LR)as[MM SS].
   split;[exact MM|exists(C0 a'),rhs,ty;auto].
 - inversion EX;subst;destruct(waiting_lred _ _ W _ _ _ _ _ H KIND eq_refl LR)as[MM WW].
   split;[exact MM|exists lhs,(C0 a'),ty;auto].
Qed.
Lemma assignment_rred:forall C a a' tr mf,
 context RV RV C->rred QE.ge a m tr a' mf->Assignment(C a)->
 mf=m/\Assignment(C a').
Proof.
 intros C a a' tr mf CT RR[lhs[rhs[ty[EX[SL W]]]]].
 inversion CT;subst;cbn in EX;try discriminate.
 - subst a;inversion RR;subst;pose proof(waiting_simple _ _ W);discriminate.
 - inversion EX;subst;destruct(slot_rred _ _ _ _ _ SL H RR)as[MM SS].
   split;[exact MM|exists(C0 a'),rhs,ty;auto].
 - inversion EX;subst;destruct(waiting_rred _ _ W _ _ _ _ _ H eq_refl RR)as[MM WW].
   split;[exact MM|exists lhs,(C0 a'),ty;auto].
Qed.
Lemma assignment_callred:forall C a fd' args' ty',
 context RV RV C->callred QE.ge a m fd' args' ty'->Assignment(C a)->
 fd'=fd/\args'=args/\ty'=tfloat/\
 exists lhs D ty,Slot lhs/\Returned D ty/\forall x,C x=Eassign lhs(D x)tfloat.
Proof.
 intros C a fd' args' ty' CT CR[lhs[rhs[ty[EX[SL W]]]]].
 inversion CT;subst;cbn in EX;try discriminate.
 - subst a;inversion CR.
 - inversion EX;subst;destruct(slot_data _ SL)as[SI REST].
   pose proof(simple_context_hole _ _ _ H a SI)as BAD;inversion CR;subst;discriminate.
 - inversion EX;subst;destruct(waiting_callred _ _ W _ _ _ _ _ H eq_refl CR)as[FD[AR[TY RT]]].
   split;[exact FD|];split;[exact AR|];split;[exact TY|];exists lhs,C0,ty;auto.
Qed.
Lemma scalar_cast:forall ty v,ScalarValue ty v->exists x,forall mf,sem_cast v ty tfloat mf=Some(Vsingle x).
Proof. intros ty v V;destruct V;[exists x|exists(Float32.of_double x)];reflexivity. Qed.
Theorem assignment_prefix_total:forall Q f k a res,
 Assignment a->
 (forall base,is_call_cont base->
  (forall mf,Frame m mf->Total.total QE.ge Q(Returnstate(Vsingle res)base mf))->
  Total.total QE.ge Q(Callstate fd args base m))->
 (forall mf x,Frame m mf->exists ms,Mem.store Mfloat32 mf cb 0(Vsingle x)=Some ms/\
 Total.total QE.ge Q(State f Sskip k e ms))->
 Total.total QE.ge Q(ExprState f a(Kdo k)e m).
Proof.
 intros Q f k a res INV CALL END;revert a INV.
 apply(well_founded_induction(well_founded_ltof _ atomic_rank)
 (fun a=>Assignment a->Total.total QE.ge Q(ExprState f a(Kdo k)e m))).
 intros a IH INV;apply Total.total_next.
 - destruct INV as[lhs[rhs[ty[EQ[SL W]]]]];subst a.
   pose proof(assignment_immediate _ _ _ SL W)as IM;inversion IM;subst.
   + eexists;eexists;left;eapply Csem.step_lred;eauto.
   + eexists;eexists;left;eapply Csem.step_rred;eauto.
   + eexists;eexists;left;eapply Csem.step_call;eauto.
 - intros tr next[ES|SS].
   + inversion ES;subst.
     * destruct(assignment_lred _ _ _ _ _ H7 eq_refl H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(assignment_rred _ _ _ _ _ H7 H6 INV)as[MM NEW];subst m'.
       eapply IH;[unfold ltof;eapply atomic_reduction_rank;exact ES|exact NEW].
     * destruct(assignment_callred _ _ _ _ _ H7 H6 INV)as[FD[AR[TY[lhs[D[ty[SL[RT CX]]]]]]]];subst.
       assert(C=(fun x=>Eassign lhs(D x)tfloat))by(apply functional_extensionality;exact CX);subst C.
       apply CALL;[exact I|];intros mf FR;apply Control.return_to_caller_total.
       destruct(RT res mf FR)as[SI[DT[v[SV RV]]]].
       destruct(scalar_cast _ _ SV)as[x CAST].
       destruct(END mf x FR)as[ms[ST POST]].
       destruct(slot_data _ SL)as[LS[LT LV]].
       eapply atomic_do_prefix_total with(v:=Vsingle x)(mf:=ms).
       -- cbn[atomic_expr];rewrite LS,SI,LT;reflexivity.
       -- unfold atomic_eval;rewrite LT,dec_eq_true.
          change(PureDenotation.pure_lval QE.ge e mf lhs=Some(cb,Ptrofs.zero,Full))in LV.
          rewrite LV;change(PureDenotation.pure_rval QE.ge e mf(D(Eval(Vsingle res)tfloat))=Some v)in RV.
          rewrite RV;unfold commit;rewrite LT,DT,CAST.
          cbv[Cexec.do_assign_loc tfloat noattr access_mode type_is_volatile attr_of_type attr_volatile Mem.storev].
          rewrite Ptrofs.unsigned_zero,zle_true by(change(4<=18446744073709551616);lia);rewrite ST;reflexivity.
       -- exact POST.
     * exfalso;match goal with N:~_|-_=>apply N end;apply assignment_not_stuck;exact INV.
   + destruct INV as[lhs[rhs[ty[EQ REST]]]]];subst a;inversion SS.
Qed.
End PREFIX.
Print Assumptions assignment_prefix_total.
""")
# LV is a function in mf; do not change its quantified type
s=s.replace('change(PureDenotation.pure_lval QE.ge e mf lhs=Some(cb,Ptrofs.zero,Full))in LV.\n          rewrite LV;', 'assert(LVD:PureDenotation.pure_lval QE.ge e mf lhs=Some(cb,Ptrofs.zero,Full))by apply LV.\n          rewrite LVD;')
p.write_text(s)
