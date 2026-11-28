
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Live.v');s=p.read_text().replace('cbn[scalars In]in IN;intuition discriminate','cbn[scalars In]in IN;destruct IN as[EQ|[EQ|BAD]];try contradiction;subst id;vm_compute;discriminate');p.write_text(s)
