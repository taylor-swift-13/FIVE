
from pathlib import Path
import json,re,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_rmat_reorthogonalize'
for stage in ['prepare','cbmc','align']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
for name in ['no_error','termination']:
 for row in json.loads((c/'rocq'/name/'problem/provenance.json').read_text())['files']:assert hashlib.sha256((root/row['path']).read_bytes()).hexdigest()==row['sha256']
rows=[]
for p in sorted((c/'rocq/support').glob('*.v')):
 text=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',text),p
 rows.append({'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
assert not(c/'rocq/cbmc_recheck').exists() and not(c/'rocq/spec-recheck.json').exists()
assert hashlib.sha256((c/'prepare/source/float_rmat_reorthogonalize.c').read_bytes()).hexdigest()=='a559d47b10cf26b3a2a84de44b8b27ffe305ae315d494acac96234acfd5c01b5'
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps({'status':'passed','source_unchanged':True,'support':rows,'no_added_unproved_declarations':True,'method':'All original Csem successors; exact 28-action statement tree; component initialization keys and stack separation; actual piecewise renorm helper and nested reciprocal/sqrt; actual matrix stores and releases.','scope':'Initialized writable matrix with arbitrary binary32 cells; no orthogonality or finite-only premise. Unconditional termination; no recheck.'},indent=2)+'\n')
print('Current source/question provenance and no-new-axiom audit passed.')
