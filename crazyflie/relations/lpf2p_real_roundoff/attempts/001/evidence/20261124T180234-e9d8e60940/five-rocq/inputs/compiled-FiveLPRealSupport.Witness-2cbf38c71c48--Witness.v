From Stdlib Require Import List ZArith Reals Lia Lra.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDSupport Require Import Contract Roundoff.
From FiveLPSupport Require Import Contract.
From FiveLPReal Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Definition Partial(n:nat)(m:mem)(b:block)(s:Snapshot):Prop:=
 (forall j,(j<n)%nat->Mem.load Mfloat32 m b(float_offset j)=Some(Vsingle(s j)))/\
 (forall j,(j<7)%nat->Mem.valid_access m Mfloat32 b(float_offset j)Writable).
Lemma fill_slots:forall n m b s,(n<=7)%nat->Partial 0%nat m b s->
 exists mf,Initialize s b n m mf/\Partial n mf b s.
Proof.
 induction n as[|n IH];intros m b s N BASE.
 - exists m;split;[constructor|exact BASE].
 - destruct(IH m b s ltac:(lia)BASE)as[mn[INIT[LOAD WRITE]]].
   destruct(Mem.valid_access_store mn Mfloat32 b(float_offset n)(Vsingle(s n))(WRITE n ltac:(lia)))as[mf ST].
   exists mf;split;[eapply initialize_step;[lia|exact INIT|exact ST]|split].
   + intros j J;destruct(Nat.eq_dec j n)as[EQ|NE].
     * subst j;erewrite Mem.load_store_same by exact ST;reflexivity.
     * erewrite Mem.load_store_other by(exact ST||(right;cbn[size_chunk];unfold float_offset;lia));apply LOAD;lia.
   + intros j J;eapply Mem.store_valid_access_1;[exact ST|apply WRITE;exact J].
Qed.
Theorem allocate_lp:forall(original:mem)s,exists ma b mf,
 Mem.alloc original 0 28=(ma,b)/\Initialize s b 7 ma mf/\LPMemory mf b Ptrofs.zero s.
Proof.
 intros original s;destruct(Mem.alloc original 0 28)as[ma b]eqn:ALLOC.
 assert(WRITE:forall j,(j<7)%nat->Mem.valid_access ma Mfloat32 b(float_offset j)Writable).
 { intros j J;eapply Mem.valid_access_implies;[eapply Mem.valid_access_alloc_same;[exact ALLOC|unfold float_offset;lia|cbn[size_chunk];unfold float_offset;lia|cbn[align_chunk];exists(Z.of_nat j);unfold float_offset;ring]|constructor]. }
 assert(BASE:Partial 0%nat ma b s)by(split;[intros j J;lia|exact WRITE]).
 destruct(fill_slots 7%nat ma b s ltac:(lia)BASE)as[mf[INIT[LOAD WR]]].
 exists ma,b,mf;split;[exact ALLOC|];split;[exact INIT|constructor].
 - cbv[base];rewrite Ptrofs.unsigned_zero;change(0<=0/\0+28<=18446744073709551615);lia.
 - intros j J;unfold base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply LOAD;exact J.
 - intros j J;unfold base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply WR;exact J.
Qed.
Definition seed:Snapshot:=fun j=>match j with
 0%nat=>Float32.of_bits(Int.repr 3211853824)|1%nat=>Float32.of_bits(Int.repr 1051328512)|
 2%nat|4%nat=>Float32.of_bits(Int.repr 1036517376)|3%nat=>Float32.of_bits(Int.repr 1044905984)|_=>Float32.zero end.
Lemma seed_values:WitnessCoefficients seed.
Proof.
 unfold WitnessCoefficients;repeat split;try reflexivity.
 - change((-15794176*/16777216= -241/256)%R);field.
 - change((11141120*/33554432=85/256)%R);field.
 - change((13107200*/134217728=25/256)%R);field.
 - change((13107200*/67108864=25/128)%R);field.
 - change((13107200*/134217728=25/256)%R);field.
Qed.
Lemma zero_bound:forall A,(0<=A)%R->Bounded Float32.zero A.
Proof. intros;split;[exact zero_finite|rewrite zero_real,Rabs_R0;assumption]. Qed.
Theorem seed_admissible:forall input,(forall k,Bounded(input k)4096)->Admissible seed input.
Proof.
 intros input INPUT;destruct seed_values as[A[B[C[D[E[F G]]]]]].
 split;[|split;[rewrite F;apply zero_bound;lra|split;[rewrite G;apply zero_bound;lra|exact INPUT]]].
 unfold Coefficients;rewrite A,B,C,D,E;repeat split;try lra.
 intros j J;do 5(destruct j as[|j];[vm_compute;reflexivity|]);lia.
Qed.
Theorem nonvacuity:Nonvacuity.
Proof.
 intro original;destruct(allocate_lp original seed)as[ma[b[mf[ALLOC[INIT MEM]]]]].
 exists ma,b,mf,seed;split;[exact ALLOC|];split;[exact INIT|];split;[exact MEM|];split;[exact seed_values|];split.
 - apply seed_admissible;intro k;apply zero_bound;lra.
 - apply seed_admissible.
Qed.
Print Assumptions nonvacuity.
