
from pathlib import Path
r=Path('/home/yangfp/five')
for base in ['paparazzi/models/gh_update_ref_from_speed_sp/rocq','paparazzi/models/float_mat_inv_2d/rocq','examples/models/sum3/rocq']:
 p=r/base;print('TREE',base)
 for f in p.rglob('*.v'):
  if 'evidence' in f.parts or 'history' in f.parts:continue
  print(str(f.relative_to(r)),f.stat().st_size)
for rel in ['paparazzi/models/float_mat_inv_2d/rocq/termination/attempts/001/Proof.v','examples/models/sum3/rocq/support/Core.v','examples/models/sum3/rocq/support/PureProgress.v','examples/models/sum3/rocq/support/Termination.v']:
 p=r/rel
 if p.exists():print('FILE',rel);print(p.read_text()[:33000])
