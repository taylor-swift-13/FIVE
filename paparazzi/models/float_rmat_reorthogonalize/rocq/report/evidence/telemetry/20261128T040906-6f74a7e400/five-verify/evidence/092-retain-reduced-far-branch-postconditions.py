
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Renorm.v');p.write_text(p.read_text().replace('destruct(far n)eqn:FAR;rewrite FAR in END','destruct(far n)eqn:FAR'))
