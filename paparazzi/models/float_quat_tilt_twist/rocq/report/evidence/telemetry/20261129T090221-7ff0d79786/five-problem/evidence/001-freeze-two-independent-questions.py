
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_tilt_twist';ref=root/'paparazzi/models/float_quat_inv_comp_norm_shortest'
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
(c/'rocq/report').mkdir(parents=True)
for name,goal,scope in [('no_error','NoError','For three initialized writable nonwrapping 16-byte quaternion objects (tilt, twist and quat), every reachable original Csem state progresses or normally returns. All four component loads are binary32 values. Exact and aligned partial overlaps allowed among both outputs and input. This explicit sufficient domain requires writable input and initialized outputs; no finite-only, unit-norm or geometric premise.'),('termination','AllSuccessorsTerminate','For every raw machine argument list and CompCert memory, Acc over all original Csem successors, including invalid/stuck calls. No safety premise, fuel or chosen evaluation order.')]:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True)
 s=(ref/'rocq'/name/'problem/Spec.v').read_text().replace('FiveQuatInvComp','FiveTiltTwist')
 (d/'Spec.v').write_text(s)
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\n{scope}\n\nCompCert 3.17 x86-64 Linux LP64 little-endian. Original structs, local initialization, source call/write order and concrete software sqrt retained. Byte observations are original blocks/offsets/permissions, Mem.loadbytes/memval and actual write prefixes. Model domain unrestricted. No numerical geometric decomposition, native libm or hardware-equivalence theorem selected. Frozen before attempts; publication changes only status and active_attempt.\n\n[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).\n')
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(c/'rocq/report/report.md').write_text('# Frozen questions\n\nOnly NoError and unconditional all-successor termination frozen; proofs pending. No recheck.\n')
(c/'rocq/report/problem-report.md').write_text('# Question scope\n\nThree initialized writable quaternions, all aligned overlaps allowed. This sufficient safety domain excludes read-only input and uninitialized caller outputs. Termination covers all raw arguments/memory. No geometric relation or recheck selected.\n')
