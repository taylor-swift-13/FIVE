
from pathlib import Path
import json,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_inv_comp_norm_shortest';ref=root/'paparazzi/models/float_quat_comp_norm_shortest'
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
(c/'rocq/report').mkdir(parents=True)
for name,goal,scope in [('no_error','NoError','For initialized nonwrapping 16-byte quaternions at all three arguments, with Writable permissions and four binary32 loads each, every original Csem reachable state progresses or normally returns. This is an explicit sufficient writable-input restriction matching the reference chain; no separation, finite-only, unit-norm or sign premise. Exact and aligned partial overlaps allowed.'),('termination','AllSuccessorsTerminate','For every raw machine argument list and memory, Acc over all original Csem successors, including invalid/stuck calls. No safety premise, fuel or chosen evaluation order.')]:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True)
 (d/'Spec.v').write_text((ref/'rocq'/name/'problem/Spec.v').read_text().replace('FiveQuatComp','FiveQuatInvComp'))
 (d/'status.json').write_text(json.dumps({'schema':'five-proof-problem/1','status':'pending','active_attempt':None,'specification':'Spec.v','requested_goals':[goal]},indent=2)+'\n')
 (d/'report.md').write_text(f'# {goal}\n\n{scope}\n\nCompCert 3.17 x86-64 Linux LP64 little-endian. Original inverse composition signs, wrap comparison, norm > FLT_MIN branch and concrete software sqrt retained. No native-libm equivalence, unit-norm accuracy or high-level inverse/rotation relation selected. Byte observations are original blocks/offsets/permissions, write prefixes and Mem.loadbytes/memval. Model domain unrestricted. Frozen independently before attempts; publication changes only status and active_attempt.\n\n[Spec](Spec.v), [status](status.json), [prepared inputs](../../../prepare/handoff.json), [model](../../../align/handoff.json), [authoring costs](../../report/costs.json).\n')
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(c/'rocq/report/report.md').write_text('# Frozen questions\n\nOnly NoError and unconditional all-successor termination frozen; proofs pending. No recheck.\n')
(c/'rocq/report/problem-report.md').write_text('# Question scope\n\nSafety requires three initialized writable nonwrapping quaternions, including overlaps and arbitrary binary32 values. Read-only input objects are outside this sufficient frozen precondition. Termination covers all raw arguments/memory. No functional relation or recheck selected.\n')
