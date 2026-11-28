
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('subst from;inversion CT;discriminate.','subst from;inversion CT;subst;cbn in EX;discriminate.');p.write_text(s)
