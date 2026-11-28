From Stdlib Require Import List ZArith Lia.
From compcert Require Import AST Integers Floats Values Memory Events Globalenvs Ctypes Csyntax Csem Smallstep.
From FiveShared.verification Require Import Obligations.
From FiveKalmanNoError Require Import Spec.
Import ListNotations.
Open Scope Z_scope.

(** A constructive nonvacuity check for the frozen caller condition.
    This lemma is not the requested whole-call safety theorem. *)
Lemma fill_singles : forall (n:nat) m b lo,
  Mem.range_perm m b lo (lo+4*Z.of_nat n) Cur Writable ->
  (4 | lo) ->
  exists m',
    (forall b' ofs k p, Mem.perm m' b' ofs k p <-> Mem.perm m b' ofs k p) /\
    initialized_singles m' b lo (Z.of_nat n) /\
    (forall b' chunk ofs, b' <> b -> Mem.load chunk m' b' ofs = Mem.load chunk m b' ofs).
Proof.
  induction n as [|n IH]; intros m b lo RP AL.
  - exists m. split; [tauto|]. split.
    + intros i Hi. simpl in Hi. lia.
    + reflexivity.
  - assert (RPn: Mem.range_perm m b lo (lo+4*Z.of_nat n) Cur Writable).
    { intros ofs Ho. apply RP. rewrite Nat2Z.inj_succ. lia. }
    destruct (IH m b lo RPn AL) as [m1 [PER [INIT FRAME]]].
    assert (VA:Mem.valid_access m1 Mfloat32 b (lo+4*Z.of_nat n) Writable).
    { split.
      - intros ofs Ho. apply (proj2 (PER b ofs Cur Writable)). apply RP.
        change (lo+4*Z.of_nat n <= ofs < lo+4*Z.of_nat n+4) in Ho.
        rewrite Nat2Z.inj_succ. lia.
      - change (4 | lo+4*Z.of_nat n).
        destruct AL as [q Hq]. exists (q+Z.of_nat n). lia. }
    destruct (Mem.valid_access_store m1 Mfloat32 b (lo+4*Z.of_nat n)
      (Vsingle Float32.zero) VA) as [m2 STORE].
    exists m2. split.
    + intros b' ofs k p. split; intro H.
      * apply (proj1 (PER b' ofs k p)). eapply Mem.perm_store_2; eauto.
      * eapply Mem.perm_store_1; eauto. apply (proj2 (PER b' ofs k p)); auto.
    + split.
      * intros i Hi. rewrite Nat2Z.inj_succ in Hi.
        destruct (Z.eq_dec i (Z.of_nat n)) as [E|NE].
        -- subst i. exists Float32.zero.
           rewrite (Mem.load_store_same _ _ _ _ _ _ STORE). reflexivity.
        -- destruct (INIT i ltac:(lia)) as [f LOAD]. exists f.
           rewrite (Mem.load_store_other _ _ _ _ _ _ STORE Mfloat32 b (lo+4*i)).
           ++ exact LOAD.
           ++ right; left. change (lo+4*i+4 <= lo+4*Z.of_nat n). lia.
      * intros b' chunk ofs NE.
        rewrite (Mem.load_store_other _ _ _ _ _ _ STORE chunk b' ofs) by (left; auto).
        apply FRAME; auto.
Qed.

(** At an actual external Callstate the original Csem rule needs an actual
    external_call derivation. Caller memory permissions do not replace it. *)
Theorem external_call_error_iff ge ef tys ret cc args k m :
  source_error ge (Callstate (External ef tys ret cc) args k m) <->
  (forall t v m', ~ external_call ef (Genv.to_senv ge) args m t v m').
Proof.
  split.
  - intros [_ NS] t v m' EX.
    apply (NS t (Returnstate v k m')). right. constructor. exact EX.
  - intro ABS. split.
    + intros [v [m' EQ]]. discriminate.
    + intros t s [E|S]; [inversion E|].
      inversion S; subst. eapply ABS; eauto.
Qed.

Theorem reachable_unimplemented_external_refutes_safety ge initial tr ef tys ret cc args k m :
  star Csem.step ge initial tr (Callstate (External ef tys ret cc) args k m) ->
  (forall t v m', ~ external_call ef (Genv.to_senv ge) args m t v m') ->
  ~ no_error ge initial.
Proof.
  intros REACH ABS SAFE. apply (SAFE tr _ REACH).
  apply external_call_error_iff. exact ABS.
Qed.

Theorem caller_precondition_is_inhabited : exists args m, typed_arguments args m.
Proof.
  destruct (Mem.alloc Mem.empty 0 608) as [mk bk] eqn:AK.
  destruct (Mem.alloc mk 0 12) as [ms bs] eqn:AS.
  assert (NE:bk <> bs).
  { intro E. subst bs.
    apply (Mem.fresh_block_alloc _ _ _ _ _ AS).
    exact (Mem.valid_new_block _ _ _ _ _ AK). }
  assert (RK:Mem.range_perm ms bk 0 (0+4*Z.of_nat 152) Cur Writable).
  { intros ofs Ho. eapply Mem.perm_alloc_1; eauto.
    eapply Mem.perm_implies.
    - eapply Mem.perm_alloc_2; eauto.
    - constructor. }
  destruct (fill_singles 152 ms bk 0 RK ltac:(exists 0; lia)) as [m1 [PK [IK FK]]].
  assert (RS:Mem.range_perm m1 bs 0 (0+4*Z.of_nat 3) Cur Writable).
  { intros ofs Ho. apply (proj2 (PK bs ofs Cur Writable)).
    eapply Mem.perm_implies.
    - eapply Mem.perm_alloc_2; eauto.
    - constructor. }
  destruct (fill_singles 3 m1 bs 0 RS ltac:(exists 0; lia)) as [m2 [PS [IS FS]]].
  exists [Vptr bk Ptrofs.zero; Vptr bs Ptrofs.zero; Vint Int.zero],m2.
  exists bk,bs,Ptrofs.zero,Ptrofs.zero,Int.zero.
  split; [reflexivity|]. split; [exact NE|].
  split; [vm_compute; reflexivity|].
  split; [vm_compute; congruence|].
  split; [vm_compute; congruence|]. split.
  - rewrite Ptrofs.unsigned_zero. intros ofs Ho.
    apply (proj2 (PS bk ofs Cur Writable)).
    apply (proj2 (PK bk ofs Cur Writable)). apply RK. simpl. lia.
  - split.
    + rewrite Ptrofs.unsigned_zero. intros ofs Ho.
      eapply Mem.perm_implies.
      * apply (proj2 (PS bs ofs Cur Writable)). apply RS. simpl. lia.
      * constructor.
    + split.
      * rewrite Ptrofs.unsigned_zero. intros i Hi. destruct (IK i Hi) as [f LF].
        exists f. rewrite FS by exact NE. exact LF.
      * rewrite Ptrofs.unsigned_zero. exact IS.
Qed.

(** The requested statement remains unchanged and open. The generated TU
    contains EF_external fabsf and EF_external float_mat_invert. No assumed
    progress, output initialization or source correspondence is introduced. *)
Goal FiveKalmanNoError.Spec.Goal.
Proof.
  unfold FiveKalmanNoError.Spec.Goal.
  unfold FiveKalmanSpeed.proof.Obligations.no_error_goal.
  intros args m PRE.
Abort.

Print Assumptions caller_precondition_is_inhabited.
Print Assumptions external_call_error_iff.
Print Assumptions reachable_unimplemented_external_refutes_safety.
