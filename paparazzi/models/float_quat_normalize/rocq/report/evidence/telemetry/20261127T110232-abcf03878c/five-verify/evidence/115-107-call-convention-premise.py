
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Norm.v');p.write_text(p.read_text().replace('(cc:=cc_default)','(cconv:=cc_default)'))
