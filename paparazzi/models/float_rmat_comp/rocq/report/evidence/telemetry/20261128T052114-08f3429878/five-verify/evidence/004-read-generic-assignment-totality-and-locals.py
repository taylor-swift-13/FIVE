
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
for fn in ['Locals.v','Atomic.v']:print('FILE',fn);print((p/fn).read_text())
p=Path('paparazzi/models/float_rmat_of_quat/rocq/support')
for fn in ['Call.v','Body.v']:print('FILE',fn);print((p/fn).read_text()[:13000])
