
from pathlib import Path
import hashlib,json
root=Path('/home/yangfp/five')
for rel in ['paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/five_sqrtf.c','paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/five_sqrtf.h','paparazzi/models/gh_update_ref_from_speed_sp/prepare/source/bindings.json']:
 p=root/rel;print('FILE',rel,'EXISTS',p.exists())
 if p.exists():
  print('SHA256',hashlib.sha256(p.read_bytes()).hexdigest())
  for i,l in enumerate(p.read_text().splitlines(),1):print(f'{i}: {l}')
p=Path('/home/yangfp/.opam/five/lib/coq/user-contrib/compcert/common/Builtins0.v')
lines=p.read_text().splitlines()
for lo,hi in [(394,412),(424,440),(462,475)]:
 for n in range(lo,hi+1):print(f'BUILTINS {n}: {lines[n-1]}')
