
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('H:deref_loc _ _ _ _ _ _ _ _ _','H:deref_loc _ _ _ _ _ _ _ _');p.write_text(s)
