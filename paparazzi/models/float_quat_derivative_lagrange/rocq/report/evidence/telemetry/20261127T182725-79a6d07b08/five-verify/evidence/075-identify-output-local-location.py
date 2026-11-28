
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('inversion LR;subst;rewrite CLOOK in *;try congruence.','inversion LR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;try rewrite CLOOK in *;try congruence.\n all:repeat match goal with H:Some _=Some _ |- _=>inversion H;clear H;subst end.');p.write_text(s)
