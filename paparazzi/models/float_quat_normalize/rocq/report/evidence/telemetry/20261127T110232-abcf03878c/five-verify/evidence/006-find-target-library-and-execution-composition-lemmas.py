
from pathlib import Path
import os,re
r=Path('/home/yangfp/five')
found=[]
for current,dirs,files in os.walk(r):
 if '.git' in dirs:dirs.remove('.git')
 if 'TargetTermination.v' in files:found.append(str((Path(current)/'TargetTermination.v').relative_to(r)))
print('TARGET',sorted(found,key=lambda p:('evidence' in p,len(p)))[:5])
for rel in ['paparazzi/relations/guidance_mode/support/allorder/StandaloneCallShell.v','paparazzi/relations/guidance_mode/support/allorder/CallfreeExecution.v','paparazzi/relations/guidance_mode/support/allorder/BlockExecution.v','paparazzi/relations/guidance_mode/support/allorder/LeafInstances.v']:
 p=r/rel;print('DEFINITIONS',rel)
 for i,l in enumerate(p.read_text().splitlines(),1):
  if l.startswith(('From ','Require ','Definition ','Lemma ','Theorem ','Record ','Ltac ')):print(i,l)
 print(p.read_text()[:4500])
s1=(r/'paparazzi/models/float_quat_normalize/align/model/Source.v').read_text()
s2=(r/'paparazzi/models/gh_update_ref_from_speed_sp/align/model/Source.v').read_text()
block=lambda t:re.search(r'Definition f_five_sqrtf :=.*?(?=Definition f_|Definition composites)',t,re.S).group()
print('HELPER_TEXT_EQUAL',block(s1)==block(s2))
for name in ['_x','_view','_FiveSqrtBits','_f','_u']:
 pat=r'Definition '+re.escape(name)+r' : ident := ([0-9]+)'
 print(name,re.search(pat,s1).group(1),re.search(pat,s2).group(1))
