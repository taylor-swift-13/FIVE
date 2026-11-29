
from pathlib import Path
r=Path('paparazzi/models/float_quat_vmult/rocq/support')
for f in ['Contract.v','Call.v']:print('FILE',f);print((r/f).read_text())
r=Path('paparazzi/models/float_quat_inv_comp_norm_shortest/rocq/support')
for f in ['Frame.v','QuatMemory.v']:print('FILE',f);print((r/f).read_text())
