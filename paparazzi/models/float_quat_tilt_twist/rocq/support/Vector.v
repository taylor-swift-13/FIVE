From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem.
From FiveTiltVmult Require Import Contract Body Call.
From FiveTiltTwistProof Require Import Cells MainState.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
Module QE:=FiveTiltTwist.Execution. Module QS:=FiveTiltTwist.Source.
Lemma append_cut:forall(A:Type)(a b c d:list A),length a=length c->a++b=c++d->a=c /\b=d.
Proof.
 intros A a;induction a as[|x a IH];intros b c d LEN EQ;destruct c as[|y c];simpl in LEN;try discriminate.
 - simpl in EQ;auto.
 - simpl in EQ;injection EQ as XY EQ;subst y;destruct(IH b c d ltac:(lia)EQ)as[-> ->];auto.
Qed.
Theorem vector_bytes_loads:forall m b x y z,
 Mem.loadbytes m b 0 12=Some(encode_val Mfloat32(Vsingle x)++encode_val Mfloat32(Vsingle y)++encode_val Mfloat32(Vsingle z))->
 Mem.load Mfloat32 m b 0=Some(Vsingle x) /\
 Mem.load Mfloat32 m b 4=Some(Vsingle y) /\
 Mem.load Mfloat32 m b 8=Some(Vsingle z).
Proof.
 intros m b x y z BYTES.
 destruct(Mem.loadbytes_split m b 0 4 8 _ BYTES ltac:(lia)ltac:(lia))as[a[rest[A[REST EQ]]]].
 pose proof(Mem.loadbytes_length _ _ _ _ _ A)as LA.
 assert(LX:length(encode_val Mfloat32(Vsingle x))=4%nat)by(rewrite encode_val_length;reflexivity).
 destruct(append_cut _ a rest(encode_val Mfloat32(Vsingle x))(encode_val Mfloat32(Vsingle y)++encode_val Mfloat32(Vsingle z))ltac:(change(length a=4%nat)in LA;lia)(eq_sym EQ))as[-> EREST].
 change(Mem.loadbytes m b 4(4+4)=Some rest)in REST.
 destruct(Mem.loadbytes_split m b 4 4 4 _ REST ltac:(lia)ltac:(lia))as[c[d[C[D EQ2]]]].
 assert(ED:encode_val Mfloat32(Vsingle y)++encode_val Mfloat32(Vsingle z)=c++d)by(congruence).
 pose proof(Mem.loadbytes_length _ _ _ _ _ C)as LC.
 assert(LY:length(encode_val Mfloat32(Vsingle y))=4%nat)by(rewrite encode_val_length;reflexivity).
 destruct(append_cut _ c d(encode_val Mfloat32(Vsingle y))(encode_val Mfloat32(Vsingle z))ltac:(change(length c=4%nat)in LC;lia)(eq_sym ED))as[-> ->].
 pose proof(Mem.loadbytes_load Mfloat32 m b 0 _ A(ex_intro _ 0 eq_refl))as AX.
 pose proof(Mem.loadbytes_load Mfloat32 m b 4 _ C(ex_intro _ 1 eq_refl))as AY.
 pose proof(Mem.loadbytes_load Mfloat32 m b 8 _ D(ex_intro _ 2 eq_refl))as AZ.
 pose proof(decode_encode_val_general(Vsingle x)Mfloat32 Mfloat32)as EX.
 pose proof(decode_encode_val_general(Vsingle y)Mfloat32 Mfloat32)as EY.
 pose proof(decode_encode_val_general(Vsingle z)Mfloat32 Mfloat32)as EZ.
 change(decode_val Mfloat32(encode_val Mfloat32(Vsingle x))=Vsingle x)in EX.
 change(decode_val Mfloat32(encode_val Mfloat32(Vsingle y))=Vsingle y)in EY.
 change(decode_val Mfloat32(encode_val Mfloat32(Vsingle z))=Vsingle z)in EZ.
 rewrite EX in AX;rewrite EY in AY;rewrite EZ in AZ;auto.
Qed.

Theorem vector_total:forall m q v out qi qx qy qz vx vy vz,
 Inputs m q v out qi qx qy qz vx vy vz->
 forall Q base,is_call_cont base->
 (forall mf,Outside m out mf->
 (forall i,(i<3)%nat->Single mf out(4*Z.of_nat i))->
 Total.total QE.ge Q(Returnstate Vundef base mf))->
 Total.total QE.ge Q(Callstate(Internal QS.f_float_quat_vmult)(Args out q v)base m).
Proof.
 intros m q v out qi qx qy qz vx vy vz IN Q base BASE END.
 destruct(call_summary m q v out qi qx qy qz vx vy vz IN)as[mf[CALL[BYTES[OUT[ACCESS LOAD]]]]].
 apply CALL;[exact BASE|];apply END.
 - constructor;[exact ACCESS|].
   intros ch b z NE VA;apply LOAD;[eapply QuatMemory.access_valid;exact VA|exact NE].
 - destruct(vector_bytes_loads _ _ _ _ _ OUT)as[X[Y Z]].
   intros i I;split.
   + apply ACCESS;apply(wout _ _ _ _ _ _ _ _ _ _ _ IN);destruct i as[|[|[|i]]];cbn;try lia;auto.
   + destruct i as[|[|[|i]]];cbn;try lia;eauto.
Qed.
Print Assumptions vector_total.
