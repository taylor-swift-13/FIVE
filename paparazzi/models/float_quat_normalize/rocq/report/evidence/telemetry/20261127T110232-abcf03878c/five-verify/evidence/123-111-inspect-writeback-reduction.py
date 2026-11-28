
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Body.v');p.write_text(p.read_text().replace(' rewrite zle_true;[rewrite ST;reflexivity|].',' Show.\n rewrite zle_true;[rewrite ST;reflexivity|].'))
