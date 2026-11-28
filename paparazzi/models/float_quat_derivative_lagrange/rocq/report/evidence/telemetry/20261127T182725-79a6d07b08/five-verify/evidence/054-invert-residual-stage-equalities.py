
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v')
s=p.read_text().replace('all:inversion LR;subst;try rewrite KLOOK in *;try congruence.','all:inversion LR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;try rewrite KLOOK in *;try congruence.')
s=s.replace('all:inversion RR;subst;try discriminate.','all:inversion RR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;try discriminate.')
p.write_text(s)
