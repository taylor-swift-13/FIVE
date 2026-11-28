
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Pointers.v');s=p.read_text().replace('qptr qptr LP E)as EQ;subst other;exact IN.','qptr qptr LP E)as SEP;subst other;exact IN.');p.write_text(s)
