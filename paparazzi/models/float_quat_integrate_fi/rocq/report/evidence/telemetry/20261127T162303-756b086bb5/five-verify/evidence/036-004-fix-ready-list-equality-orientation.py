
from pathlib import Path
p=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Live.v');p.write_text(p.read_text().replace('destruct IN as[EQ|IN];[contradiction|].','destruct IN as[EQ|IN];[congruence|].'))
