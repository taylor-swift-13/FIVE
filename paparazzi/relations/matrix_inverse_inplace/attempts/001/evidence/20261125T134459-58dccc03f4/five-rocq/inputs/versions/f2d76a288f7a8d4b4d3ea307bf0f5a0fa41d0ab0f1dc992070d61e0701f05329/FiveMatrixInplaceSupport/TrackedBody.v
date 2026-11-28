From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Smallstep.
From FiveGuidanceAllOrder Require Import PureSyntax PureDenotation AtomicDenotation CallfreeExecution PhaseComposition FactorShell.
From FiveMatInv3Case Require Import MatrixMemory.
From FivePprzFloatMatInv2d Require Import Source Execution.
From FiveInv2Case Require Import Contract Expressions BuiltinFabs Certificates Body.
From FiveMatrixInplaceSupport Require Import Contract Memory Expressions Body MathGuards Tracked Numerics.
Import ListNotations.
Local Open Scope Z_scope.
Lemma suffix_math:forall alias e m bpo bpi bd bo bi po pi me mf,
 e!Source._inv_out=Some(bpo,tptr tfloat)->e!Source._mat_in=Some(bpi,tptr tfloat)->e!Source._det=Some(bd,tfloat)->
 Mem.load Mptr m bpo 0=Some(Vptr bo po)->Mem.load Mptr m bpi 0=Some(Vptr bi pi)->Mem.load Mfloat32 m bd 0=Some(Vsingle d)->
 WriteRegion m bo po 4->Reads m bi pi 4 input->link alias bo bi po pi->bo<>bpo->bo<>bpi->bo<>bd->
 Writes m bo(Ptrofs.unsigned po)(outputs alias)me->Mem.free_list me(blocks_of_env Execution.ge e)=Some mf->
 exists P,MCP Execution.ge P(Returnstate(Vint Int.zero)Kstop mf)/\P(State Source.f_float_mat_inv_2d Suffix Kstop e m).
Proof. intros alias e m bpo bpi bd bo bi po pi me mf EO EI ED LO LI LD W RD LINK OP OPI OD WS FREE.
 unfold outputs in WS;cbn[Writes]in WS;destruct WS as[m1[S0[m2[S1[m3[S2[m4[S3 EQ]]]]]]]];subst m4.
 assert(W1:WriteRegion m1 bo po 4)by(eapply writable_store_preserved;[exact W|exact S0]).
 assert(RD1:Reads m1 bi pi 4(snapshot alias 1))by(eapply source_after_store with(k:=0%nat);eauto;lia).
 assert(LO1:Mem.load Mptr m1 bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact S0||(left;congruence));exact LO).
 assert(LI1:Mem.load Mptr m1 bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact S0||(left;congruence));exact LI).
 assert(LD1:Mem.load Mfloat32 m1 bd 0=Some(Vsingle d))by(erewrite Mem.load_store_other by(exact S0||(left;congruence));exact LD).
 assert(W2:WriteRegion m2 bo po 4)by(eapply writable_store_preserved;[exact W1|exact S1]).
 assert(RD2:Reads m2 bi pi 4(snapshot alias 2))by(eapply source_after_store with(k:=1%nat);eauto;lia).
 assert(LO2:Mem.load Mptr m2 bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LO1).
 assert(LI2:Mem.load Mptr m2 bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LI1).
 assert(LD2:Mem.load Mfloat32 m2 bd 0=Some(Vsingle d))by(erewrite Mem.load_store_other by(exact S1||(left;congruence));exact LD1).
 assert(W3:WriteRegion m3 bo po 4)by(eapply writable_store_preserved;[exact W2|exact S2]).
 assert(RD3:Reads m3 bi pi 4(snapshot alias 3))by(eapply source_after_store with(k:=2%nat);eauto;lia).
 assert(LO3:Mem.load Mptr m3 bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact S2||(left;congruence));exact LO2).
 assert(LI3:Mem.load Mptr m3 bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact S2||(left;congruence));exact LI2).
 assert(LD3:Mem.load Mfloat32 m3 bd 0=Some(Vsingle d))by(erewrite Mem.load_store_other by(exact S2||(left;congruence));exact LD2).
 assert(A0:atomic_eval Execution.ge e m(OutAssign 0)=Some(Vsingle(output alias 0),m1))by(eapply output_assign_snapshot with(k:=0%nat);eauto;lia).
 assert(A1:atomic_eval Execution.ge e m1(OutAssign 1)=Some(Vsingle(output alias 1),m2))by(eapply output_assign_snapshot with(k:=1%nat);eauto;lia).
 assert(A2:atomic_eval Execution.ge e m2(OutAssign 2)=Some(Vsingle(output alias 2),m3))by(eapply output_assign_snapshot with(k:=2%nat);eauto;lia).
 assert(A3:atomic_eval Execution.ge e m3(OutAssign 3)=Some(Vsingle(output alias 3),me))by(eapply output_assign_snapshot with(k:=3%nat);eauto;lia).

 assert(G0:atomic_math_guarded Execution.ge e m(OutAssign 0))by(eapply output_assign_guard with(alias:=alias)(k:=0%nat);eauto;lia).
 assert(G1:atomic_math_guarded Execution.ge e m1(OutAssign 1))by(eapply output_assign_guard with(alias:=alias)(k:=1%nat);eauto;lia).
 assert(G2:atomic_math_guarded Execution.ge e m2(OutAssign 2))by(eapply output_assign_guard with(alias:=alias)(k:=2%nat);eauto;lia).
 assert(G3:atomic_math_guarded Execution.ge e m3(OutAssign 3))by(eapply output_assign_guard with(alias:=alias)(k:=3%nat);eauto;lia).
 destruct(return_mc Execution.ge Source.f_float_mat_inv_2d e me(Vint Int.zero)tint(Vint Int.zero)mf ltac:(reflexivity)FREE)as[P[C PI]].
 change(P(State Source.f_float_mat_inv_2d Return0 Kstop e me))in PI.
 destruct(assign_then_mc Execution.ge Source.f_float_mat_inv_2d e Kstop(OutAssign 3)Return0 m3(Vsingle(output alias 3))me P _ ltac:(vm_compute;reflexivity)A3 G3 C PI)as[P3[C3 I3]].
 destruct(assign_then_mc Execution.ge Source.f_float_mat_inv_2d e Kstop(OutAssign 2)(Ssequence(Sdo(OutAssign 3))Return0)m2(Vsingle(output alias 2))m3 P3 _ ltac:(vm_compute;reflexivity)A2 G2 C3 I3)as[P2[C2 I2]].
 destruct(assign_then_mc Execution.ge Source.f_float_mat_inv_2d e Kstop(OutAssign 1)(Ssequence(Sdo(OutAssign 2))(Ssequence(Sdo(OutAssign 3))Return0))m1(Vsingle(output alias 1))m2 P2 _ ltac:(vm_compute;reflexivity)A1 G1 C2 I2)as[P1[C1 I1]].
 destruct(assign_then_mc Execution.ge Source.f_float_mat_inv_2d e Kstop(OutAssign 0)(Ssequence(Sdo(OutAssign 1))(Ssequence(Sdo(OutAssign 2))(Ssequence(Sdo(OutAssign 3))Return0)))m(Vsingle(output alias 0))m1 P1 _ ltac:(vm_compute;reflexivity)A0 G0 C1 I1)as[P0[C0 I0]].
 exists P0;split;[exact C0|exact I0]. Qed.
Theorem body_math:forall alias e m bpo bpi bd bo bi po pi md me mf,
 e!Source._inv_out=Some(bpo,tptr tfloat)->e!Source._mat_in=Some(bpi,tptr tfloat)->e!Source._det=Some(bd,tfloat)->e!Source.___builtin_fabsf=None->
 Mem.load Mptr m bpo 0=Some(Vptr bo po)->Mem.load Mptr m bpi 0=Some(Vptr bi pi)->WriteRegion m bo po 4->Reads m bi pi 4 input->
 link alias bo bi po pi->bo<>bpo->bo<>bpi->bo<>bd->bi<>bd->bpo<>bd->bpi<>bd->
 Mem.store Mfloat32 m bd 0(Vsingle d)=Some md->Writes md bo(Ptrofs.unsigned po)(outputs alias)me->Mem.free_list me(blocks_of_env Execution.ge e)=Some mf->
 exists P,MCP Execution.ge P(Returnstate(Vint Int.zero)Kstop mf)/\P(State Source.f_float_mat_inv_2d(fn_body Source.f_float_mat_inv_2d)Kstop e m).
Proof. intros alias e m bpo bpi bd bo bi po pi md me mf EO EI ED EG LO LI W RD LINK OP OPI OD ID PD PID SD WR FREE.
 assert(LOD:Mem.load Mptr md bpo 0=Some(Vptr bo po))by(erewrite Mem.load_store_other by(exact SD||(left;exact PD));exact LO).
 assert(LID:Mem.load Mptr md bpi 0=Some(Vptr bi pi))by(erewrite Mem.load_store_other by(exact SD||(left;exact PID));exact LI).
 assert(LDD:Mem.load Mfloat32 md bd 0=Some(Vsingle d))by(erewrite Mem.load_store_same by exact SD;reflexivity).
 assert(WD:WriteRegion md bo po 4)by(eapply writable_store_preserved;eauto).
 assert(RDD:Reads md bi pi 4 input)by(eapply reads_store_preserved;[exact RD|exact ID|exact SD]).
 assert(DA:atomic_eval Execution.ge e m DetAssign=Some(Vsingle d,md))by(pose proof(determinant_assign e m bpi bd bi pi input md EI ED LI RD ltac:(rewrite det_exact;exact SD))as A;rewrite det_exact in A;exact A).
 assert(DG:atomic_math_guarded Execution.ge e m DetAssign)by(eapply determinant_assign_guard;eauto).
 destruct(suffix_math alias e md bpo bpi bd bo bi po pi me mf EO EI ED LOD LID LDD WD RDD LINK OP OPI OD WR FREE)as[P[C PI]].
 destruct(skipseq_mc_prefix Execution.ge Source.f_float_mat_inv_2d Suffix Kstop e md P _ C PI)as[PS[CS IS]].
 pose proof(mc_prepend Execution.ge PS _ _ _(if_value_unique Execution.ge Source.f_float_mat_inv_2d(Vint Int.zero)tint Return1 Sskip(Kseq Suffix Kstop)e md false(zero_bool md))ltac:(exact I)CS IS)as LIT.
 assert(FEV:atomic_eval Execution.ge e md FixedGuard=Some(Vint Int.zero,md)).
 { rewrite atomic_eval_simple by(vm_compute;reflexivity);rewrite fixed_guard_value;reflexivity. }
 assert(FG:atomic_math_guarded Execution.ge e md FixedGuard)by(split;[apply fixed_compare_guard|exact I]).
 destruct(atomic_mc_prefix Execution.ge Source.f_float_mat_inv_2d e(Kifthenelse Return1 Sskip(Kseq Suffix Kstop))FixedGuard md(Vint Int.zero)md _ _ ltac:(vm_compute;reflexivity)FEV FG LIT(or_introl eq_refl))as[Q[CQ IQ]].
 assert(FC:MCP Execution.ge(BuiltinFabs.phase e Source.f_float_mat_inv_2d(Kseq Suffix Kstop)Return1 Sskip Source.___builtin_fabsf Source._det fabs_block bd d md)(BuiltinFabs.target e Source.f_float_mat_inv_2d(Kseq Suffix Kstop)Return1 Sskip d md)).
 { split;[eapply BuiltinFabs.phase_certificate;eauto using fabs_symbol,fabs_find|intros st H;eapply fabs_phase_guard;exact H]. }
 assert(QF:Q(BuiltinFabs.target e Source.f_float_mat_inv_2d(Kseq Suffix Kstop)Return1 Sskip d md))by exact IQ.
 pose proof(mc_join Execution.ge _ Q _ _ FC CQ QF)as JOIN.
 assert(PH:BuiltinFabs.phase e Source.f_float_mat_inv_2d(Kseq Suffix Kstop)Return1 Sskip Source.___builtin_fabsf Source._det fabs_block bd d md(ExprState Source.f_float_mat_inv_2d(compare_abs CallAbs)(Kifthenelse Return1 Sskip(Kseq Suffix Kstop))e md))by(left;exists Rvar,Rvar;reflexivity).
 pose proof(mc_prepend Execution.ge _ _ _ _(if_unique Execution.ge Source.f_float_mat_inv_2d(compare_abs CallAbs)Return1 Sskip(Kseq Suffix Kstop)e md)ltac:(exact I)JOIN(or_introl PH))as IF.
 destruct(seq_mc_prefix Execution.ge Source.f_float_mat_inv_2d(Sifthenelse(compare_abs CallAbs)Return1 Sskip)Suffix Kstop e md _ _ IF(or_introl eq_refl))as[REST[CR IR]].
 destruct(skipseq_mc_prefix Execution.ge Source.f_float_mat_inv_2d Rest Kstop e md REST _ CR IR)as[SKIP[CK IK]].
 destruct(do_mc_prefix Execution.ge Source.f_float_mat_inv_2d e(Kseq Rest Kstop)DetAssign m(Vsingle d)md SKIP _ ltac:(vm_compute;reflexivity)DA DG CK IK)as[DO[CD IDO]].
 destruct(seq_mc_prefix Execution.ge Source.f_float_mat_inv_2d(Sdo DetAssign)Rest Kstop e m DO _ CD IDO)as[ALL[CA IA]].
 exists ALL;split;[exact CA|rewrite body_syntax;exact IA]. Qed.
