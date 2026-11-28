
from pathlib import Path
d=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support')
p=d/'Pending.v';p.write_text(p.read_text().replace('eeapply','eapply'))
p=d/'Live.v';p.write_text(p.read_text().replace('destruct IN as[EQ|[EQ|BAD]]','destruct IN as[IE|[IE|BAD]]'))
