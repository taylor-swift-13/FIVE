From Stdlib Require Import ZArith.
From compcert Require Import Values Memory Ctypes Csyntax Csem Cstrategy.
From PprzTrigRelationSupport Require Import BranchPure.
From StabCbmcAttempt001 Require Import FullMathGuards.

Lemma full_math_pure_lred_context ge e m a a' m' to C:
 Csem.context LV to C->branch_simple a=true->full_math_guarded ge e m(C a)->
 lred ge e a m a' m'->m'=m /\full_math_guarded ge e m(C a').
Proof.
 intros CTX SA MATH RED.
 assert(GA:full_math_guarded ge e m a)by(eapply(proj1 full_general_math_context_hole);eauto).
 destruct(branch_lred ge e a m a' m' SA RED)as[MM[TY[SB EQ]]];subst m';split;[reflexivity|].
 eapply(proj1 full_general_math_context_replace);[exact CTX|exact MATH|symmetry;exact TY|exact EQ|].
 exact(full_math_lred ge e a m a' m SA GA RED).
Qed.
Lemma full_math_pure_rred_context ge e m a a' m' t to C:
 Csem.context RV to C->branch_simple a=true->full_math_guarded ge e m(C a)->
 rred ge a m t a' m'->m'=m /\t=Events.E0 /\full_math_guarded ge e m(C a').
Proof.
 intros CTX SA MATH RED.
 assert(GA:full_math_guarded ge e m a)by(eapply(proj1 full_general_math_context_hole);eauto).
 destruct(branch_rred ge e a m t a' m' SA RED)as[MM[TT[TY[SB EQ]]]];subst m';split;[reflexivity|];split;[exact TT|].
 eapply(proj1 full_general_math_context_replace);[exact CTX|exact MATH|symmetry;exact TY|exact EQ|].
 exact(full_math_rred ge e a m t a' m SA GA RED).
Qed.
Print Assumptions full_math_pure_lred_context.
Print Assumptions full_math_pure_rred_context.

(** Lvalue reduction is pure even when the selected original field expression
    is outside BranchPure.branch_simple's intentionally narrower fragment. *)
Lemma full_lred_branch_eq ge e a m a' m':
 lred ge e a m a' m'->m'=m /\typeof a'=typeof a /\branch_eq ge e m LV a a'.
Proof.
 intros RED;inversion RED;subst;cbn[branch_eq branch_lval branch_rval];repeat split;auto;
 try rewrite H;try rewrite H0;try rewrite H1;try rewrite H2;try rewrite Coqlib.dec_eq_true;auto.
 all:cbn[typeof];try rewrite H;try rewrite H0;try rewrite H1;try rewrite H2;try rewrite Coqlib.dec_eq_true;auto.
Qed.
Lemma full_math_lred_context ge e m a a' m' to C:
 Csem.context LV to C->full_math_guarded ge e m(C a)->
 lred ge e a m a' m'->m'=m /\full_math_guarded ge e m(C a').
Proof.
 intros CTX MATH RED.
 destruct(full_lred_branch_eq ge e a m a' m' RED)as[MM[TY EQ]];subst m';split;[reflexivity|].
 eapply(proj1 full_general_math_context_replace);[exact CTX|exact MATH|symmetry;exact TY|exact EQ|].
 inversion RED;subst;exact I.
Qed.
From PprzTrigRelationSupport Require Import PlainCore PureProgress.
From compcert Require Import Cexec Events.
Lemma full_simple_rred_branch_eq ge e a m t a' m':
 simple a=true->rred ge a m t a' m'->
 m'=m /\t=Events.E0 /\typeof a'=typeof a /\branch_eq ge e m RV a a'.
Proof.
 intros PURE RED;inversion RED;subst;cbn[Cstrategy.simple]in PURE;core_unpack;try discriminate;
 cbn[branch_eq branch_rval branch_lval];repeat split;auto;try rewrite H;auto.
 - eapply PlainCore.deref_loc_silent;eauto.
 - assert(T:t=Events.E0)by(eapply PlainCore.deref_loc_silent;eauto);subst t.
   rewrite Coqlib.dec_eq_true.
   rewrite(Cexec.do_deref_loc_complete ge branch_world ty m' b ofs bf branch_world Events.E0 v H (Determinism.possible_trace_nil _));reflexivity.
Qed.
Lemma full_math_simple_rred_context ge e m a a' m' t to C:
 Csem.context RV to C->simple a=true->full_math_guarded ge e m(C a)->
 rred ge a m t a' m'->m'=m /\t=Events.E0 /\full_math_guarded ge e m(C a').
Proof.
 intros CTX SIMPLE MATH RED.
 destruct(full_simple_rred_branch_eq ge e a m t a' m' SIMPLE RED)as[MM[TT[TY EQ]]];subst m';split;[reflexivity|];split;[exact TT|].
 eapply(proj1 full_general_math_context_replace);[exact CTX|exact MATH|symmetry;exact TY|exact EQ|].
 inversion RED;subst;cbn[Cstrategy.simple]in SIMPLE;core_unpack;try discriminate;exact I.
Qed.
Print Assumptions full_math_lred_context.
Print Assumptions full_math_simple_rred_context.
