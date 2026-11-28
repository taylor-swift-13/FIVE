From Stdlib Require Import List ZArith Reals Lia Lra FunctionalExtensionality.
From FiveLPRealSupport Require Import Witness.

From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDSupport Require Import Contract Roundoff.
From FivePIDReal Require Import Spec.
From FivePIDFilteredSupport Require Import Contract.
From FivePIDFiltered Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Definition Partial(n:nat)(m:mem)(b:block)(s:Snapshot):Prop:=
 (forall j,(j<n)%nat->Mem.load Mfloat32 m b(float_offset j)=Some(Vsingle(s j))) /\
 (forall j,(j<23)%nat->Mem.valid_access m Mfloat32 b(float_offset j)Writable) /\
 Mem.load Mbool m b 92=Some(Vint Int.one) /\Mem.valid_access m Mbool b 92 Writable.
Lemma fill_slots:forall n m b s,(n<=23)%nat->Partial 0%nat m b s->
 exists mf,Initialize s b n m mf/\Partial n mf b s.
Proof.
 induction n as[|n IH];intros m b s N BASE.
 - exists m;split;[constructor|exact BASE].
 - destruct(IH m b s ltac:(lia)BASE)as[mn[INIT[LOAD[WRITE[FLAG FW]]]]].
   destruct(Mem.valid_access_store mn Mfloat32 b(float_offset n)(Vsingle(s n))(WRITE n ltac:(lia)))as[mf ST].
   exists mf;split;[eapply initialize_step;[lia|exact INIT|exact ST]|];split.
   + intros j J;destruct(Nat.eq_dec j n)as[EQ|NE].
     * subst j;erewrite Mem.load_store_same by exact ST;reflexivity.
     * erewrite Mem.load_store_other by(exact ST||(right;cbn[size_chunk];unfold float_offset;lia));apply LOAD;lia.
   + split;[intros j J;eapply Mem.store_valid_access_1;[exact ST|apply WRITE;exact J]|];split.
     * erewrite Mem.load_store_other by(exact ST||(right;right;cbn[size_chunk];unfold float_offset;lia));exact FLAG.
     * eapply Mem.store_valid_access_1;[exact ST|exact FW].
Qed.
Theorem allocate_pid:forall(original:mem)s,exists ma b mb mf,Mem.alloc original 0 96=(ma,b)/\Mem.store Mbool ma b 92(Vint Int.one)=Some mb/\Initialize s b 23 mb mf/\FivePIDFilteredSupport.Contract.PidMemory mf b Ptrofs.zero s.
Proof.
 intros original s;destruct(Mem.alloc original 0 96)as[ma b]eqn:ALLOC.
 assert(WRITE:forall j,(j<23)%nat->Mem.valid_access ma Mfloat32 b(float_offset j)Writable).
 { intros j J;eapply Mem.valid_access_implies;[eapply Mem.valid_access_alloc_same;[exact ALLOC|unfold float_offset;lia|cbn[size_chunk];unfold float_offset;lia|cbn[align_chunk];exists(Z.of_nat j);unfold float_offset;ring]|constructor]. }
 assert(FW:Mem.valid_access ma Mbool b 92 Writable).
 { eapply Mem.valid_access_implies;[eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn[size_chunk];lia|cbn[align_chunk];exists 92;ring]|constructor]. }
 destruct(Mem.valid_access_store ma Mbool b 92(Vint Int.one)FW)as[mb ST].
 assert(BASE:Partial 0%nat mb b s).
 { split;[intros j J;lia|];split;[intros j J;eapply Mem.store_valid_access_1;[exact ST|apply WRITE;exact J]|];split.
   - erewrite Mem.load_store_same by exact ST;reflexivity.
   - eapply Mem.store_valid_access_1;[exact ST|exact FW]. }
 destruct(fill_slots 23%nat mb b s ltac:(lia)BASE)as[mf[INIT[LOAD[WR[FLAG FWR]]]]].
 exists ma,b,mb,mf;split;[reflexivity|];split;[exact ST|];split;[exact INIT|constructor].
 - cbv[base];rewrite Ptrofs.unsigned_zero;change(0<=0 /\0+96<=18446744073709551615);lia.
 - intros j J;unfold base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply LOAD;exact J.
 - intros j J;unfold base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply WR;exact J.
 - exact FLAG.
 - exact FWR.
Qed.
Definition one:float32:=Float32.of_bits(Int.repr 1065353216).
Definition seed:Snapshot:=fun j=>match j with
 |5%nat|6%nat|7%nat|8%nat=>one|13%nat=>li|14%nat=>lu|15%nat=>h
 |16%nat=>Float32.of_bits(Int.repr 3211853824)|17%nat=>Float32.of_bits(Int.repr 1051328512)
 |18%nat|20%nat=>Float32.of_bits(Int.repr 1036517376)|19%nat=>Float32.of_bits(Int.repr 1044905984)|_=>Float32.zero end.
Lemma seed_filter:filter_view seed=FiveLPRealSupport.Witness.seed.
Proof. apply functional_extensionality;intro j;do 7(destruct j as[|j];[reflexivity|]);reflexivity. Qed.
Lemma one_real:(real32 one=1)%R.
Proof. change((8388608*/8388608=1)%R);field. Qed.
Lemma one_finite:finite32 one.
Proof. vm_compute;reflexivity. Qed.
Lemma zero_bound:forall A,(0<=A)%R->Bounded Float32.zero A.
Proof. intros;split;[exact zero_finite|rewrite zero_real,Rabs_R0;assumption]. Qed.
Lemma one_bound:Bounded one 16.
Proof. split;[exact one_finite|rewrite one_real,Rabs_pos_eq;lra]. Qed.
Theorem seed_admissible:forall r y,(forall k,Bounded(r k)16/\Bounded(y k)16)->FivePIDFiltered.Spec.Admissible seed r y.
Proof.
 intros r y INPUT;split.
 - split;[|exact INPUT].
   split;[apply zero_bound;lra|];split;[apply zero_bound;lra|];split;[apply zero_bound;lra|];split.
   + intros j J;destruct J as[<-|[<-|[<-|[<-|[]]]]];exact one_bound.
   + split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split.
     * intros j J;do 23(destruct j as[|j];[vm_compute;reflexivity|]);lia.
     * exact(proj2(INPUT O)).
 - split.
   + rewrite seed_filter;exact(proj1(FiveLPRealSupport.Witness.seed_admissible(fun _=>Float32.zero)ltac:(intro k;apply zero_bound;lra))).
   + split;apply zero_bound;lra.
Qed.
Theorem nonvacuity:FivePIDFiltered.Spec.Nonvacuity.
Proof.
 intro original;destruct(allocate_pid original seed)as[ma[b[mb[mf[ALLOC[FLAG[INIT MEM]]]]]]].
 exists ma,b,mb,mf,seed;split;[exact ALLOC|];split;[exact FLAG|];split;[exact INIT|];split;[exact MEM|];split.
 - rewrite seed_filter;exact FiveLPRealSupport.Witness.seed_values.
 - split;[exact one_real|];split;[exact one_real|];split.
   + apply seed_admissible;intro k;split;apply zero_bound;lra.
   + apply seed_admissible.
Qed.
Print Assumptions nonvacuity.
