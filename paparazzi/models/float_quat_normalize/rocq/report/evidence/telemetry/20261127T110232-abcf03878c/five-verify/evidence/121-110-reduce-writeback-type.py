
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Body.v');p.write_text(p.read_text().replace('rewrite R;cbn[commit typeof].','rewrite R;cbn[commit typeof field].'))
