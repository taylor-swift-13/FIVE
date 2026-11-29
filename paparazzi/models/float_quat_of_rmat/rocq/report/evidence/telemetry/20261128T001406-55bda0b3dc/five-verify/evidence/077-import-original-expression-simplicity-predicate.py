
from pathlib import Path
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support/Conditions.v');p.write_text(p.read_text().replace('Csem Cexec.','Csem Cexec Cstrategy.'))
