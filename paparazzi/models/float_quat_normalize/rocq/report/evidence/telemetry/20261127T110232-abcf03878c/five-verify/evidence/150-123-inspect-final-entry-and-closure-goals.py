
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/no_error/attempts/001/Proof.v');p.write_text(p.read_text().replace('unfold offset in RANGE.','unfold offset,base in RANGE.'))
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Closure.v');p.write_text(p.read_text().replace('split;[cbn[allowed];auto|exact I].','split;[cbn[allowed];auto|exact I].\n all: Show.'))
