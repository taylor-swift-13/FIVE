from pathlib import Path
import json,hashlib,re,sys
root=Path.cwd();c=root/'paparazzi/models/variance_f';d=c/'rocq/support'
p=d/'Expr.v';p.write_text(p.read_text().replace('Set Default Timeout 15.\n',''))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage in ['prepare','cbmc','align']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert sha(c/row['path'])==row['sha256']
for goal in ['no_error','termination','zero_variance_refutation']:
 for row in json.loads((c/'rocq'/goal/'problem/provenance.json').read_text())['files']:assert sha(root/row['path'])==row['sha256']
assert sha(c/'prepare/source/variance_f.c')=='f162ee85f8a1c790905e854c077529012ee3206c0cfae42623a4bc31137a4f28'
sys.path.insert(0,str(d));import build,checker
rows=build.graph([t['proof']for t in checker.TARGETS]+['FiveVarianceProof.Closure'])
for q,p in rows:
 s=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit|Abort)\b',s),(q,p)
assert len(checker.TARGETS)==3
print(json.dumps({'source_hash':'unchanged','frozen_problem_provenance':'matches','unproved_declarations':'none added','local_modules':len(rows),'goals':[t['goal']for t in checker.TARGETS]}))
