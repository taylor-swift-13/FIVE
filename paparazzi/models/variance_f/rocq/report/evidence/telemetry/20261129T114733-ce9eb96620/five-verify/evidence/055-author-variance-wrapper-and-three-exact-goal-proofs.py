from pathlib import Path
d=Path('paparazzi/models/variance_f/rocq/support')
(d/'Entry.v').write_text(r'''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From FiveGuidanceAllOrder Require Import PureDenotation.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveVarianceProof Require Import Domain Memory Syntax Expr Covariance.
Import ListNotations. Local Open Scope Z_scope.
Lemma initialize_wrapper:forall old b p,
 exists e ma m,
 do_alloc_variables QE.ge empty_env old WS=(e,ma)/\
 sem_bind_parameters QE.ge Control.quiet e ma(fn_params W)[Vptr b p;Vint(Int.repr N)]=Some m/\
 Context old e m WS(arho(WParams b p)(PTree.empty val))/\
 (forall id ty,In(id,ty)WS->exists slot,e!id=Some(slot,ty)).
Proof.
 intros old b p;destruct(allocate WS old ltac:(vm_compute;repeat constructor;cbn;intuition congruence))as[e[ma[AL[C ENV]]]].
 assert(G:Good e(WParams b p)).
 { intros id ty ch v IN;destruct IN as[EQ|[EQ|BAD]];try contradiction;inversion EQ;subst;
   repeat split;try reflexivity;apply ENV;vm_compute;intuition congruence. }
 destruct(bind_args(WParams b p)old e ma WS(PTree.empty val)C G)as[m[BIND CT]].
 exists e,ma,m;split;[exact AL|];split;[apply sem_bind_parameters_complete;exact BIND|];split;[exact CT|exact ENV].
Qed.
Lemma args_cons:forall e m a rest v values,
 PureEval.pure_rval QE.ge e m a=Some v->pure_args QE.ge e m rest=Some values->
 pure_args QE.ge e m(Econs a rest)=Some(Econs(Eval v(typeof a))values).
Proof. intros;cbn[pure_args];rewrite H,H0;reflexivity. Qed.
Lemma wrapper_call:forall old e m b p,
 Context old e m WS(arho(WParams b p)(PTree.empty val))->
 (forall id ty,In(id,ty)WS->exists slot,e!id=Some(slot,ty))->
 pure_call QE.ge e m Call(Internal F)[Vptr b p;Vptr b p;Vint(Int.repr N)]tfloat.
Proof.
 intros old e m b p C ENV.
 destruct(ENV QS._array Ptr ltac:(vm_compute;intuition congruence))as[bp LP].
 destruct(ENV QS._n_elements tuint ltac:(vm_compute;intuition congruence))as[bn LN].
 assert(RP:PureEval.pure_rval QE.ge e m(Local QS._array Ptr)=Some(Vptr b p)).
 { eapply read_context;[exact C|exact LP|reflexivity|reflexivity|reflexivity]. }
 assert(RN:PureEval.pure_rval QE.ge e m NN=Some(Vint(Int.repr N))).
 { eapply read_context;[exact C|exact LN|reflexivity|reflexivity|reflexivity]. }
 assert(NONE:e!QS._covariance_f=None)by(apply(lc_none _ _ _ _ (ctx_locals _ _ _ _ _ C));vm_compute;intuition congruence).
 unfold Call;exists(Evalof(Evar QS._covariance_f CallTy)CallTy),
 (Econs(Local QS._array Ptr)(Econs(Local QS._array Ptr)(Econs NN Enil))),
 (Vptr 58%positive Ptrofs.zero),
 (Econs(Eval(Vptr b p)Ptr)(Econs(Eval(Vptr b p)Ptr)(Econs(Eval(Vint(Int.repr N))tuint)Enil))).
 split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split.
 - cbn[PureEval.pure_rval PureEval.pure_lval];rewrite NONE;reflexivity.
 - split.
   + eapply args_cons;[exact RP|];eapply args_cons;[exact RP|];eapply args_cons;[exact RN|reflexivity].
   + eapply red_call with(tyargs:=[Ptr;Ptr;tuint])(tyres:=tfloat)(cconv:=cc_default);try reflexivity;repeat constructor.
Qed.
Theorem wrapper_total:forall old b p,
 ZeroArray(Vptr b p)old->forall Q,
 (forall mf,Frame old mf->Total.total QE.ge Q(Returnstate(Vsingle ActualResult)Kstop mf))->
 Total.total QE.ge Q(QE.entry[Vptr b p;Vint(Int.repr N)]old).
Proof.
 intros old b p ZA Q END.
 destruct(initialize_wrapper old b p)as[e[ma[m[AL[BIND[C ENV]]]]]].
 unfold QE.entry;eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;cbn;intuition congruence.
 - exact AL.
 - exact BIND.
 - rewrite wrapper_shape;apply Control.return_start_total.
   eapply pure_call_prefix_total;[eapply wrapper_call;eauto|].
   eapply covariance_total.
   + eapply zero_after_frame;[exact ZA|exact(ctx_frame _ _ _ _ _ C)].
   + exact I.
   + intros mr FR;apply Control.return_to_caller_total.
     pose proof(context_frame _ _ _ _ _ _ C FR)as CR.
     destruct(finish_frame _ _ _ _ _ CR)as[mf[FREE FM]].
     eapply Control.return_value_total with(res:=Vsingle ActualResult)(mf:=mf);[reflexivity|exact FREE|].
     apply END;exact FM.
Qed.
Theorem entry_total:forall args m,ValidInputs args m->
 Total.total QE.ge(fun v mf=>v=Vsingle ActualResult/\Frame m mf)(QE.entry args m).
Proof.
 intros args m[p[ARGS[b[ofs[PTR[BOUND[PERM LOAD]]]]]]];subst args p.
 eapply wrapper_total.
 - exists b,ofs;auto.
 - intros mf FM;constructor;split;[reflexivity|exact FM].
Qed.
Lemma total_returns:forall ge Q s,Total.total ge Q s->
 exists t v mf,star Csem.step ge s t(Returnstate v Kstop mf)/\Q v mf.
Proof.
 intros ge Q s T;induction T.
 - exists E0,v,m;split;[constructor|exact H].
 - destruct H as[t[next ST]].
   destruct(H1 t next ST)as[tr[v[mf[PATH POST]]]].
   exists(t++tr),v,mf;split;[eapply star_step;[exact ST|exact PATH|reflexivity]|exact POST].
Qed.
Print Assumptions entry_total.
Print Assumptions total_returns.
''')
(d/'checker.py').write_text((Path('paparazzi/models/float_quat_comp_inv_norm_shortest/rocq/support/checker.py')).read_text().replace('FiveQuatCompInv','FiveVariance').replace("'goal':'AllSuccessorsTerminate'","'goal':'AllSuccessorsTerminate'").replace("{'name':'termination','ns':'FiveVarianceTerminationAttempt001','spec':'FiveVarianceTermination.Spec','proof':'FiveVarianceTerminationAttempt001.Proof','goal':'AllSuccessorsTerminate','theorem':'all_successors_terminate'}", "{'name':'termination','ns':'FiveVarianceTerminationAttempt001','spec':'FiveVarianceTermination.Spec','proof':'FiveVarianceTerminationAttempt001.Proof','goal':'AllSuccessorsTerminate','theorem':'all_successors_terminate'},\n {'name':'zero_variance_refutation','ns':'FiveVarianceRefutationAttempt001','spec':'FiveVarianceRefutation.Spec','proof':'FiveVarianceRefutationAttempt001.Proof','goal':'ZeroVarianceRefutation','theorem':'zero_variance_refutation'}"))
proofs={
'no_error':"""From FiveVarianceNoError Require Import Spec.
From FiveVarianceProof Require Import Entry Witness.
From PprzTrigRelationSupport Require Import Total.
Theorem no_error:Spec.NoError.
Proof. intros args m PRE;apply(Total.total_no_error _ (fun v mf=>v=Values.Vsingle Domain.ActualResult/\\Memory.Frame m mf));apply entry_total;exact PRE. Qed.
Theorem domain_inhabited:exists args m,Domain.ValidInputs args m.
Proof. exact Witness.domain_inhabited. Qed.
Print Assumptions no_error.
Print Assumptions domain_inhabited.
""",
'termination':"""From FiveVarianceTermination Require Import Spec.
From FiveVarianceProof Require Import Entry.
From PprzTrigRelationSupport Require Import Total.
Theorem all_successors_terminate:Spec.AllSuccessorsTerminate.
Proof. intros args m PRE;apply(Total.total_termination _ (fun v mf=>v=Values.Vsingle Domain.ActualResult/\\Memory.Frame m mf));apply entry_total;exact PRE. Qed.
Print Assumptions all_successors_terminate.
""",
'zero_variance_refutation':"""From compcert Require Import Values.
From FiveVarianceRefutation Require Import Spec.
From FiveVarianceProof Require Import Domain Entry.
From PprzTrigRelationSupport Require Import Total.
Theorem zero_variance_refutation:Spec.ZeroVarianceRefutation.
Proof.
 intros args m PRE;pose proof(entry_total args m PRE)as T;split.
 - destruct(total_returns _ _ _ T)as[tr[v[mf[PATH[EQ FRAME]]]]];subst v;exists tr,mf;exact PATH.
 - intros tr v mf PATH;split.
   + exact(proj1(Total.total_result _ _ _ _ _ _ T PATH)).
   + split;[exact actual_nan|exact actual_not_zero].
Qed.
Print Assumptions zero_variance_refutation.
"""}
for name,src in proofs.items():
 p=d.parent/name/'attempts/001';p.mkdir(parents=True)
 (p/'Proof.v').write_text(src)
 (p/'check.py').write_text("#!/usr/bin/env python3\nfrom pathlib import Path\nimport sys\nsys.path.insert(0,str(Path(__file__).resolve().parents[3]/'support'))\nfrom checker import main\nif __name__=='__main__':main('"+name+"')\n")
print('Actual wrapper call and exact frozen-goal attempts authored.')
