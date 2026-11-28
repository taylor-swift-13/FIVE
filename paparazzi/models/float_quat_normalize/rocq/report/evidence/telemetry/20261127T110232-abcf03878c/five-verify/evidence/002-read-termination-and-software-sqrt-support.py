
from pathlib import Path
r=Path('/home/yangfp/five')
rels=['paparazzi/models/float_mat_inv_2d/rocq/support/Closure.v','paparazzi/models/float_mat_inv_2d/rocq/support/Contract.v','paparazzi/models/float_mat_inv_2d/rocq/support/Certificates.v','paparazzi/models/gh_update_ref_from_speed_sp/rocq/no_error/attempts/002/Proof.v','paparazzi/models/gh_update_ref_from_speed_sp/rocq/termination/attempts/001/Proof.v','paparazzi/models/gh_update_ref_from_speed_sp/rocq/no_error/problem/Spec.v','examples/models/sum3/rocq/termination/attempts/001/Proof.v']
for rel in rels:
 p=r/rel
 if p.exists():print('FILE',rel);print(p.read_text()[:25000])
print('SUPPORT_CANDIDATES')
for base in ['paparazzi/report','shared']:
 for p in (r/base).rglob('*.v'):
  if 'evidence' in p.parts or 'history' in p.parts:continue
  if any(w in p.name.lower() for w in ['sqrt','termination','loopfree','sound','safety','certificate','generic','closure']):print(str(p.relative_to(r)),p.stat().st_size)
