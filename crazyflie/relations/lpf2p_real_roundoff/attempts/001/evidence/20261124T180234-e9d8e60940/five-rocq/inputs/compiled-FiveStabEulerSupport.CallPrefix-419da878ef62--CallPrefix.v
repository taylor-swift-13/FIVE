From Stdlib Require Import Bool List Arith Lia Wellfounded FunctionalExtensionality.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import PlainCore PureEval PureProgress Total.
From PprzTrigInitSupport Require Import Control.
Import ListNotations.
Local Open Scope nat_scope.

Fixpoint simple_args (args:exprlist) : bool :=
 match args with Enil=>true | Econs a args=>simple a && simple_args args end.
Fixpoint pure_args (ge:genv)(e:env)(m:mem)(args:exprlist) : option exprlist :=
 match args with
 | Enil=>Some Enil
 | Econs a args=>match pure_rval ge e m a,pure_args ge e m args with
   | Some v,Some vs=>Some(Econs(Eval v(typeof a))vs)|_,_=>None end end.
Fixpoint args_rank(args:exprlist):nat :=
 match args with Enil=>0 | Econs a args=>expr_rank a+args_rank args end.

Lemma simple_args_hole : forall from C,contextlist from C -> forall a,
 simple_args(C a)=true -> simple a=true.
Proof.
 induction 1;cbn;intros;core_unpack;eauto using simple_context_hole.
Qed.
Lemma args_context_replace : forall from C,contextlist from C -> forall a b,
 typeof a=typeof b -> simple_args(C a)=true -> simple b=true -> simple_args(C b)=true.
Proof.
 induction 1;cbn;intros;core_unpack;core_build;eauto using simple_context_replace.
Qed.
Lemma args_context_rank : forall from C,contextlist from C -> forall a b,
 simple_args(C a)=true -> expr_rank b<expr_rank a -> args_rank(C b)<args_rank(C a).
Proof.
 induction 1;cbn;intros;core_unpack.
 - pose proof(simple_rank_context _ _ _ H a b ltac:(assumption) ltac:(assumption));lia.
 - specialize(IHcontextlist a b ltac:(assumption) ltac:(assumption));lia.
Qed.
Lemma pure_args_context : forall ge e m from C,contextlist from C -> forall a b,
 typeof a=typeof b -> pure_eq ge e m from a b -> pure_args ge e m(C a)=pure_args ge e m(C b).
Proof.
 induction 1;cbn;intros.
 - rewrite(pure_context_congr ge e m _ _ _ H a b H0 H1).
   rewrite(context_type_eq _ _ _ H a b H0);reflexivity.
 - rewrite(IHcontextlist a b H0 H1);reflexivity.
Qed.

Lemma pure_args_context_defined : forall ge e m from C,contextlist from C -> forall a vs,
 simple_args(C a)=true -> pure_args ge e m(C a)=Some vs -> big_defined ge e m from a.
Proof.
 induction 1;cbn;intros a0 vs SA EV;core_unpack.
 - destruct(pure_rval ge e m(C a0))eqn:RV;try discriminate.
   destruct(pure_args ge e m el)eqn:AR;try discriminate.
   eapply big_context_hole;[exact H|eassumption|].
   unfold big_defined;eexists;eapply(proj1(pure_eval_big (C a0) ge e m ltac:(assumption)));eauto.
 - destruct(pure_rval ge e m e1)eqn:RV;try discriminate.
   destruct(pure_args ge e m(C a0))eqn:AR;try discriminate.
   eapply IHcontextlist;eauto.
Qed.

Definition pure_call (ge:genv)(e:env)(m:mem)(a:expr)(fd:Csyntax.fundef)(vs:list val)(ty:type):Prop :=
 exists rf args vf vals,
 a=Ecall rf args ty /\ simple rf=true /\ simple_args args=true /\
 pure_rval ge e m rf=Some vf /\ pure_args ge e m args=Some vals /\
 callred ge(Ecall(Eval vf(typeof rf))vals ty)m fd vs ty.
Definition call_rank(a:expr):nat:=
 match a with Ecall rf args _=>expr_rank rf+args_rank args | _=>0 end.

Lemma literal_r_pure : forall ge e m v ty,pure_rval ge e m(Eval v ty)=Some v.
Proof. reflexivity. Qed.
Lemma cast_arguments_pure : forall ge e m args targs vs,
 cast_arguments m args targs vs ->pure_args ge e m args=Some args.
Proof.
 intros ge e m args targs vs CA;induction CA;cbn;auto;rewrite IHCA;reflexivity.
Qed.
Lemma pure_args_immediate : forall ge e m args vals,
 simple_args args=true ->pure_args ge e m args=Some vals ->
 args=vals \/
 exists a C,contextlist RV C /\ args=C a /\ literal RV a=false /\ imm_safe ge e RV a m.
Proof.
 intros ge e m args;induction args as[|a args IHargs];cbn;intros vals SA EV;[inversion EV;left;auto|].
 core_unpack.
 destruct(pure_rval ge e m a)eqn:RA;try discriminate.
 destruct(pure_args ge e m args)eqn:AR;try discriminate.
 inversion EV;subst vals.
 destruct(literal RV a)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[v0[t0 EQ]];subst a;cbn in RA;inversion RA;subst v.
   destruct(IHargs _ ltac:(assumption) eq_refl)as[EQ|[a0[C[CT[EQ[NL IM]]]]]].
   + subst;left;auto.
   + subst args;right;exists a0,(fun x=>Econs(Eval v0 t0)(C x));repeat split;auto;constructor;exact CT.
 - right;exists a,(fun x=>Econs x args);repeat split;auto.
   + constructor;constructor.
   + eapply simple_immediate;eauto;rewrite RA;discriminate.
Qed.

Lemma call_immediate : forall ge e m a fd vs ty,
 pure_call ge e m a fd vs ty ->imm_safe ge e RV a m.
Proof.
 intros ge e m a fd vs ty[rf[args[vf[vals[EQ[SR[SA[RF[AR CALL]]]]]]]]];subst a.
 destruct(literal RV rf)eqn:LIT.
 - destruct(literal_r_inv _ LIT)as[v0[t0 EQ]];subst rf;cbn in RF;inversion RF;subst vf.
   destruct(pure_args_immediate ge e m args vals SA AR)
    as[EQ|[a[C[CT[EQ[NL IM]]]]]].
   + subst args;eapply imm_safe_callred with(C:=fun x=>x);[exact CALL|constructor].
   + subst args;eapply lift_immediate with(from:=RV)(C:=fun x=>Ecall(Eval v0 t0)(C x)ty);auto.
     constructor;exact CT.
 - eapply lift_immediate with(from:=RV)(C:=fun x=>Ecall x args ty);auto.
   + constructor;constructor.
   + eapply simple_immediate;eauto;rewrite RF;discriminate.
Qed.

Lemma call_context_defined : forall from C,context from RV C ->forall ge e m a fd vs ty,
 pure_call ge e m(C a)fd vs ty ->imm_safe ge e from a m.
Proof.
 intros from C CT;inversion CT;subst;intros ge e m a fd vs ty0 PC;
 destruct PC as[rf[args[vf[vals[EQ[SR[SA[RF[AR CALL]]]]]]]]];cbn in EQ;try discriminate.
 - eapply (call_immediate ge e m a fd vs ty0);exists rf,args,vf,vals;repeat split;auto.
 - inversion EQ;subst.
   pose proof(big_context_hole _ _ _ H a ge e m SR ltac:(unfold big_defined;eexists;eapply(proj1(pure_eval_big _ ge e m SR));exact RF))as BIG.
   destruct from;cbn[big_defined]in BIG.
   + destruct BIG as[b[ofs[bf EV]]];exact(proj2(big_immediate ge e m) _ _ _ _ EV).
   + destruct BIG as[v EV];exact(proj1(big_immediate ge e m) _ _ EV).
 - inversion EQ;subst.
   pose proof(pure_args_context_defined ge e m _ _ H a vals SA AR)as BIG.
   destruct from;cbn[big_defined]in BIG.
   + destruct BIG as[b[ofs[bf EV]]];exact(proj2(big_immediate ge e m) _ _ _ _ EV).
   + destruct BIG as[v EV];exact(proj1(big_immediate ge e m) _ _ EV).

Qed.

Lemma pure_call_not_stuck : forall ge e m a fd vs ty,
 pure_call ge e m a fd vs ty ->Csem.not_stuck ge e a m.
Proof. intros ge e m a fd vs ty PC from C sub CT EQ;subst a;eapply call_context_defined;eauto. Qed.

Lemma call_lred : forall ge e m from C a a' m' fd vs ty,
 context from RV C ->from=LV ->lred ge e a m a' m' ->
 pure_call ge e m(C a)fd vs ty ->
 m'=m /\ pure_call ge e m(C a')fd vs ty /\ call_rank(C a')<call_rank(C a).
Proof.
 intros ge e m from C a a' m' fd vs ty CT KIND LR PC.
 destruct(pure_lred _ _ _ _ _ _ LR)as[MM[TY[SN EQ]]];subst m'.
 split;[reflexivity|].
 inversion CT;subst;destruct PC as[rf[args[vf[vals[EC[SR[SA[RF[AR CALL]]]]]]]]];cbn in EC;try discriminate.
 - inversion EC;subst;split.
   + exists(C0 a'),args,vf,vals;repeat split;auto.
     * eapply simple_context_replace;[exact H|symmetry;exact TY|exact SR|exact SN].
     * rewrite <-(pure_context_congr ge e m _ _ _ H a a' ltac:(symmetry;exact TY) EQ);exact RF.
     * rewrite <-(context_type_eq _ _ _ H a a' ltac:(symmetry;exact TY));exact CALL.
   + cbn[call_rank];pose proof(simple_rank_context _ _ _ H a a' SR ltac:(eapply simple_rank_lred;eauto));lia.
 - inversion EC;subst;split.
   + exists rf,(C0 a'),vf,vals;repeat split;auto.
     * eapply args_context_replace;[exact H|symmetry;exact TY|exact SA|exact SN].
     * rewrite <-(pure_args_context ge e m _ _ H a a' ltac:(symmetry;exact TY) EQ);exact AR.
   + cbn[call_rank];pose proof(args_context_rank _ _ H a a' SA ltac:(eapply simple_rank_lred;eauto));lia.
Qed.

Lemma call_rred : forall ge e m C a a' m' t fd vs ty,
 context RV RV C ->rred ge a m t a' m' ->
 pure_call ge e m(C a)fd vs ty ->
 m'=m /\ pure_call ge e m(C a')fd vs ty /\ call_rank(C a')<call_rank(C a).
Proof.
 intros ge e m C a a' m' t fd vs ty CT RR PC.
 inversion CT;subst;destruct PC as[rf[args[vf[vals[EC[SR[SA[RF[AR CALL]]]]]]]]];cbn in EC;try discriminate.
 - subst a;inversion RR.
 - inversion EC;subst.
   assert(SUB:simple a=true)by(eapply simple_context_hole;eauto).
   destruct(pure_rred ge e a m t a' m' SUB RR)as[MM[TR[TY[SN EQ]]]];subst m'.
   split;[reflexivity|];split.
   + exists(C0 a'),args,vf,vals;repeat split;auto.
     * eapply simple_context_replace;[exact H|symmetry;exact TY|exact SR|exact SN].
     * rewrite <-(pure_context_congr ge e m _ _ _ H a a' ltac:(symmetry;exact TY) EQ);exact RF.
     * rewrite <-(context_type_eq _ _ _ H a a' ltac:(symmetry;exact TY));exact CALL.
   + cbn[call_rank];pose proof(simple_rank_context _ _ _ H a a' SR ltac:(eapply simple_rank_rred;eauto));lia.
 - inversion EC;subst.
   assert(SUB:simple a=true)by(eapply simple_args_hole;eauto).
   destruct(pure_rred ge e a m t a' m' SUB RR)as[MM[TR[TY[SN EQ]]]];subst m'.
   split;[reflexivity|];split.
   + exists rf,(C0 a'),vf,vals;repeat split;auto.
     * eapply args_context_replace;[exact H|symmetry;exact TY|exact SA|exact SN].
     * rewrite <-(pure_args_context ge e m _ _ H a a' ltac:(symmetry;exact TY) EQ);exact AR.
   + cbn[call_rank];pose proof(args_context_rank _ _ H a a' SA ltac:(eapply simple_rank_rred;eauto));lia.
Qed.

Lemma call_callred : forall ge e m C a fd0 vs0 ty0 fd vs ty,
 context RV RV C ->callred ge a m fd0 vs0 ty0 ->
 pure_call ge e m(C a)fd vs ty ->
 fd0=fd /\ vs0=vs /\ ty0=ty /\ (forall x,C x=x).
Proof.
 intros ge e m C a fd0 vs0 ty0 fd vs ty CT CR PC.
 inversion CT;subst;destruct PC as[rf[args[vf[vals[EC[SR[SA[RF[AR CALL]]]]]]]]];cbn in EC;try discriminate.
 - subst a;inversion CR;subst;cbn in RF;inversion RF;subst vf.
   rewrite(cast_arguments_pure ge e m _ _ _ ltac:(eassumption))in AR.
   inversion AR;subst vals;inversion CALL;subst;repeat split;auto;try congruence.
   assert(tyargs0=tyargs)by congruence;subst tyargs0.
   destruct(Cexec.sem_cast_arguments_complete _ _ _ _ H3)as[v1[A1 B1]].
   destruct(Cexec.sem_cast_arguments_complete _ _ _ _ H12)as[v2[A2 B2]];congruence.
 - inversion EC;subst.
   pose proof(simple_context_hole _ _ _ H a SR)as SUB;inversion CR;subst;discriminate.
 - inversion EC;subst.
   pose proof(simple_args_hole _ _ H a SA)as SUB;inversion CR;subst;discriminate.
Qed.

Theorem pure_call_prefix_total : forall ge Q f e m k a fd vs ty,
 pure_call ge e m a fd vs ty ->
 total ge Q(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->
 total ge Q(ExprState f a k e m).
Proof.
 intros ge Q f e m k.
 apply(well_founded_induction(well_founded_ltof _ call_rank)
  (fun a=>forall fd vs ty,pure_call ge e m a fd vs ty ->
  total ge Q(Callstate fd vs(Kcall f e(fun x=>x)ty k)m) ->total ge Q(ExprState f a k e m))).
 intros a IH fd vs ty PC END.
 apply total_next.
 - pose proof(call_immediate _ _ _ _ _ _ _ PC)as IM.
   inversion IM;subst.
   + destruct PC as[rf[args[vf[vals[EQ _]]]]];discriminate.
   + eexists;eexists;left;eapply step_lred;eauto.
   + eexists;eexists;left;eapply step_rred;eauto.
   + inversion H;subst;exists E0,(Callstate fd0 args(Kcall f e C ty0 k)m);left;eapply Csem.step_call with(C:=C);eauto.
 - intros t next[ES|SS];[|destruct PC as[rf[args[vf[vals[EQ _]]]]];subst a;inversion SS].
   inversion ES;subst.
   + destruct(call_lred _ _ _ _ _ _ _ _ _ _ _ H7 eq_refl H6 PC)as[MM[PC' RK]];subst m'.
     eapply IH;eauto.
   + destruct(call_rred _ _ _ _ _ _ _ _ _ _ _ H7 H6 PC)as[MM[PC' RK]];subst m'.
     eapply IH;eauto.
   + destruct(call_callred _ _ _ _ _ _ _ _ _ _ _ H7 H6 PC)as[FD[VS[TY CT]]];subst.
     assert(C=(fun x=>x))by(apply functional_extensionality;exact CT);subst C;exact END.
   + exfalso;match goal with N:~imm_safe _ _ _ _ _|-_=>apply N;eapply pure_call_not_stuck;eauto end.
Qed.
Print Assumptions pure_call_prefix_total.
