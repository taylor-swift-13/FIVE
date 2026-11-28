
from pathlib import Path
r=Path('/home/yangfp/five')
for rel in ['examples/models/sum3/rocq/no_error/problem/Spec.v','examples/models/sum3/rocq/termination/problem/Spec.v','examples/models/sum3/rocq/no_error/problem/status.json','paparazzi/models/float_mat_inv_2d/rocq/no_error/problem/Spec.v','paparazzi/models/float_mat_inv_2d/rocq/termination/problem/Spec.v','paparazzi/models/float_quat_normalize/align/model/proof/Obligations.v']:
 p=r/rel
 if p.exists():print('FILE',rel);print(p.read_text()[:14000])
