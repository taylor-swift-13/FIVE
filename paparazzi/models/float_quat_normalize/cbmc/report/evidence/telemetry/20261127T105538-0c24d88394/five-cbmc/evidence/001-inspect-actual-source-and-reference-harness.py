
from pathlib import Path
r=Path('/home/yangfp/five');c=r/'paparazzi/models/float_quat_normalize'
for rel in ['prepare/source/float_quat_normalize.c','prepare/source/five_sqrtf.c']:
 print('FILE',rel);print((c/rel).read_text())
for rel in ['examples/models/sum3/cbmc/harness.c','paparazzi/models/float_mat_inv_2d/cbmc/harness.c']:
 p=r/rel
 if p.exists():print('REFERENCE',rel,p.read_text()[:5000])
