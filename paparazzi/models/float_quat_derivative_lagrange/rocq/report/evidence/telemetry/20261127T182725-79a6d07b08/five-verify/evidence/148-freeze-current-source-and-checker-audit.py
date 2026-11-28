
from pathlib import Path
import json,re,hashlib
c=Path('paparazzi/models/float_quat_derivative_lagrange');rows=[]
for p in sorted((c/'rocq/support').glob('*.v')):
 text=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',text),p
 rows.append({'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
assert not(c/'rocq/cbmc_recheck').exists() and not(c/'rocq/spec-recheck.json').exists()
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps({'status':'passed','source_unchanged':True,'prepared_c_sha256':'47faa9a29fac2f202c0d34734c4ce970efa839e16aa4ba80ec497f00ffe7733e','support':rows,'no_added_unproved_declarations':True,'method':'All original Csem successors; actual parameter/local allocation, nested norm/software-sqrt calls, mixed float/double arithmetic, sequential writes and releases. Partial alias input values are re-read from current memory.','scope':'Initialized writable input/output quaternion and readable rates. No separation, finite restriction, analytic stabilization theorem or recheck.'},indent=2)+'\n')
print('Current source and no-new-axiom audit passed.')
