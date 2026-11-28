
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v')
s=p.read_text().replace('End PREFIX.',r"""
Inductive ScalarValue:type->val->Prop:=
| scalar_single:forall x,ScalarValue tfloat(Vsingle x)
| scalar_double:forall x,ScalarValue tdouble(Vfloat x).
Definition Returned(C:expr->expr)(ty:type):Prop:=
 forall res mf,Frame m mf->
 simple(C(Csyntax.Eval(Vsingle res)tfloat))=true/\
 typeof(C(Csyntax.Eval(Vsingle res)tfloat))=ty/\
 exists v,ScalarValue ty v/\pure_rval QE.ge e mf(C(Csyntax.Eval(Vsingle res)tfloat))=Some v.
Lemma returned_id:Returned(fun x=>x)tfloat.
Proof. intros res mf F;split;[reflexivity|];split;[reflexivity|];eexists;split;[constructor|reflexivity]. Qed.
Lemma returned_sub:forall C,Returned C tfloat->Returned(fun x=>Ebinop Osub one(C x)tfloat)tfloat.
Proof.
 intros C R res mf F;destruct(R res mf F)as[SI[TY[v[SV RV]]]];inversion SV;subst.
 split;[cbn[simple];rewrite SI;reflexivity|];split;[reflexivity|].
 exists(Float32.sub(Float32.of_int(Int.repr 1))x);split;[constructor|].
 cbn[pure_rval one];fold(pure_rval QE.ge e mf);rewrite RV,TY;reflexivity.
Qed.
Lemma returned_mul:forall ks C,KSide ks->Returned C tfloat->Returned(fun x=>Ebinop Omul ks(C x)tfloat)tfloat.
Proof.
 intros ks C KS R res mf F;destruct(R res mf F)as[SI[TY[v[SV RV]]]];inversion SV;subst.
 destruct(k_data _ KS)as[KI[KT KR]].
 split;[cbn[simple];rewrite KI,SI;reflexivity|];split;[reflexivity|].
 exists(Vsingle(Float32.mul kval x));split;[constructor|].
 cbn[pure_rval];fold(pure_rval QE.ge e mf);rewrite(KR mf F),RV,KT,TY;reflexivity.
Qed.
Lemma returned_div:forall C hs,Returned C tfloat->HSide hs->Returned(fun x=>Ebinop Odiv(C x)hs tdouble)tdouble.
Proof.
 intros C hs R HS res mf F;destruct(R res mf F)as[SI[TY[v[SV RV]]]];inversion SV;subst.
 destruct(h_data _ HS)as[HI[HT HR]].
 split;[cbn[simple];rewrite SI,HI;reflexivity|];split;[reflexivity|].
 exists(Vfloat(Float.div(Float.of_single x)(Float.neg half)));split;[constructor|].
 cbn[pure_rval];fold(pure_rval QE.ge e mf);rewrite RV,(HR mf),TY,HT;reflexivity.
Qed.
Lemma simple_callred_absurd:forall C a fd' args' ty',
 context RV RV C->simple(C a)=true->callred QE.ge a m fd' args' ty'->False.
Proof. intros C a fd' args' ty' CT SI CR;pose proof(simple_context_hole _ _ _ CT a SI)as S;inversion CR;subst;discriminate. Qed.
Lemma waiting_callred:forall a ty,Waiting a ty->forall C sub fd' args' ty',
 context RV RV C->a=C sub->callred QE.ge sub m fd' args' ty'->
 fd'=fd/\args'=args/\ty'=tfloat/\Returned C ty.
Proof.
 intros a ty W;induction W;intros C sub fd' args' ty' CT EX CR.
 - destruct(call_callred QE.ge e m C sub fd' args' ty' fd args tfloat CT CR ltac:(rewrite<-EX;exact H))as[FD[AR[TY CX]]].
   split;[exact FD|];split;[exact AR|];split;[exact TY|].
   assert(C=(fun x=>x))by(apply functional_extensionality;exact CX);subst C;apply returned_id.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion CR.
   + inversion EX;subst;exfalso;eapply simple_callred_absurd;[exact H|reflexivity|exact CR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H eq_refl CR)as[FD[AR[TY RT]]].
     split;[exact FD|];split;[exact AR|];split;[exact TY|];apply returned_sub;exact RT.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion CR.
   + inversion EX;subst;exfalso;eapply simple_callred_absurd;[exact H0|exact(proj1(k_data _ H))|exact CR].
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl CR)as[FD[AR[TY RT]]].
     split;[exact FD|];split;[exact AR|];split;[exact TY|];apply returned_mul;assumption.
 - inversion CT;subst;cbn in EX;try discriminate.
   + subst sub;inversion CR.
   + inversion EX;subst;destruct(IHW _ _ _ _ _ H0 eq_refl CR)as[FD[AR[TY RT]]].
     split;[exact FD|];split;[exact AR|];split;[exact TY|];apply returned_div;assumption.
   + inversion EX;subst;exfalso;eapply simple_callred_absurd;[exact H0|exact(proj1(h_data _ H))|exact CR].
Qed.
End PREFIX.
""")
s=s.replace('exists(Float32.sub(Float32.of_int(Int.repr 1))x);','exists(Vsingle(Float32.sub(Float32.of_int(Int.repr 1))x));')
p.write_text(s)
