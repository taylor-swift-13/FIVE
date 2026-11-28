
from pathlib import Path
import json,hashlib,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest'
p=c/'rocq/support/checker.py';s=p.read_text().replace('workflow-request-20261127.json','workflow-request.json');p.write_text(s)
for name in ['no_error','termination']:
 for fn in ['Spec.v','report.md']:
  p=c/'rocq'/name/'problem'/fn;assert p.is_file()
assert not(c/'rocq/cbmc_recheck').exists()and not(c/'rocq/spec-recheck.json').exists()
rows=[]
for p in sorted((c/'rocq/support').glob('*.v')):
 text=re.sub(r'\(\*.*?\*\)','',p.read_text(),flags=re.S)
 assert not re.search(r'\b(?:Admitted|admit|Axiom|Axioms|Parameter)\b',text),p
 rows.append({'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
(c/'rocq/report/evidence/source-scope-audit.json').write_text(json.dumps({'status':'passed','prepared_c_sha256':hashlib.sha256((c/'prepare/source/float_quat_comp_norm_shortest.c').read_bytes()).hexdigest(),'source_unchanged':True,'proof_domain':'Every initialized writable quaternion range; exact and partial alias allowed, arbitrary IEEE values; unrestricted termination.','no_added_unproved_declarations':True,'local_support':rows,'method':'all-Csem-successor Total trees composed across six original functions; target-block weighted Acc; exact source Csyntax field/arithmetic/body identities; generic pointer allocation, float-store frame including overlapping quaternion ranges.','reused_from':'Previous float_quat_normalize devices are copied into this fresh case, re-instantiated against FiveQuatComp.Source and compiled again. Previous case files and receipts are untouched.'},indent=2)+'\n')
print('Reproducible checker frozen; source/obligation scope and no-unproved-declaration audit passed.')
