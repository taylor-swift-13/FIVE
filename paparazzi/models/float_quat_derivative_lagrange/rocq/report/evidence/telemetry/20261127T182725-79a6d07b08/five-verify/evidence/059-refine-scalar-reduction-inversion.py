
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('all:match goal with H:deref_loc','all:try match goal with H:deref_loc').replace('forall from C a ty v,\n context','forall from C a (ty:type) v,\n context');p.write_text(s)
