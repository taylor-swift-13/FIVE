
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');p.write_text(p.read_text().replace('rewrite RV;unfold commit;rewrite LT,DT,CAST.','rewrite RV;unfold commit;rewrite DT,CAST.'))
