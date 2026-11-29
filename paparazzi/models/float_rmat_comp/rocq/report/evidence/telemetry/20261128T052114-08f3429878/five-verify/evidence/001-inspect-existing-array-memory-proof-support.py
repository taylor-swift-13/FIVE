
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support')
for fn in ['Memory.v','Matrix.v','Init.v','Atomic.v','ClosureTermination.v','Closure.v','build.py','checker.py']:print('FILE',fn);print((p/fn).read_text())
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support')
print('OLDER_FILES',[x.name for x in p.iterdir()])
