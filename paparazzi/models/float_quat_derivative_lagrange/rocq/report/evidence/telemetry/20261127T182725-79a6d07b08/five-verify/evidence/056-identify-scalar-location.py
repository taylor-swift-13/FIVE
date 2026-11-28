
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('all:split;[reflexivity|constructor].','all:repeat match goal with H:Some _=Some _ |- _=>inversion H;clear H;subst end.\n all:split;[reflexivity|constructor].');p.write_text(s)
