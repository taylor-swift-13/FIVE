
from pathlib import Path
import json,re
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_norm_shortest'
for row in json.loads((c/'rocq/report/evidence/checked/001/sources.json').read_text())['files']:
 s=re.sub(r'\(\*.*?\*\)','',(root/row['path']).read_text(),flags=re.S)
 matches=list(re.finditer(r'\b(?:Admitted|admit|Axiom|Axioms|Parameter)\b',s))
 if matches:
  print(row['path'])
  for m in matches:print(repr(s[max(0,m.start()-65):m.end()+65]))
