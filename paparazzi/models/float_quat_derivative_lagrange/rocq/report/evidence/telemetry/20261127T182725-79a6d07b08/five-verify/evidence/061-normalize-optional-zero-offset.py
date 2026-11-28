
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('rewrite Ptrofs.unsigned_zero in *;','rewrite ?Ptrofs.unsigned_zero in *;');p.write_text(s)
