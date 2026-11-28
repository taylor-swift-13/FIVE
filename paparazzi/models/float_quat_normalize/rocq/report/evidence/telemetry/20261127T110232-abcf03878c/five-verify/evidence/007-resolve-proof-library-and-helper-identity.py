
from pathlib import Path
import re,difflib
r=Path('/home/yangfp/five');s=__import__('json').loads(Path('/tmp/five-quat-workflow-state.json').read_text());run=Path(s['runs']['five-verify'])
p=run/'logs/006-find-target-library-and-execution-composition-lemmas.stdout.log'
for l in p.read_text().splitlines():
 if l.startswith('TARGET'):print(l)
def block(t):
 a=t.index('Definition f_five_sqrtf :=');b=t.index('|}.',a)+3;return t[a:b]
x=block((r/'paparazzi/models/float_quat_normalize/align/model/Source.v').read_text());y=block((r/'paparazzi/models/gh_update_ref_from_speed_sp/align/model/Source.v').read_text())
print('FUNCTION_BODY_TEXT_IDENTICAL',x==y)
if x!=y:print('\n'.join(list(difflib.unified_diff(y.splitlines(),x.splitlines()))[:50]))
for rel in ['paparazzi/relations/guidance_mode/support/allorder/StandaloneCallShell.v','paparazzi/relations/guidance_mode/support/allorder/CallfreeExecution.v']:
 lines=(r/rel).read_text().splitlines();print('FILE',rel)
 for i,l in enumerate(lines):
  if l.startswith(('Theorem ','Definition ','Lemma ')):
   print('\n'.join(lines[i:min(i+9,len(lines))]))
