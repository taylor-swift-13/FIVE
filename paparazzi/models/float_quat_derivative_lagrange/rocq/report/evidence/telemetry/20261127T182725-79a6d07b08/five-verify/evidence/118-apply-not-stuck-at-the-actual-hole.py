
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');p.write_text(p.read_text().replace('apply assignment_not_stuck;exact INV.','eapply assignment_not_stuck;eauto.'))
