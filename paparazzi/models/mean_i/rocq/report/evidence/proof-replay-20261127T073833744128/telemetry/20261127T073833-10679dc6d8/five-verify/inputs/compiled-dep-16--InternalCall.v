From Stdlib Require Import List.
From compcert Require Import Coqlib Values Memory Events Ctypes Csyntax Csem Cexec Smallstep.
From FivePaparazziUpdateMedianFilterFSupport Require Import Certified.

(** Exact internal entry: all original allocation/binding successors agree
    because CompCert's executable allocation and binding functions compute
    each relational derivation. No execution order or source body is replaced. *)
Theorem internal_call_total : forall ge f args k m e m1 m2,
 list_norepet(var_names(fn_params f)++var_names(fn_vars f)) ->
 alloc_variables ge empty_env m(fn_params f++fn_vars f)e m1 ->
 bind_parameters ge e m1(fn_params f)args m2 ->
 total ge(State f(fn_body f)k e m2) ->
 total ge(Callstate(Internal f)args k m).
Proof.
 intros ge f args k m e m1 m2 NR ALLOC BIND BODY.
 eapply total_unique;[right;eapply step_internal_function;eauto| |exact BODY].
 intros t other[ES|SS];[inversion ES|inversion SS;subst].
 match goal with A:alloc_variables _ _ _ _ ?e' ?ma|-_=>
 pose proof(Cexec.do_alloc_variables_complete _ _ _ _ _ _ A)as AA;
 pose proof(Cexec.do_alloc_variables_complete _ _ _ _ _ _ ALLOC)as AB;
 rewrite AB in AA;injection AA as EQUAL MEMORY;subst e' ma end.
 match goal with B:bind_parameters _ _ _ _ _ ?mb|-_=>
 pose proof(Cexec.sem_bind_parameters_complete _ PureDenotation.quiet_world _ _ _ _ _ B)as BA;
 pose proof(Cexec.sem_bind_parameters_complete _ PureDenotation.quiet_world _ _ _ _ _ BIND)as BB;
 rewrite BB in BA;injection BA as MEMORY;subst mb end.
 reflexivity.
Qed.
Print Assumptions internal_call_total.
