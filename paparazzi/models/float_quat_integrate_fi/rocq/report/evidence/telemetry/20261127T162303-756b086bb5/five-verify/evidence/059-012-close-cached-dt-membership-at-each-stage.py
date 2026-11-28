
from pathlib import Path
p=Path('paparazzi/models/float_quat_integrate_fi/rocq/support/Body.v');p.write_text(p.read_text().replace('|cbn;auto|lia|]','|cbn;auto 20|lia|]'))
