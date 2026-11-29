
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_rmat_integrate_fi'
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
(c/'rocq/report').mkdir(parents=True)
spec=r"""From Stdlib Require Import List ZArith.
From compcert Require Import AST Integers Floats Values Memory.
From FiveRmatIntegrate.proof Require Import Obligations.
Import ListNotations. Open Scope Z_scope.
Definition FloatObject(count:nat)(perm:permission)(v:val)(m:mem):Prop:=exists b p,
 v=Vptr b p /\ Ptrofs.unsigned p+4*Z.of_nat count<=Ptrofs.modulus /\
 Mem.range_perm m b(Ptrofs.unsigned p)(Ptrofs.unsigned p+4*Z.of_nat count)Cur perm /\
 forall i:nat,(i<count)%nat->exists x:float32,
 Mem.load Mfloat32 m b(Ptrofs.unsigned p+4*Z.of_nat i)=Some(Vsingle x).
Definition Matrix:=FloatObject 9 Writable.
Definition Rates:=FloatObject 3 Readable.
Definition ValidInputs(args:list val)(m:mem):Prop:=exists rm omega dt,
 args=[rm;omega;Vsingle dt] /\ Matrix rm m /\ Rates omega m.
Definition NoError:Prop:=FiveRmatIntegrate.proof.Obligations.no_error_goal ValidInputs.
"""
term=Path('paparazzi/models/float_rmat_comp/rocq/termination/problem/Spec.v').read_text().replace('FiveRmatComp','FiveRmatIntegrate')
for name,text,goal,scope in [('no_error',spec,'NoError','Every reachable original Csem state progresses or normally returns, for an initialized writable nonwrapping 36-byte matrix, initialized readable nonwrapping 12-byte angular rates and arbitrary binary32 dt. Loads imply alignment. No separation of rm/omega; exact and aligned partial overlaps allowed. Arbitrary NaN/Inf/signed-zero values; no finite-only/orthogonality premise.'),('termination',term,'AllSuccessorsTerminate','For every raw machine argument list and CompCert memory, Acc holds over all original Csem successors, including invalid/stuck calls. No safety premise, fuel or selected evaluation order.')]:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True);(d/'Spec.v').write_text(text)
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\n{scope}\n\nCompCert 3.17 x86-64 Linux LP64 little-endian. Original initializer, float arithmetic, float_rmat_comp and final call order retained. The memcpy call is explicitly bound to the concrete fixed-36-byte C helper; its exact copy on the aligned disjoint scratch/caller objects must be proved. No native-libc implementation/full-firmware/hardware or numerical integration accuracy theorem selected. Byte semantics are original blocks/offsets/permissions, Mem.loadbytes/memval and actual write prefixes. Model domain unrestricted. Frozen before attempts; publication changes only status and active_attempt.\n\n[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).\n')
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(c/'rocq/report/report.md').write_text('# Frozen questions\n\nOnly NoError and unconditional all-successor termination frozen. Proofs pending; no recheck.\n')
(c/'rocq/report/problem-report.md').write_text('# Question scope\n\nSafety: initialized matrix/rates and arbitrary dt, including overlaps. Termination: all raw args/memory. Explicit fixed-size C memcpy binding; no general libc or numerical theorem. No recheck.\n')
