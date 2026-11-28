
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Body.v');p.write_text(p.read_text().replace('apply Control.skip_sequence_total;apply tail_total.','apply Control.skip_sequence_total;eapply tail_total with(original:=original)(bp:=bp)(bn:=bn)(b:=b)(p:=p)(r:=res).'))
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Closure.v');p.write_text(p.read_text().replace('Ctypes Csyntax','Ctypes Cop Csyntax'))
