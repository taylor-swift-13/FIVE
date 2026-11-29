
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Cells.v');p.write_text(p.read_text().replace('rewrite LOOK,dec_eq_true;','rewrite LOOK;repeat rewrite dec_eq_true;'))
