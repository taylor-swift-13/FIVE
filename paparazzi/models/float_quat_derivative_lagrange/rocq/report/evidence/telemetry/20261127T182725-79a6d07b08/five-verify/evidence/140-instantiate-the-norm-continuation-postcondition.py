
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Body.v');p.write_text(p.read_text().replace(' - exact CALL.',' - exact(CALL Q).'))
