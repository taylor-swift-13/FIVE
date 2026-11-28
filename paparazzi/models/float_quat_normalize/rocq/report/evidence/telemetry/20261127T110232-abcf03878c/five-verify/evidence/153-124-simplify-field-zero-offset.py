
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/no_error/attempts/001/Proof.v');p.write_text(p.read_text().replace('replace(Ptrofs.unsigned p+4*0)with(Ptrofs.unsigned p)by lia;assumption.','cbn;try rewrite Z.add_0_r;assumption.'))
