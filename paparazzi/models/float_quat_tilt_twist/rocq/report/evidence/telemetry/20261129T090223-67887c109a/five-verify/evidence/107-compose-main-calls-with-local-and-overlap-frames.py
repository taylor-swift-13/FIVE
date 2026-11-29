from pathlib import Path
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'MainCalls.v';p.write_text(p.read_text().replace('From FiveTiltVmult Require Import Contract.\n','').replace('rewrite H;reflexivity.','rewrite H,dec_eq_true;reflexivity.'))
(d/'MainInvoke.v').write_text(r'''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Maps Integers Floats AST Values Memory Events Ctypes Cop Csyntax Csyntaxdefs Csem Cexec.
From PprzTrigRelationSupport Require Import Total.
From PprzTrigInitSupport Require Import Control.
From FiveStabEulerSupport Require Import CallPrefix.
From FiveTiltTwistProof Require Import QuatMemory Locals Frame Pointers Fields Cells MainState MainExpr MainShape Invert Vector Entry Body MainCalls.
Import ListNotations. Local Open Scope Z_scope.
Module QS:=FiveTiltTwist.Source. Module QE:=FiveTiltTwist.Execution.
Lemma fields_ready:forall e m id n b,
 e!id=Some(b,sty id)->(forall i,(i<n)%nat->Single m b(4*Z.of_nat i))->
 Ready e m(fields id n).
Proof.
 intros e m id n b LOOK CELL id' i IN;unfold fields in IN;apply in_map_iff in IN;destruct IN as[j[EQ IN]].
 inversion EQ;subst id' j;exists b;split;[exact LOOK|apply CELL;apply in_seq in IN;lia].
Qed.
Theorem invert_call:forall original e xs m done bq pq Q f k,
 Live original e xs m done->In(QS._quat,(bq,pq))xs->
 (forall id i,In(id,i)done->id<>QS._qinv)->
 (forall mf,Live original e xs mf(fields QS._qinv 4++done)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo act3)k e m).
Proof.
 intros original e xs m done bq pq Q f k L IN NOT END.
 destruct(ml_all _ _ _ _ _ L QS._qinv ltac:(cbn[locals_ids];auto))as[b LOOK].
 change(e!QS._qinv=Some(b,qtype))in LOOK.
 apply Control.do_total;eapply pure_call_prefix_total;[eapply invert_pure;eauto|].
 eapply invert_total with(bo:=b)(po:=Ptrofs.zero)(bi:=bq)(pi:=pq).
 - change(16<=18446744073709551616);lia.
 - intros i I;unfold offset,base;rewrite Ptrofs.unsigned_zero,Z.add_0_l.
   eapply local_float_access with(ty:=qtype)(n:=4%nat);[exact(ml_locals _ _ _ _ _ L)|exact LOOK|reflexivity|exact I].
 - eapply ml_objects;eauto.
 - exact I.
 - intros mf FR QM;apply Control.return_to_caller_total;apply Control.do_value_total;apply END.
   eapply extend_ready.
   + eapply after_local with(id:=QS._qinv)(target:=b);[exact L|cbn[locals_ids];auto|exact LOOK|exact NOT|apply outside_except;exact FR].
   + apply fields_ready with(b:=b);[exact LOOK|].
     intros i I;split;[pose proof(q_write _ _ _ QM i I)as W|pose proof(q_read _ _ _ QM i I)as W];unfold offset,base in W;rewrite Ptrofs.unsigned_zero,Z.add_0_l in W;exact W.
Qed.
Theorem vector_call:forall original e xs m done Q f k,
 Live original e xs m done->
 (forall i,(i<4)%nat->In(QS._qinv,i)done)->
 (forall i,(i<3)%nat->In(QS._z,i)done)->
 (forall id i,In(id,i)done->id<>QS._z_rot)->
 (forall mf,Live original e xs mf(fields QS._z_rot 3++done)->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo act4)k e m).
Proof.
 intros original e xs m done Q f k L QDONE ZDONE NOT END.
 destruct(ml_all _ _ _ _ _ L QS._qinv ltac:(cbn[locals_ids];auto))as[q QLOOK].
 destruct(ml_all _ _ _ _ _ L QS._z ltac:(cbn[locals_ids];auto))as[z ZLOOK].
 destruct(ml_all _ _ _ _ _ L QS._z_rot ltac:(cbn[locals_ids];auto))as[out OLOOK].
 change(e!QS._qinv=Some(q,qtype))in QLOOK.
 change(e!QS._z=Some(z,vtype))in ZLOOK.
 change(e!QS._z_rot=Some(out,vtype))in OLOOK.
 destruct(ready_value _ _ _ _ _ _ 0%nat q L(QDONE 0%nat ltac:(lia))QLOOK)as[qi QI].
 destruct(ready_value _ _ _ _ _ _ 1%nat q L(QDONE 1%nat ltac:(lia))QLOOK)as[qx QX].
 destruct(ready_value _ _ _ _ _ _ 2%nat q L(QDONE 2%nat ltac:(lia))QLOOK)as[qy QY].
 destruct(ready_value _ _ _ _ _ _ 3%nat q L(QDONE 3%nat ltac:(lia))QLOOK)as[qz QZ].
 destruct(ready_value _ _ _ _ _ _ 0%nat z L(ZDONE 0%nat ltac:(lia))ZLOOK)as[vx VX].
 destruct(ready_value _ _ _ _ _ _ 1%nat z L(ZDONE 1%nat ltac:(lia))ZLOOK)as[vy VY].
 destruct(ready_value _ _ _ _ _ _ 2%nat z L(ZDONE 2%nat ltac:(lia))ZLOOK)as[vz VZ].
 assert(IN:FiveTiltVmult.Contract.Inputs m q z out qi qx qy qz vx vy vz).
 { constructor;try assumption.
   - eapply local_distinct;[exact(ml_locals _ _ _ _ _ L)| |exact QLOOK|exact ZLOOK];vm_compute;discriminate.
   - eapply local_distinct;[exact(ml_locals _ _ _ _ _ L)| |exact QLOOK|exact OLOOK];vm_compute;discriminate.
   - eapply local_distinct;[exact(ml_locals _ _ _ _ _ L)| |exact ZLOOK|exact OLOOK];vm_compute;discriminate.
   - intros ofs IX;destruct IX as[EQ|[EQ|[EQ|BAD]]];try contradiction;subst ofs.
     all: eapply local_float_access with(ty:=vtype)(n:=3%nat);[exact(ml_locals _ _ _ _ _ L)|exact OLOOK|reflexivity|lia].
 }
 apply Control.do_total;eapply pure_call_prefix_total;[eapply vector_pure;eauto|].
 eapply vector_total;[exact IN|exact I|].
 intros mf FR CELL;apply Control.return_to_caller_total;apply Control.do_value_total;apply END.
 eapply extend_ready.
 - eapply after_local with(id:=QS._z_rot)(target:=out);[exact L|cbn[locals_ids];auto|exact OLOOK|exact NOT|exact FR].
 - apply fields_ready with(b:=out);[exact OLOOK|exact CELL].
Qed.
Theorem normalize_call:forall original e bt pt bw pw bq pq m done Q f k,
 Live original e(inputs bt pt bw pw bq pq)m done->
 (forall mf,Live original e(inputs bt pt bw pw bq pq)mf done->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo act12)k e m).
Proof.
 intros original e bt pt bw pw bq pq m done Q f k L END.
 apply Control.do_total;eapply pure_call_prefix_total;[eapply normalize_pure;exact L|].
 eapply Body.normalize_total.
 - eapply ml_objects;[exact L|left;reflexivity].
 - exact I.
 - intros mf FR;apply Control.return_to_caller_total;apply Control.do_value_total;apply END.
   eapply after_external;[exact L| |exact FR].
   eapply q_valid;eapply ml_old;[exact L|left;reflexivity].
Qed.
Theorem chain_call:forall original e bt pt bw pw bq pq m done Q f k,
 Live original e(inputs bt pt bw pw bq pq)m done->
 (forall mf,Live original e(inputs bt pt bw pw bq pq)mf done->Total.total QE.ge Q(State f Sskip k e mf))->
 Total.total QE.ge Q(State f(Sdo act13)k e m).
Proof.
 intros original e bt pt bw pw bq pq m done Q f k L END.
 apply Control.do_total;eapply pure_call_prefix_total;[eapply chain_pure;exact L|].
 eapply chain_total.
 - eapply ml_objects;[exact L|right;left;reflexivity].
 - eapply ml_objects;[exact L|left;reflexivity].
 - eapply ml_objects;[exact L|right;right;left;reflexivity].
 - exact I.
 - intros mf FR;apply Control.return_to_caller_total;apply Control.do_value_total;apply END.
   eapply after_external;[exact L| |exact FR].
   eapply q_valid;eapply ml_old;[exact L|right;left;reflexivity].
Qed.
Print Assumptions invert_call.
Print Assumptions vector_call.
Print Assumptions chain_call.
''')
print('main call composition authored with live memory at every call')
