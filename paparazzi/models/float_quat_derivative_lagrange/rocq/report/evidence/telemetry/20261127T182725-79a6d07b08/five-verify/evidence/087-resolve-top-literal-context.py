
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('inversion CT;cbn in EX;try discriminate;subst a;inversion RR.','inversion CT;subst;cbn in EX;try discriminate;subst a;inversion RR.');p.write_text(s)
