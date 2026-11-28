
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/Locals.v')
p.write_text(p.read_text().replace("injection E' as B T;subst bb'","injection E' as B;subst bb'"))
