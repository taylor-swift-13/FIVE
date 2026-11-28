(** A finite, callback-free replay certificate for the original CompCert Csem.
    This proves existence of the selected prefix only, not universal safety or
    all-successor termination.  No external call is executed by this driver. *)
From Stdlib Require Import List String Bool.
From compcert Require Import AST Values Memory Events Globalenvs Determinism
  Ctypes Csyntax Csem Cexec Smallstep.
From FiveShared.pure_semantics Require Import SemanticsSupport.
Import ListNotations.

Definition no_external
  (_: string) (_: signature) (_: Senv.t) (_: world)
  (_: list val) (_: mem): option (world * trace * val * mem) := None.
Definition quiet_world: world :=
  World (fun _ _ => None) (fun _ _ _ => None) (fun _ _ _ _ => None).

Definition callback_freeb (s: Csem.state): bool :=
  match s with
  | ExprState _ a _ _ _ => no_builtin a
  | Callstate (External _ _ _ _) _ _ _ => false
  | _ => true
  end.
Definition nonstuckb (s: Csem.state): bool :=
  match s with Stuckstate => false | _ => true end.

Lemma callback_freeb_sound: forall s,
  callback_freeb s = true -> callback_free_state s.
Proof.
  intros s; destruct s; cbn [callback_freeb callback_free_state];
  try tauto. destruct fd; cbn; tauto || discriminate.
Qed.
Lemma nonstuckb_sound: forall s,
  nonstuckb s = true -> s <> Stuckstate.
Proof. destruct s; cbn [nonstuckb]; congruence. Qed.

Definition first_silent_successor (ge: genv) (s: Csem.state): option Csem.state :=
  if callback_freeb s then
    match Cexec.do_step ge no_external no_external quiet_world s with
    | TR _ [] next :: _ => if nonstuckb next then Some next else None
    | _ => None
    end
  else None.

Lemma first_silent_successor_sound: forall ge s next,
  first_silent_successor ge s = Some next -> Csem.step ge s E0 next.
Proof.
  intros ge s next RUN; unfold first_silent_successor in RUN.
  destruct (callback_freeb s) eqn:CB; try discriminate.
  destruct (Cexec.do_step ge no_external no_external quiet_world s)
    as [|[rule tr target] rest] eqn:STEPS; try discriminate.
  destruct tr as [|event tr]; try discriminate.
  destruct (nonstuckb target) eqn:NS; try discriminate.
  inversion RUN; subst next.
  assert (IN: In (TR rule E0 target)
    (Cexec.do_step ge no_external no_external quiet_world s)).
  { rewrite STEPS; cbn; auto. }
  destruct (pure_do_step_sound ge no_external no_external quiet_world
    s rule E0 target (callback_freeb_sound s CB) IN) as [OK|[_ [BAD _]]].
  - exact OK.
  - exfalso; exact (nonstuckb_sound target NS BAD).
Qed.

Fixpoint drive (ge: genv) (fuel: nat) (stop: Csem.state -> bool) (s: Csem.state):
  option Csem.state :=
  if stop s then Some s else
    match fuel with
    | O => None
    | S n =>
      match first_silent_successor ge s with
      | Some next => drive ge n stop next
      | None => None
      end
    end.

Theorem drive_sound: forall ge fuel stop s final,
  drive ge fuel stop s = Some final ->
  star Csem.step ge s E0 final.
Proof.
  intros ge fuel; induction fuel as [|fuel IH]; intros stop s final RUN;
    cbn [drive] in RUN; destruct (stop s) eqn:STOP.
  - inversion RUN; apply star_refl.
  - discriminate.
  - inversion RUN; apply star_refl.
  - destruct (first_silent_successor ge s) as [next|] eqn:NEXT;
      try discriminate.
    eapply star_step.
    + exact (first_silent_successor_sound ge s next NEXT).
    + eapply IH; exact RUN.
    + reflexivity.
Qed.

Lemma drive_stops: forall ge fuel stop s final,
  drive ge fuel stop s = Some final -> stop final = true.
Proof.
  intros ge fuel; induction fuel as [|fuel IH]; intros stop s final RUN;
    cbn [drive] in RUN; destruct (stop s) eqn:STOP.
  - inversion RUN; subst; exact STOP.
  - discriminate.
  - inversion RUN; subst; exact STOP.
  - destruct (first_silent_successor ge s) as [next|] eqn:NEXT;
      try discriminate. eapply IH; exact RUN.
Qed.

Print Assumptions drive_sound.
Print Assumptions drive_stops.
