From Stdlib Require Import List ZArith Lia Reals Lra FunctionalExtensionality.
From compcert Require Import Coqlib Errors Maps Integers Floats AST Values Memory Memdata Events Globalenvs Ctypes Cop Csyntax Csyntaxdefs Csem Cexec Cstrategy Smallstep.
From PprzTrigRelationSupport Require Import Total PureEval.
From PprzTrigInitSupport Require Import Control SideEffects.
From FiveGuidanceEntry Require Import StackCleanup.
From FiveGuidanceAllOrder Require Import PureDenotation AtomicDenotation.
From FiveStabEulerSupport Require Import CallPrefix.
From FivePIDSupport Require Import Contract Bits BitsCalls BitExpressions Selectors CallMemory Constrain FloatClass Roundoff Memory Locals Atomic CallAssign.
From FiveCrazyfliePID Require Import Source Execution.
From FivePIDSupport Require Import Body.
From FivePIDFilteredSupport Require Import Contract.
Import ListNotations.
Local Open Scope Z_scope.
Lemma pid_valid:forall m b p s,PidMemory m b p s->Mem.valid_block m b.
Proof. intros;eapply Mem.valid_access_valid_block;eapply Mem.valid_access_implies;[eapply pid_write;eauto;lia|constructor]. Qed.

Lemma pid_field_pointer:forall m b p s j,PidMemory m b p s->(j<23)%nat->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))=base p+float_offset j.
Proof.
 intros m b p s j MEM J;destruct(pid_offset _ _ _ _ MEM)as[LO HI].
 assert(OFF:0<=float_offset j<=88)by(unfold float_offset;lia).
 rewrite Ptrofs.add_unsigned.
 rewrite(Ptrofs.unsigned_repr(float_offset j)ltac:(change(0<=float_offset j<=18446744073709551615);lia)).
 apply Ptrofs.unsigned_repr;unfold base in *;lia.
Qed.

Theorem pid_store:forall m b p s j v,(j<23)%nat->PidMemory m b p s->exists mf,
 Mem.store Mfloat32 m b(base p+float_offset j)(Vsingle v)=Some mf/\PidMemory mf b p(put s j v).
Proof.
 intros m b p s j v J MEM.
 destruct(Mem.valid_access_store m Mfloat32 b(base p+float_offset j)(Vsingle v)(pid_write _ _ _ _ MEM j J))as[mf ST].
 exists mf;split;[exact ST|constructor].
 - exact(pid_offset _ _ _ _ MEM).
 - intros k K;unfold put;destruct(Nat.eq_dec k j)as[EQ|NE];[subst k;erewrite Mem.load_store_same by exact ST;reflexivity|].
   erewrite Mem.load_store_other by(exact ST||(right;unfold float_offset;cbn[size_chunk];lia)).
   eapply pid_load;eauto.
 - intros k K;eapply Mem.store_valid_access_1;[exact ST|eapply pid_write;eauto].
 - erewrite Mem.load_store_other by(exact ST||(right;right;unfold float_offset;cbn[size_chunk];lia));eapply pid_enable;exact MEM.
 - eapply Mem.store_valid_access_1;[exact ST|eapply pid_enable_write;exact MEM].
Qed.
Lemma pid_after_old:forall m mf b p s,PidMemory m b p s->OldFrame m mf->PidMemory mf b p s.
Proof.
 intros m mf b p s MEM F;constructor.
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;rewrite(old_load _ _ F Mfloat32 b(base p+float_offset j)(pid_valid _ _ _ _ MEM));apply pid_load;assumption.
 - intros j J;eapply old_access;[exact F|eapply pid_write;eauto].
 - rewrite(old_load _ _ F Mbool b(base p+92)(pid_valid _ _ _ _ MEM));exact(pid_enable _ _ _ _ MEM).
 - eapply old_access;[exact F|eapply pid_enable_write;exact MEM].
Qed.

Lemma pid_after_other_store:forall m mf b p s ch q ofs v,
 PidMemory m b p s->q<>b->Mem.store ch m q ofs v=Some mf->PidMemory mf b p s.
Proof.
 intros m mf b p s ch q ofs v MEM NE ST;constructor.
 - exact(pid_offset _ _ _ _ MEM).
 - intros j J;erewrite Mem.load_store_other by(exact ST||(left;congruence));eapply pid_load;eauto.
 - intros j J;eapply Mem.store_valid_access_1;[exact ST|eapply pid_write;eauto].
 - erewrite Mem.load_store_other by(exact ST||(left;congruence));eapply pid_enable;exact MEM.
 - eapply Mem.store_valid_access_1;[exact ST|eapply pid_enable_write;exact MEM].
Qed.
Lemma pid_field_end:forall m b p s j,PidMemory m b p s->(j<23)%nat->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr(float_offset j)))+4<=Ptrofs.modulus.
Proof.
 intros m b p s j MEM J;rewrite(pid_field_pointer _ _ _ _ j MEM J).
 destruct(pid_offset _ _ _ _ MEM)as[LO HI];unfold float_offset;change Ptrofs.modulus with 18446744073709551616;change Ptrofs.max_unsigned with 18446744073709551615 in HI;lia.
Qed.

Lemma field_read_value:forall e m bp b p s j,
 e!FiveCrazyfliePID.Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->(j<16)%nat->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m(field_read j)=Some(Vsingle(s j)).
Proof.
 intros e m bp b p s j LOOK LOAD MEM J;unfold field_read;eapply pure_read.
 - reflexivity.
 - exact(FivePIDSupport.Memory.pid_field_lvalue e m bp b p j LOOK LOAD J).
 - apply float_deref_at;[rewrite(pid_field_pointer m b p s j MEM ltac:(lia));exact(pid_load _ _ _ _ MEM j ltac:(lia))|eapply pid_field_end;eauto;lia].
Qed.

Lemma pid_any_pointer:forall m b p s off,PidMemory m b p s->0<=off<=92->
 Ptrofs.unsigned(Ptrofs.add p(Ptrofs.repr off))=base p+off.
Proof.
 intros m b p s off MEM RANGE;destruct(pid_offset _ _ _ _ MEM)as[LO HI].
 rewrite Ptrofs.add_unsigned,(Ptrofs.unsigned_repr off ltac:(change(0<=off<=18446744073709551615);lia));apply Ptrofs.unsigned_repr;unfold base in *;lia.
Qed.

Lemma enable_read_value:forall e m bp b p s,
 e!FiveCrazyfliePID.Source._pid=Some(bp,pid_pointer_type)->Mem.load Mptr m bp 0=Some(Vptr b p)->PidMemory m b p s->
 PureDenotation.pure_rval FiveCrazyfliePID.Execution.ge e m enable_read=Some(Vint Int.one).
Proof.
 intros;destruct pid_enable_composite as[co[CO OFF]];unfold enable_read;eapply pure_read;[reflexivity| |].
 - eapply pure_field;[eapply pid_object_value;eauto|reflexivity|exact CO|exact OFF].
 - apply bool_deref_at.
   + rewrite(pid_any_pointer _ _ _ _ 92 H1 ltac:(lia));exact(pid_enable _ _ _ _ H1).
   + rewrite(pid_any_pointer _ _ _ _ 92 H1 ltac:(lia));destruct(pid_offset _ _ _ _ H1)as[LO HI];change Ptrofs.modulus with 18446744073709551616;change Ptrofs.max_unsigned with 18446744073709551615 in HI;lia.
Qed.
