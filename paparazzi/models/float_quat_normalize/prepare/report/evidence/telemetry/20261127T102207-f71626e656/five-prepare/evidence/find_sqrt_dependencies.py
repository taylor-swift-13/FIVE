
from pathlib import Path
import os,json
r=Path('/home/yangfp/five')
print('SQRT_SOURCES')
for current,dirs,files in os.walk(r):
 if '.git' in dirs:dirs.remove('.git')
 for name in files:
  if name in {'sqrtf.c','sqrt.c','sqrt_data.c','sqrt_data.h','libm.h'}:
   print(str((Path(current)/name).relative_to(r)))
print('LOCAL_INCLUDES')
r=Path('/home/yangfp/.opam/five/lib/compcert/include')
print([p.name for p in r.iterdir()])
p=r/'float.h'
if p.exists():
 for i,l in enumerate(p.read_text().splitlines(),1):
  if 'FLT_MIN' in l or 'FLT_MAX' in l or 'FLT_RADIX' in l or 'FLT_MANT_DIG' in l:print(i,l)
print('BUILTIN_SQRT_DEFINITIONS')
r=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert')
for p in r.rglob('*.v'):
 if p.name=='Floats.v':continue
 lines=p.read_text(errors='replace').splitlines()
 hits=[(i,l) for i,l in enumerate(lines,1) if 'sqrt' in l.lower()]
 if hits:print(str(p.relative_to(r)),hits[:8])
