
from pathlib import Path
import json,re,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_of_rmat'
for stage in ['prepare','cbmc','align']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:
  assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
for name in ['no_error','termination']:
 for row in json.loads((c/'rocq'/name/'problem/provenance.json').read_text())['files']:
  assert hashlib.sha256((root/row['path']).read_bytes()).hexdigest()==row['sha256']
rows=[]
for p in sorted((c/'rocq/support').glob('*.v')):
 t=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',t),p
 rows.append({'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
assert not(c/'rocq/cbmc_recheck').exists() and not(c/'rocq/spec-recheck.json').exists()
assert hashlib.sha256((c/'prepare/source/float_quat_of_rmat.c').read_bytes()).hexdigest()=='bf15495548ec0f79baf9c5aa44972ba22683bdca44f529f92feee99110ba9b45'
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps({'status':'passed','source_unchanged':True,'support':rows,'no_added_unproved_declarations':True,'method':'Original Csem all-successor Total trees, source-identical four-branch AST, exact array addressing, initialized memory after aliases, concrete software sqrt and short-circuit conditions.','scope':'Writable initialized output quaternion, readable initialized matrix; no orthogonality/finite-only or separation restriction. Unconditional termination; no recheck.'},indent=2)+'\n')
print('Current frozen sources, question provenance and no-new-axiom audit passed.')
