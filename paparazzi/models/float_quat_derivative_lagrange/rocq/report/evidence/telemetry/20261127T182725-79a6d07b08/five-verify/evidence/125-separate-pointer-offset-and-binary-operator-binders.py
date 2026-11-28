
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Expressions.v');p.write_text(p.read_text().replace('try contradiction;subst op.','try contradiction;subst.'))
