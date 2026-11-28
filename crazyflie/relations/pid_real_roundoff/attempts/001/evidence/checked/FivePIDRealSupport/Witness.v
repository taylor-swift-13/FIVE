From Stdlib Require Import List ZArith Reals Lia Lra.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata.
From FivePIDSupport Require Import Contract Roundoff.
From FivePIDReal Require Import Spec.
Import ListNotations.
Local Open Scope Z_scope.
Definition Partial(n:nat)(m:mem)(b:block)(s:Snapshot):Prop:=
 (forall j,(j<n)%nat->Mem.load Mfloat32 m b(float_offset j)=Some(Vsingle(s j))) /\
 (forall j,(j<23)%nat->Mem.valid_access m Mfloat32 b(float_offset j)Writable) /\
 Mem.load Mbool m b 92=Some(Vint Int.zero) /\Mem.valid_access m Mbool b 92 Writable.
Lemma fill_slots:forall n m b s,(n<=23)%nat->Partial 0%nat m b s->
 exists mf,Partial n mf b s.
Proof.
 induction n as[|n IH];intros m b s N BASE.
 - exists m;exact BASE.
 - destruct(IH m b s ltac:(lia)BASE)as[mn[LOAD[WRITE[FLAG FW]]]].
   destruct(Mem.valid_access_store mn Mfloat32 b(float_offset n)(Vsingle(s n))(WRITE n ltac:(lia)))as[mf ST].
   exists mf;split.
   + intros j J;destruct(Nat.eq_dec j n)as[EQ|NE].
     * subst j;erewrite Mem.load_store_same by exact ST;reflexivity.
     * erewrite Mem.load_store_other by(exact ST||(right;cbn[size_chunk];unfold float_offset;lia));apply LOAD;lia.
   + split;[intros j J;eapply Mem.store_valid_access_1;[exact ST|apply WRITE;exact J]|];split.
     * erewrite Mem.load_store_other by(exact ST||(right;right;cbn[size_chunk];unfold float_offset;lia));exact FLAG.
     * eapply Mem.store_valid_access_1;[exact ST|exact FW].
Qed.
Theorem allocate_pid:forall(original:mem)s,exists mf b,PidMemory mf b Ptrofs.zero s.
Proof.
 intros original s;destruct(Mem.alloc original 0 96)as[ma b]eqn:ALLOC.
 assert(WRITE:forall j,(j<23)%nat->Mem.valid_access ma Mfloat32 b(float_offset j)Writable).
 { intros j J;eapply Mem.valid_access_implies;[eapply Mem.valid_access_alloc_same;[exact ALLOC|unfold float_offset;lia|cbn[size_chunk];unfold float_offset;lia|cbn[align_chunk];exists(Z.of_nat j);unfold float_offset;ring]|constructor]. }
 assert(FW:Mem.valid_access ma Mbool b 92 Writable).
 { eapply Mem.valid_access_implies;[eapply Mem.valid_access_alloc_same;[exact ALLOC|lia|cbn[size_chunk];lia|cbn[align_chunk];exists 92;ring]|constructor]. }
 destruct(Mem.valid_access_store ma Mbool b 92(Vint Int.zero)FW)as[mb ST].
 assert(BASE:Partial 0%nat mb b s).
 { split;[intros j J;lia|];split;[intros j J;eapply Mem.store_valid_access_1;[exact ST|apply WRITE;exact J]|];split.
   - erewrite Mem.load_store_same by exact ST;reflexivity.
   - eapply Mem.store_valid_access_1;[exact ST|exact FW]. }
 destruct(fill_slots 23%nat mb b s ltac:(lia)BASE)as[mf[LOAD[WR[FLAG FWR]]]].
 exists mf,b;constructor.
 - cbv[base];rewrite Ptrofs.unsigned_zero;change(0<=0 /\0+96<=18446744073709551615);lia.
 - intros j J;unfold base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply LOAD;exact J.
 - intros j J;unfold base;rewrite Ptrofs.unsigned_zero,Z.add_0_l;apply WR;exact J.
 - exact FLAG.
 - exact FWR.
Qed.
Definition seed(q:float32):Snapshot:=fun j=>match j with
 5%nat|6%nat|7%nat|8%nat=>q|13%nat=>li|14%nat=>lu|15%nat=>h|_=>Float32.zero end.
Lemma zero_bound:forall A,(0<=A)%R->Bounded Float32.zero A.
Proof. intros;split;[exact zero_finite|rewrite zero_real,Rabs_R0;assumption]. Qed.
Theorem seed_admissible:forall q r y,Bounded q 16->
 (forall k,Bounded(r k)16 /\Bounded(y k)16)->Admissible(seed q)r y.
Proof.
 intros q r y Q INPUT;split;[|exact INPUT].
 split;[apply zero_bound;lra|];split;[apply zero_bound;lra|];split;[apply zero_bound;lra|];split.
 - intros j J;destruct J as[<-|[<-|[<-|[<-|[]]]]];exact Q.
 - split;[reflexivity|];split;[reflexivity|];split;[reflexivity|];split.
   + intros j J;do 16(destruct j as[|j];[cbn[seed];first[exact(proj1 Q)|exact zero_finite|exact li_finite|exact lu_finite|exact h_finite]|]);exact zero_finite.
   + exact(proj2(INPUT O)).
Qed.
Theorem nonvacuity:Nonvacuity.
Proof.
 destruct(allocate_pid Mem.empty(seed Float32.zero))as[m[b MEM]].
 exists(seed Float32.zero),(fun _=>Float32.zero),(fun _=>Float32.zero),b,Ptrofs.zero,m;split;[apply seed_admissible;[apply zero_bound;lra|intro k;split;apply zero_bound;lra]|exact MEM].
Qed.
Print Assumptions allocate_pid.
Print Assumptions seed_admissible.
Print Assumptions nonvacuity.
