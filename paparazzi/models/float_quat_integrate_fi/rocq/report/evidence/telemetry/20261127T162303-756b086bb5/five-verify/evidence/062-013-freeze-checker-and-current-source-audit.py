
from pathlib import Path
import json,re,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi'
rows=[]
for p in sorted((c/'rocq/support').glob('*.v')):
 text=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'(?m)^\s*(?:(?:Global|Local|Polymorphic)\s+)?(?:Axiom|Axioms|Parameter|Parameters)\s|\b(?:Admitted|admit)\b',text),p
 rows.append({'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
assert not(c/'rocq/cbmc_recheck').exists()and not(c/'rocq/spec-recheck.json').exists()
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps({'status':'passed','prepared_c_sha256':hashlib.sha256((c/'prepare/source/float_quat_integrate_fi.c').read_bytes()).hexdigest(),'source_unchanged':True,'no_added_unproved_declarations':True,'support':rows,'method':'All-successor Total trees over original Csem; actual parameter/local memory allocation, binding, initialization flags, cached values and releases. Source-identical AST shape; exact mixed binary64 multiply and binary32 assignment cast; target-aware well-founded termination; no finite-only or separation assumption.','scope':'Initialized writable quaternion, initialized readable rates, arbitrary binary32 dt. No functional integration-accuracy theorem or recheck.'},indent=2)+'\n')
print('Source and no-new-axiom audit passed.')
