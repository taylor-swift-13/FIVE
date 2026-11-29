
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_rmat_reorthogonalize'
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
(c/'rocq/report').mkdir(parents=True)
spec=r"""From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveRmatReorth.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Matrix(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+36<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+36)Cur Writable /\
 forall i:nat,(i<9)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists rm,args=[rm]/\Matrix rm m.
Definition NoError:Prop:=FiveRmatReorth.proof.Obligations.no_error_goal ValidInputs.
"""
term=Path('paparazzi/models/float_quat_of_rmat/rocq/termination/problem/Spec.v').read_text().replace('FiveQuatOfRmat','FiveRmatReorth')
for name,text,goal,scope in [('no_error',spec,'NoError','For an initialized writable nonwrapping 36-byte matrix with all nine single loads, every original Csem reachable state progresses or is a normal return. Single loads imply alignment. Arbitrary binary32 values including NaN/Inf and signed zeros; no orthogonality, finite-only or renormalization-range premise.'),('termination',term,'AllSuccessorsTerminate','For every raw machine argument list and memory, Acc holds over all original Csem successors, including invalid/stuck calls. No safety precondition, fuel or selected evaluation order.')]:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True);(d/'Spec.v').write_text(text)
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\n{scope}\n\nCompCert 3.17 x86-64 Linux LP64 little-endian, original binary32/binary64 operations and concrete selected software sqrt. The execution model is unrestricted; the safety domain does not clip it. Byte observations refer to original blocks/offsets/permissions, initialization, write prefixes and Mem.loadbytes/memval. No numerical orthogonality-improvement/error-bound, native-libm equivalence or CBMC recheck theorem selected. Frozen independently before attempts; only status/active_attempt are publication metadata.\n\n[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).\n')
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(c/'rocq/report/report.md').write_text('# Rocq questions\n\nOnly NoError and unconditional all-successor termination frozen. Proofs pending; no recheck.\n')
(c/'rocq/report/problem-report.md').write_text('# Frozen questions\n\nSafety uses an initialized writable matrix with arbitrary floating values. Termination has no argument/memory restriction. Both questions are independent and frozen before attempts. No functional relation or recheck selected.\n')
