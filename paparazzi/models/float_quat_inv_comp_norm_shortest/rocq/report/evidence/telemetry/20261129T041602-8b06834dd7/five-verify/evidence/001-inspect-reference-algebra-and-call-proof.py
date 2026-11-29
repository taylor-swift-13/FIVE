
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support')
for fn in ['Algebra.v','Body.v','Entry.v','build.py']:print('FILE',fn);print((p/fn).read_text())
