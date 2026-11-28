From Stdlib Require Import List String ZArith.
From compcert Require Import Coqlib Integers Floats AST Values Memory Events Ctypes Csyntax Csem Cexec Cstrategy Smallstep.
From FiveQuatLagrange Require Import Source Execution.
From FiveQuatLagrangeProof Require Import ClosureTermination.
From FiveGuidanceSoftwareProof Require Import FunctionEntry SourceCertificate.
From FiveGuidanceEntry Require Import BigstepSupport.
From FiveGuidanceAllOrder Require Import CallfreeExecution ContinuationLift.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations.
Module QS := FiveQuatLagrange.Source.
Module QE := FiveQuatLagrange.Execution.
Local Transparent ClosureTermination.ge.
Definition Result := SourceCertificate.source_derived_sqrt.
Lemma helper_identical : QS.f_five_sqrtf = FiveGhSpeed.Source.f_five_sqrtf.
Proof. reflexivity. Qed.
Lemma helper_layout : ValueSound.union_layout FiveGhSpeed.Source._FiveSqrtBits FiveGhSpeed.Source._f FiveGhSpeed.Source._u QE.ge.
Proof. eexists;split;[reflexivity|];split;reflexivity. Qed.
Lemma helper_size : sizeof QE.ge (Tunion FiveGhSpeed.Source._FiveSqrtBits noattr)=4%Z.
Proof. reflexivity. Qed.
Lemma helper_eval : forall m x, exists mf,
 Cstrategy.eval_funcall QE.ge m (Internal QS.f_five_sqrtf) [Vsingle x] E0 mf (Vsingle(Result x)) /\
 BigstepSupport.access_preserved m mf /\
 (forall ch b ofs,Mem.valid_block m b->Mem.load ch mf b ofs=Mem.load ch m b ofs) /\
 (forall b ofs n,Mem.valid_block m b->Mem.loadbytes mf b ofs n=Mem.loadbytes m b ofs n).
Proof. intros;rewrite helper_identical;exact(FunctionEntry.helper_funcall _ helper_layout helper_size m x). Qed.

Lemma helper_accessible : forall args m,
 Acc(FiveShared.verification.Obligations.successor QE.ge)(Callstate(Internal QS.f_five_sqrtf)args Kstop m).
Proof.
 intros;apply(ClosureTermination.T.all_successors_accessible
 ClosureTermination.ge ClosureTermination.block_cost ClosureTermination.symbol_cost
 ClosureTermination.symbol_cost_binding ClosureTermination.allowed ClosureTermination.allowed_call
 ClosureTermination.internal_body ClosureTermination.internal_env ClosureTermination.call_budget).
 split;[exists QS._five_sqrtf;cbn[QS.global_definitions In];repeat first[left;reflexivity|right]|constructor].
Qed.
Lemma stop_nostep : forall ge v m t s,~Csem.step ge(Returnstate v Kstop m)t s.
Proof. intros ge v m t s[E|S];inversion E||inversion S. Qed.

Lemma callfree_total_cont : forall ge Q base initial tw v mf,
 is_call_cont base ->
 Acc(FiveShared.verification.Obligations.successor ge)initial ->
 normal_state initial=true -> call_names initial ->
 star Csem.step ge initial tw(Returnstate v Kstop mf) ->
 Total.total ge Q(Returnstate v base mf) ->
 Total.total ge Q(plug_state base initial).
Proof.
 intros ge Q base initial tw v mf BASE ACC NORMAL NAMES PATH END.
 pose proof(all_order_normal_correspondence ge initial tw v mf NORMAL PATH)as DEN.
 assert(INV:execution_invariant ge initial).
 { split;[exact NORMAL|];split;[exact NAMES|exists(v,mf);exact DEN]. }
 clear PATH tw NORMAL NAMES.
 revert INV DEN;induction ACC as[s ACC IH];intros INV DEN.
 destruct(invariant_progress ge s INV)as[[vr[mr EQ]]|[tr[next STEP]]].
 - subst s;cbn[state_eval]in DEN;inversion DEN;subst;exact END.
 - apply Total.total_next.
   + exists tr,(plug_state base next);eapply plug_normal_step;[exact BASE|exact(proj1 INV)|exact STEP].
   + intros t nxt ST.
     assert(NF:~normal_return s).
     { intros[vr[mr EQ]];subst s;exact(stop_nostep ge vr mr tr next STEP). }
     destruct(plug_step_inverse ge base s t nxt BASE(proj1 INV)NF ST)as[raw[EQ RAW]].
     subst nxt;apply(IH raw);[exists t;exact RAW|eapply invariant_preserved;eauto|].
     exact(proj2(normal_step_forward ge s t raw(v,mf)(proj1 INV)DEN RAW)).
Qed.
Theorem helper_total : forall m x Q base,
 is_call_cont base ->
 (forall mf,BigstepSupport.access_preserved m mf ->
 (forall ch b ofs,Mem.valid_block m b->Mem.load ch mf b ofs=Mem.load ch m b ofs) ->
 (forall b ofs n,Mem.valid_block m b->Mem.loadbytes mf b ofs n=Mem.loadbytes m b ofs n) ->
 Total.total QE.ge Q(Returnstate(Vsingle(Result x))base mf)) ->
 Total.total QE.ge Q(Callstate(Internal QS.f_five_sqrtf)[Vsingle x]base m).
Proof.
 intros m x Q base BASE END;destruct(helper_eval m x)as[mf[CALL[ACCESS[LOAD BYTES]]]].
 pose proof(funcall_original_normal _ _ _ _ _ _ _ CALL)as PATH.
 change(Total.total QE.ge Q(plug_state base(Callstate(Internal QS.f_five_sqrtf)[Vsingle x]Kstop m))).
 eapply callfree_total_cont;[exact BASE|apply helper_accessible|reflexivity| |exact PATH|apply END;assumption].
 repeat constructor;cbn;intuition discriminate.
Qed.
Print Assumptions helper_total.
