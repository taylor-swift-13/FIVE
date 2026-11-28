From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps AST Integers Values Memory Events Ctypes Csem Cexec Globalenvs.
From StabWarmSupport Require Import WarmMemory.
Import ListNotations.
Open Scope Z_scope.
Definition entry_old (m:mem)(b:block)(_ofs:Z) := Mem.valid_block m b.
Lemma entry_frame_valid P m mf b :
 Mem.unchanged_on P m mf ->Mem.valid_block m b ->Mem.valid_block mf b.
Proof.
 intros H VB;unfold Mem.valid_block in *.
 eapply Pos.lt_le_trans;[exact VB|exact(Mem.unchanged_on_nextblock _ _ _ H)].
Qed.
Lemma entry_allocation_frame ge vars e m :
 Mem.unchanged_on(entry_old m)m(snd(Cexec.do_alloc_variables ge e m vars)).
Proof.
 revert e m;induction vars as[|[id ty]vars IH];intros e m;cbn[Cexec.do_alloc_variables].
 - apply Mem.unchanged_on_refl.
 - destruct(Mem.alloc m 0(sizeof ge ty))as[ma b]eqn:A.
   eapply Mem.unchanged_on_trans with(m2:=ma).
   + eapply Mem.alloc_unchanged_on;exact A.
   + eapply Mem.unchanged_on_implies;[apply IH|].
     intros bx ofs OLD VALID;exact VALID.
Qed.
Lemma warm_ready_after_frame m mf bo br bs sb tb x y :
 warm_ready m bo bs sb tb x y ->Mem.unchanged_on(entry_old m)m mf ->
 Mem.range_perm mf br 0 12 Cur Writable ->
 br<>bs ->br<>sb ->br<>tb ->warm_ready mf br bs sb tb x y.
Proof.
 intros READY FRAME PERM NBS NS NT.
 destruct READY as[SS TS TABLE T0 TE STATUS YAW TAG FORMAT XX YY HEAD OP SP ND VALID BX BY].
 inversion VALID as[|? ? VBO VR];subst.
 inversion VR as[|? ? VBS VR1];subst.
 inversion VR1 as[|? ? VSB VR2];subst.
 inversion VR2 as[|? ? VTB VR3];subst.
 constructor.
 - exact SS.
 - exact TS.
 - intros n BN;eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VTB|apply TABLE;exact BN].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VTB|exact T0].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VTB|exact TE].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VSB|exact STATUS].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VSB|exact YAW].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact TAG].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact FORMAT].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact XX].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact YY].
 - eapply Mem.load_unchanged_on;[exact FRAME|intros;exact VBS|exact HEAD].
 - exact PERM.
 - intros i BI;eapply Mem.perm_unchanged_on;[exact FRAME|exact VBS|apply SP;exact BI].
 - inversion ND as[|? ? _ REST];subst.
   constructor;[cbn;intuition congruence|exact REST].
 - constructor.
   + eapply Mem.perm_valid_block;apply(PERM 0);lia.
   + constructor;[eapply entry_frame_valid;eauto|].
     constructor;[eapply entry_frame_valid;eauto|].
     constructor;[eapply entry_frame_valid;eauto|constructor].
 - exact BX.
 - exact BY.
Qed.
