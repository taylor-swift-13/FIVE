
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Algebra.v');p.write_text(p.read_text().replace('Import ListNotations.','Import ListNotations. Local Open Scope nat_scope.'))
