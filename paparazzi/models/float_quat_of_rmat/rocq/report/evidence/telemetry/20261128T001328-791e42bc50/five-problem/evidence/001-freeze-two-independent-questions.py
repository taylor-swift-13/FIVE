
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat';prev=root/'paparazzi/models/float_quat_derivative_lagrange'
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
(c/'rocq/report').mkdir(parents=True)
q=(prev/'rocq/no_error/problem/Spec.v').read_text().split('Definition Rates')[0].replace('FiveQuatLagrange','FiveQuatOfRmat')
q+=r"""Definition Matrix(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+36<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+36)Cur Readable /\
 forall i:nat,(i<9)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition ValidInputs(args:list val)(m:mem):Prop:=exists q rm,
 args=[q;rm]/\Quaternion q m/\Matrix rm m.
Definition NoError:Prop:=FiveQuatOfRmat.proof.Obligations.no_error_goal ValidInputs.
"""
t=(prev/'rocq/termination/problem/Spec.v').read_text().replace('FiveQuatLagrange','FiveQuatOfRmat')
for name,spec,goal,scope in [
 ('no_error',q,'NoError','For initialized writable nonwrapping 16-byte output quaternion and initialized readable nonwrapping 36-byte input matrix, every original Csem reachable state progresses or is a normal return. Initialized single loads imply field alignment. No separation, finite-only, orthogonality, positive trace or numerical-stability premise. Exact and aligned partial aliases and NaN/Inf are allowed. Output initialization is an explicit sufficient proof restriction.'),
 ('termination',t,'AllSuccessorsTerminate','For every machine argument list and every CompCert memory, Acc holds over all original Csem successors of the raw entry. Includes invalid/stuck inputs; safety is a separate goal. No fuel or selected evaluation order.')]:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True);(d/'Spec.v').write_text(spec)
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\n{scope}\n\nCompCert 3.17 x86-64 Linux LP64 little-endian, original binary32/binary64 operations and concrete selected software sqrt. The execution model accepts unrestricted machine arguments/memory; the safety precondition does not clip it. Actual block/offset/permissions, initialization, write prefixes and Mem.loadbytes/memval are preserved by the intended execution-correspondence claim.\n\nNo numeric round-trip, unit-norm, libm-equivalence or CBMC recheck theorem is selected. Frozen independently before attempts. Status/active_attempt are publication metadata only.\n\n[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [shared authoring costs](../../report/costs.json).\n')
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(c/'rocq/report/report.md').write_text('# Rocq questions\n\nOnly NoError and all-successor termination frozen. Proofs pending. No recheck question generated.\n')
(c/'rocq/report/problem-report.md').write_text('# Frozen questions\n\nSafety uses initialized writable output quaternion and readable matrix with arbitrary floating values and aliases. Termination has no input/memory restriction. Both questions are independent and frozen before attempts. No recheck or functional relation selected.\n')
