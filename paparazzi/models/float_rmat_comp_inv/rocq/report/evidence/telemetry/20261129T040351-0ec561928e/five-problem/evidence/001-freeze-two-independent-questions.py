
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp_inv'
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
(c/'rocq/report').mkdir(parents=True)
spec=r"""From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveRmatCompInv.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition Matrix(perm:permission)(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+36<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+36)Cur perm /\
 forall i:nat,(i<9)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists out a b,
 args=[out;a;b] /\ Matrix Writable out m /\ Matrix Readable a m /\ Matrix Readable b m.
Definition NoError:Prop:=FiveRmatCompInv.proof.Obligations.no_error_goal ValidInputs.
"""
term=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/termination/problem/Spec.v').read_text().replace('FiveRmatReorth','FiveRmatCompInv')
for name,text,goal,scope in [('no_error',spec,'NoError','Every original Csem reachable state progresses or is a normal return, for initialized nonwrapping 36-byte output (writable) and two initialized nonwrapping 36-byte inputs (readable). All nine loads are binary32 values, implying alignment. Exact aliases and aligned partial overlaps are allowed without separation. Arbitrary values include NaN/Inf and signed zeros.'),('termination',term,'AllSuccessorsTerminate','For every raw machine argument list and CompCert memory, Acc holds over every original Csem successor, including invalid/stuck calls. No safety precondition, fuel or chosen evaluation order.')]:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True);(d/'Spec.v').write_text(text)
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\n{scope}\n\nCompCert 3.17 x86-64 Linux LP64 little-endian, original float operations and sequential stores. The execution domain remains unrestricted. Byte observations use original blocks/offsets/permissions, initialization, write prefixes and Mem.loadbytes/memval. No mathematical matrix-product correctness under alias, orthogonality relation or CBMC recheck selected. Frozen independently before attempts. Only status and active_attempt may change on publication.\n\n[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).\n')
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(c/'rocq/report/report.md').write_text('# Rocq questions\n\nOnly NoError and unconditional all-successor termination frozen. Proofs pending; no recheck.\n')
(c/'rocq/report/problem-report.md').write_text('# Frozen questions\n\nSafety requires initialized readable input matrices and initialized writable output; arbitrary aligned overlaps allowed. Termination has no input/memory restriction. Questions frozen before attempts. No functional relation or recheck selected.\n')
