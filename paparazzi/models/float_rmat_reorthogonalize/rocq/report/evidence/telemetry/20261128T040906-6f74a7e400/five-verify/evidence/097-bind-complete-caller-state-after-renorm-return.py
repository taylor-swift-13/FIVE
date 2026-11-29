
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Calls.v');p.write_text(p.read_text().replace('live_frame _ _ _ _ _ _ _ L FR','live_frame original e bp mb mp m mf ready L FR'))
