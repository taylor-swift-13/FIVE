
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Expressions.v');p.write_text(p.read_text().replace('rewrite slot_simple;reflexivity','rewrite slot_simple,slot_type;reflexivity'))
