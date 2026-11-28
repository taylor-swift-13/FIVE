
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Body.v');p.write_text(p.read_text().replace(' Show.\n rewrite zle_true;',' rewrite CallAssign.same_float_cast.\n rewrite zle_true;'))
