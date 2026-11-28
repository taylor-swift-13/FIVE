
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');p.write_text(p.read_text().replace('apply waiting_immediate;','eapply waiting_immediate;'))
