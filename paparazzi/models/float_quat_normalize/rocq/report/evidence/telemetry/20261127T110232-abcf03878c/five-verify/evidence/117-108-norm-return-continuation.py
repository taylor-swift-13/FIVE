
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Norm.v');p.write_text(p.read_text().replace('rewrite call_cont_is_call_cont by exact BASE.','assert(CB:call_cont base=base)by(destruct base;cbn in *;tauto).\n     rewrite CB.'))
