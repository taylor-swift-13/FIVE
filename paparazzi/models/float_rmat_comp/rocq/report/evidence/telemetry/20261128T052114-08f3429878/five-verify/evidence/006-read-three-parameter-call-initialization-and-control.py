
from pathlib import Path
for p in [Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Init.v'),Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Expressions.v'),Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Body.v')]:
 s=p.read_text();print('FILE',p);print(s[:15000]if p.name!='Body.v'else s[-6500:])
