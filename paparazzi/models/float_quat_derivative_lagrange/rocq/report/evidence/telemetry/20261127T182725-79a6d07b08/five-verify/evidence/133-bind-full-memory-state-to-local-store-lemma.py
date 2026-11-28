
from pathlib import Path
d=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support')
p=d/'Expressions.v';s=p.read_text().replace('live_local_store _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ L F IN LOOK ST','live_local_store original e so sr sq ob op rb rp qb qp m mf ready id b x L F IN LOOK ST');p.write_text(s)
p=d/'Body.v';s=p.read_text().replace('live_local_store _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ LF','live_local_store original e so sr sq ob op rb rp qb qp mf ms ready QS._c cb x LF');p.write_text(s)
