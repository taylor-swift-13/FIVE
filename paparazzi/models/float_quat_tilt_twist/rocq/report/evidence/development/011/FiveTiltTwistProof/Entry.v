From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers AST Values Memory Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Fields Algebra Body.
Import ListNotations. Local Open Scope nat_scope.
Module QS:=FiveTiltTwist.Source.
Module QE:=FiveTiltTwist.Execution.
Local Transparent QE.ge.
Definition argtypes(xs:Inputs):=map(fun _=>qptr)xs.
Fixpoint arguments(xs:Inputs):exprlist:=
 match xs with []=>Enil|(id,_)::rest=>Econs(readptr id)(arguments rest)end.
Fixpoint literals(xs:Inputs):exprlist:=
 match xs with []=>Enil|(_, (b,p))::rest=>Econs(Eval(Vptr b p)qptr)(literals rest)end.
Definition call_type xs:=Tfunction(argtypes xs)tvoid cc_default.
Definition rf fid xs:=Evalof(Evar fid(call_type xs))(call_type xs).
Definition call_expr fid xs:=Ecall(rf fid xs)(arguments xs)tvoid.
Lemma arguments_simple:forall xs,CallPrefix.simple_args(arguments xs)=true.
Proof. induction xs as[|[id[b p]]xs IH];cbn;auto. Qed.
Lemma arguments_eval:forall xs e m,Rep e m xs->
 CallPrefix.pure_args QE.ge e m(arguments xs)=Some(literals xs).
Proof.
 induction xs as[|[id[b p]]xs IH];intros e m R;[reflexivity|].
 destruct(R id b p ltac:(left;reflexivity))as[bp[LOOK PTR]].
 cbn[arguments literals CallPrefix.pure_args].
 rewrite(ptr_read _ _ _ _ _ _ LOOK PTR),IH;[reflexivity|].
 intros id' b' p' IN;apply R;right;exact IN.
Qed.
Lemma arguments_cast:forall xs m,cast_arguments m(literals xs)(argtypes xs)(vals xs).
Proof. induction xs as[|[id[b p]]xs IH];intros;cbn[literals argtypes vals];constructor;[reflexivity|apply IH]. Qed.
Lemma global_read:forall e m fid xs blk,
 e!fid=None->Genv.find_symbol QE.ge fid=Some blk->
 pure_rval QE.ge e m(rf fid xs)=Some(Vptr blk Ptrofs.zero).
Proof.
 intros;unfold rf;cbn[pure_rval pure_lval];rewrite H,H0;repeat rewrite dec_eq_true;reflexivity.
Qed.
Lemma pure_void_call:forall e m fid xs blk f,
 Rep e m xs->e!fid=None->Genv.find_symbol QE.ge fid=Some blk->
 Genv.find_funct QE.ge(Vptr blk Ptrofs.zero)=Some(Internal f)->
 type_of_fundef(Internal f)=call_type xs->
 CallPrefix.pure_call QE.ge e m(call_expr fid xs)(Internal f)(vals xs)tvoid.
Proof.
 intros e m fid xs blk f REP NONE SYMBOL FIND TYPE.
 exists(rf fid xs),(arguments xs),(Vptr blk Ptrofs.zero),(literals xs).
 split;[reflexivity|];split;[reflexivity|];split;[apply arguments_simple|];split.
 - apply global_read;assumption.
 - split;[apply arguments_eval;exact REP|].
   eapply red_call with(tyargs:=argtypes xs)(tyres:=tvoid)(cconv:=cc_default);try reflexivity;[exact FIND|apply arguments_cast|exact TYPE].
Qed.
Lemma local_none:forall original e m xs target fid,
 Context original e m xs target->~In fid(map fst xs)->e!fid=None.
Proof.
 intros original e m xs target fid C N;apply(loc_none _ _ _ _ (ctx_locals _ _ _ _ _ C)).
 rewrite vars_names;exact N.
Qed.
Lemma rep_subset:forall e m xs ys,Rep e m xs->incl ys xs->Rep e m ys.
Proof. intros e m xs ys R IN id b p H;apply R;apply IN;exact H. Qed.
Lemma void_call_total:forall original e m xs target Q f k a callee args,
 Context original e m xs target->
 CallPrefix.pure_call QE.ge e m a callee args tvoid->
 (forall base,is_call_cont base->
  (forall mf,Except m target mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
  Total.total QE.ge Q(Callstate callee args base m))->
 (forall mf,Context original e mf xs target->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo a)k e m).
Proof.
 intros original e m xs target Q f k a callee args C PC CALL END.
 apply Control.do_total;eapply CallPrefix.pure_call_prefix_total;[exact PC|].
 apply CALL;[exact I|];intros mf FR.
 apply Control.return_to_caller_total;apply Control.do_value_total.
 apply END;eapply context_after_call;eauto.
Qed.
Lemma entry_body:forall bo po ba pa bb pb,
 fn_body QS.f_float_quat_inv_comp_norm_shortest=
 Ssequence(Sdo(call_expr QS._float_quat_inv_comp(comp_inputs bo po ba pa bb pb)))
 (Ssequence(Sdo(call_expr QS._float_quat_wrap_shortest[(QS._b2c,(bo,po))]))
 (Sdo(call_expr QS._float_quat_normalize[(QS._b2c,(bo,po))]))).
Proof. reflexivity. Qed.
Lemma output_rep:forall original e m bo po ba pa bb pb,
 Context original e m(comp_inputs bo po ba pa bb pb)bo->
 Rep e m[(QS._b2c,(bo,po))].
Proof. intros;eapply rep_subset;[eapply ctx_rep;eauto|intros x[EQ|BAD];[subst x;left;reflexivity|contradiction]]. Qed.
Lemma output_object:forall original e m bo po ba pa bb pb,
 Context original e m(comp_inputs bo po ba pa bb pb)bo->QMemory m bo po.
Proof. intros;eapply ctx_objects;[exact H|left;reflexivity]. Qed.
Theorem chain_total:forall original bo po ba pa bb pb,
 QMemory original bo po->QMemory original ba pa->QMemory original bb pb->
 forall Q base,is_call_cont base->
 (forall mf,Except original bo mf->Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_inv_comp_norm_shortest)[Vptr bo po;Vptr ba pa;Vptr bb pb]base original).
Proof.
 intros original bo po ba pa bb pb O A B Q base BASE END.
 assert(OB:Objects original(comp_inputs bo po ba pa bb pb)).
 { intros id b p[EQ|[EQ|[EQ|BAD]]];try contradiction;inversion EQ;subst;assumption. }
 destruct(initial_context original(comp_inputs bo po ba pa bb pb)bo OB(q_valid _ _ _ O)
 ltac:(vm_compute;repeat constructor;simpl;intuition discriminate))as[e[ma[m[AL[BIND C]]]]].
 eapply Control.internal_function_total with(e:=e)(m1:=ma)(m2:=m).
 - vm_compute;repeat constructor;simpl;intuition discriminate.
 - exact AL.
 - exact BIND.
 - rewrite(entry_body bo po ba pa bb pb);apply Control.sequence_total.
   eapply void_call_total with(callee:=Internal QS.f_float_quat_inv_comp)(args:=[Vptr bo po;Vptr ba pa;Vptr bb pb]).
   + exact C.
   + eapply pure_void_call with(blk:=60%positive).
     * exact(ctx_rep _ _ _ _ _ C).
     * eapply local_none;[exact C|vm_compute;intuition discriminate].
     * reflexivity.
     * reflexivity.
     * reflexivity.
   + intros callbase CALLBASE CALLEND;eapply comp_total.
     * eapply output_object;exact C.
     * eapply ctx_objects;[exact C|right;left;reflexivity].
     * eapply ctx_objects;[exact C|right;right;left;reflexivity].
     * exact CALLBASE.
     * exact CALLEND.
   + intros m1 C1;apply Control.skip_sequence_total;apply Control.sequence_total.
     eapply void_call_total with(callee:=Internal QS.f_float_quat_wrap_shortest)(args:=[Vptr bo po]).
     * exact C1.
     * eapply pure_void_call with(blk:=61%positive).
       -- eapply output_rep;exact C1.
       -- eapply local_none;[exact C1|vm_compute;intuition discriminate].
       -- reflexivity.
       -- reflexivity.
       -- reflexivity.
     * intros callbase CALLBASE CALLEND;eapply wrap_total;[eapply output_object;exact C1|exact CALLBASE|exact CALLEND].
     * intros m2 C2;apply Control.skip_sequence_total.
       eapply void_call_total with(callee:=Internal QS.f_float_quat_normalize)(args:=[Vptr bo po]).
       -- exact C2.
       -- eapply pure_void_call with(blk:=59%positive).
          ++ eapply output_rep;exact C2.
          ++ eapply local_none;[exact C2|vm_compute;intuition discriminate].
          ++ reflexivity.
          ++ reflexivity.
          ++ reflexivity.
       -- intros callbase CALLBASE CALLEND;eapply Body.normalize_total;[eapply output_object;exact C2|exact CALLBASE|exact CALLEND].
       -- intros mf CF;eapply finish_context;[exact CF|exact BASE|exact END].
Qed.
Print Assumptions chain_total.
