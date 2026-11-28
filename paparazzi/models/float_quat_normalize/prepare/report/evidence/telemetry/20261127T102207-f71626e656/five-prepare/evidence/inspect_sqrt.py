
from pathlib import Path
r=Path('/home/yangfp/.opam/five')
for rel in ['lib/compcert/include/math.h','lib/coq/user-contrib/compcert/lib/Floats.v','lib/coq/user-contrib/compcert/common/Builtins.v','lib/rocq/user-contrib/compcert/lib/Floats.v']:
 p=r/rel
 if p.exists():
  print('FILE',str(p))
  for i,l in enumerate(p.read_text(errors='replace').splitlines(),1):
   if 'sqrt' in l or (rel.endswith('math.h') and i<45):print(i,l)
for p in [Path('/home/yangfp/.opam/five/.opam-switch/sources/compcert.3.17'),Path('/home/yangfp/compcert'),Path('/opt/compcert')]:
 print('SOURCE_ROOT',p,p.exists())
 if p.exists():print([q.name for q in p.iterdir()][:20])
print('FIXED_SQRT_SOURCE')
p=Path('/home/yangfp/five/paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/five_sqrtf.c')
if p.exists():print(p.read_text())
