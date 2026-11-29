
from pathlib import Path
import json,hashlib,re,sys
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp_inv'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage in ['prepare','cbmc','align']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for row in h['outputs']:assert sha(c/row['path'])==row['sha256']
for n in ['no_error','termination']:
 for row in json.loads((c/'rocq'/n/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
sys.path.insert(0,str(c/'rocq/support'));import build,checker
rows=build.graph([t['proof']for t in checker.TARGETS]+['FiveRmatCompInvProof.Closure'])
for q,p in rows:
 s=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',s),(q,p)
audit=json.loads((c/'rocq/report/evidence/source-scope-audit.json').read_text())
assert audit['prepared_c_sha256']==sha(c/'prepare/source/float_rmat_comp_inv.c')
print(json.dumps({'local_modules':len(rows),'source_sha256':audit['prepared_c_sha256'],'source_and_frozen_questions':'match','unproved_declarations_added':False}))
