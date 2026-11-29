
from pathlib import Path
import json,hashlib,re,sys
root=Path.cwd();c=root/'paparazzi/models/float_quat_inv_comp_norm_shortest';sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for row in h['outputs']:assert sha(c/row['path'])==row['sha256']
bindings=json.loads((c/'prepare/source/bindings.json').read_text())
assert sha(c/bindings['source'])==bindings['sha256']
for row in bindings['dependencies']:assert sha(c/row['path'])==row['sha256']
for n in ['no_error','termination']:
 for row in json.loads((c/'rocq'/n/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
sys.path.insert(0,str(c/'rocq/support'));import build,checker
rows=build.graph([t['proof']for t in checker.TARGETS]+['FiveQuatInvCompProof.Closure'])
for q,p in rows:
 s=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',s),(q,p)
print(json.dumps({'local_modules':len(rows),'source_sha256':bindings['sha256'],'all_current_handoffs_and_specs':'match','unproved_declarations_added':False}))
