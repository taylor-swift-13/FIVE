
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('Section PREFIX.','Local Opaque QE.ge half.\nSection PREFIX.');p.write_text(s)
