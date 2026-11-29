
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
for fn in ['Memory.v','Matrix.v','Init.v']:print('FILE',fn);print((p/fn).read_text())
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
for fn in ['Syntax.v','Stores.v']:print('FILE',fn);print((p/fn).read_text())
