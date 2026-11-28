
from pathlib import Path
import json
r=Path('/home/yangfp/five');c=r/'paparazzi/models/float_quat_normalize';d=c/'rocq';(d/'report/evidence').mkdir(parents=True,exist_ok=True)
noerror="""From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveQuatNormalize.proof Require Import Obligations.
Import ListNotations.
Open Scope Z_scope.

Definition ValidQuaternion (args : list val) (m : mem) : Prop :=
  exists b ofs (qi qx qy qz : float32),
    args = [Vptr b ofs] /\
    Ptrofs.unsigned ofs + 16 <= Ptrofs.modulus /\
    Mem.range_perm m b (Ptrofs.unsigned ofs) (Ptrofs.unsigned ofs + 16) Cur Writable /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs) = Some (Vsingle qi) /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs + 4) = Some (Vsingle qx) /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs + 8) = Some (Vsingle qy) /\
    Mem.load Mfloat32 m b (Ptrofs.unsigned ofs + 12) = Some (Vsingle qz).

Definition NoError : Prop :=
  FiveQuatNormalize.proof.Obligations.no_error_goal ValidQuaternion.
"""
termination="""From compcert Require Import Values Memory Csem.
From FiveShared.verification Require Import Obligations.
From FiveQuatNormalize Require Import Execution.

Definition AllSuccessorsTerminate : Prop :=
  forall args m, Acc (successor Execution.ge) (Execution.entry args m).
"""
for name,spec,goal,explanation in [('no_error',noerror,'NoError','For every CompCert memory and pointer to an initialized writable 16-byte FloatQuat with representable field addresses, every state reachable by original Csem steps can continue or is a normal return. Components are arbitrary binary32 values; no finite/nonzero/unit-length restriction. The precondition describes caller memory independently of the conclusion.'),('termination',termination,'AllSuccessorsTerminate','For every machine argument list and initial CompCert memory, the complete Csem successor relation is accessible from entry. This stronger termination question includes invalid/stuck initial calls; termination by itself is not safety or successful-return existence. No fixed unwinding/fuel bound is used.')]:
 p=d/name/'problem';assert not p.exists();p.mkdir(parents=True)
 (p/'Spec.v').write_text(spec)
 (p/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (p/'report.md').write_text('# '+goal+'\n\nFrozen question v1. '+explanation+'\n\nModel: FiveQuatNormalize, original CompCert 3.17 Csem/Cexec, x86-64 Linux little-endian binary32 RNE. The explicitly bound software sqrt is part of the actual C program; original libm equivalence and sqrt accuracy are not claimed.\n\nSource/model hashes and bindings: ../../../align/handoff.json (case root paths). Authoring costs are in ../../report/costs.json. Proof attempts do not belong to authoring.\n')
(d/'report/report.md').write_text('# float_quat_normalize proof stage\n\nQuestions authored: NoError and AllSuccessorsTerminate. Proofs pending. No recheck question or attempt was created, as explicitly requested.\n\nNoError uses initialized writable quaternion memory with arbitrary binary32 fields. Termination is unconditional over entry arguments/memory; it does not imply invalid calls return normally.\n')
print('Created only no_error/problem and termination/problem.')
