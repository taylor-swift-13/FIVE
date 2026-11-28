
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/no_error/attempts/001/Proof.v');p.write_text(p.read_text().replace('split;[vm_compute;lia|]','split;[change(16<=18446744073709551616);lia|]'))
