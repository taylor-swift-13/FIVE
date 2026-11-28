
from pathlib import Path
import json,hashlib,shutil
root=Path.cwd();c=root/'paparazzi/models/float_quat_derivative_lagrange';prev=root/'paparazzi/models/float_quat_integrate_fi'
(c/'rocq').mkdir()
def replace(s):return s.replace('float_quat_integrate_fi','float_quat_derivative_lagrange').replace('FiveQuatIntegrate','FiveQuatLagrange')
for name in ['no_error','termination']:
 d=c/'rocq'/name/'problem';d.mkdir(parents=True)
 for p in (prev/'rocq'/name/'problem').glob('*'):
  if p.suffix=='.v':(d/p.name).write_text(replace(p.read_text()))
 s=(prev/'rocq'/name/'problem/problem.md').read_text() if (prev/'rocq'/name/'problem/problem.md').exists() else ''
 if name=='no_error':
  p=d/'Spec.v';s=p.read_text();a=s.index('Definition ValidInputs')
  s=s[:a]+"""Definition ValidInputs(args:list val)(m:mem):Prop:=exists output rates input,
 args=[output;rates;input]/\\Quaternion output m/\\Rates rates m/\\Quaternion input m.
Definition NoError:Prop:=FiveQuatLagrange.proof.Obligations.no_error_goal ValidInputs.
"""
  p.write_text(s)
 text='# '+name+'\n\n'
 text+=('Initialized writable 16-byte output and input quaternion objects; initialized readable 12-byte rates. Nonwrapping, aligned single loads. No separation, finite-only or numerical-norm assumption. Input quaternion writability is an explicit sufficient precondition; the C function only reads it. All NaN and infinity values retained. Claim: absence of stuck/error states in every Csem execution.' if name=='no_error' else 'All argument lists and all memory states. Acc successor of the raw entry, including invalid-input executions. This states well-foundedness, independently of safety.')
 text+='\n\nFrozen before proof. No functional relation or per-ID recheck question.\n\n[Prepared source](../../../prepare/handoff.json), [model](../../../align/handoff.json), [statement](Spec.v).\n'
 (d/'statement.md').write_text(text)
 inputs=[c/'workflow-request.json',c/'prepare/handoff.json',c/'cbmc/handoff.json',c/'align/handoff.json',d/'Spec.v']
 (d/'provenance.json').write_text(json.dumps({'schema':'five-problem-provenance/1','files':[{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}for p in inputs]},indent=2)+'\n')
(d:=c/'rocq/report').mkdir()
(d/'problem-report.md').write_text('# Frozen questions\n\nOnly no_error and all-successor termination. Both statements are fixed independently before attempts. Safety admits aliases and every floating value, with explicit writable input-quaternion restriction; termination has no input restriction. No recheck generated.\n')
(d/'report.md').write_text('# Rocq\n\nQuestions frozen. Proofs pending.\n')
