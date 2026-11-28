
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Norm.v');s=p.read_text().replace('forall e m op a c x y,','forall e m op a c x y ty,').replace('m(Ebinop op a c tfloat)=','m(Ebinop op a c ty)=');p.write_text(s)
