from pathlib import Path
d=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist/rocq/support')
p=d/'MainState.v';p.write_text(p.read_text().replace('cbn[ds fn_params fn_vars QS.f_float_quat_tilt_twist];auto 10. }','vm_compute;auto 10. }'))
ref=Path('/home/yangfp/five/paparazzi/models/float_rmat_vmult/rocq/support/Memcpy.v').read_text()
s=ref[ref.index('Lemma append_cut:'):ref.index('Print Assumptions copy12_exact.')]
s=s[:s.index(' pose proof(Mem.loadbytes_load Mint32')]+r''' pose proof(Mem.loadbytes_load Mfloat32 m b 0 _ A(ex_intro _ 0 eq_refl))as AX.
 pose proof(Mem.loadbytes_load Mfloat32 m b 4 _ C(ex_intro _ 1 eq_refl))as AY.
 pose proof(Mem.loadbytes_load Mfloat32 m b 8 _ D(ex_intro _ 2 eq_refl))as AZ.
 rewrite decode_encode_val in AX;rewrite decode_encode_val in AY;rewrite decode_encode_val in AZ;auto.
Qed.
'''
s=s.replace('Mint32 m','Mfloat32 m').replace('Some(Vint(Float32.to_bits x))','Some(Vsingle x)').replace('Some(Vint(Float32.to_bits y))','Some(Vsingle y)').replace('Some(Vint(Float32.to_bits z))','Some(Vsingle z)')
prefix='''From Stdlib Require Import List ZArith Lia.
From compcert Require Import Coqlib Integers Floats AST Values Memory Memdata Ctypes Csyntax Csem.
From FiveTiltVmult Require Import Contract Body Call.
From FiveTiltTwistProof Require Import Cells MainState.
From PprzTrigRelationSupport Require Import Total.
Import ListNotations. Local Open Scope Z_scope.
Module QE:=FiveTiltTwist.Execution. Module QS:=FiveTiltTwist.Source.
'''
(d/'Vector.v').write_text(prefix+s+r'''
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
   intros ch b z NE VA;apply LOAD;[eapply Cells.access_valid;exact VA|exact NE].
 - destruct(vector_bytes_loads _ _ _ _ _ OUT)as[X[Y Z]].
   intros i I;split.
   + apply ACCESS;apply(wout _ _ _ _ _ _ _ _ _ _ _ IN);destruct i as[|[|[|i]]];cbn;try lia;auto.
   + destruct i as[|[|[|i]]];cbn;try lia;eauto.
Qed.
Print Assumptions vector_total.
'''.replace('Cells.access_valid','QuatMemory.access_valid'))
print('vector exact byte postcondition connected to initialized float fields')
