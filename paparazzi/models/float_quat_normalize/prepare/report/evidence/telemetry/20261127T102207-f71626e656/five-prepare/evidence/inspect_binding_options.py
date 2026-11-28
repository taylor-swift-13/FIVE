
from pathlib import Path
import json,subprocess,shutil
root=Path('/home/yangfp/five');up=root/'_build/paparazzi/upstream'
print('UPSTREAM_SOURCE_STATE',subprocess.check_output(['git','-C',str(up),'status','--porcelain','--','sw/airborne/math/pprz_algebra_float.h','sw/airborne/math/pprz_algebra.h','COPYING'],text=True))
for rel in ['paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/bindings.json','paparazzi/models/float_mat_inv_2d/prepare/source/bindings.json']:
 p=root/rel
 if p.exists():
  d=json.loads(p.read_text());print('BINDINGS',rel)
  for k,v in d.items():
   if 'extern' in k or 'binding' in k or 'preprocess' in k:print(k,json.dumps(v))
for p in [Path('/home/yangfp/.opam/five/bin/ccomp'),Path('/home/yangfp/.opam/five/bin/clightgen'),Path('/home/yangfp/.opam/five/lib/compcert'),Path('/home/yangfp/.opam/five/share/compcert')]:
 print('TOOL_LOCATION',str(p),p.exists(),str(p.resolve()) if p.exists() else None)
 if p.is_dir():print('CONTENTS',[q.name for q in p.iterdir()][:35])
print('COPYING', (up/'COPYING').exists())
