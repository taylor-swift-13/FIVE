
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('all:cbn[Mem.loadv]in *;rewrite ?Ptrofs.unsigned_zero in *;','all:cbn[access_mode tfloat noattr]in *;try match goal with H:By_value _=By_value _ |- _=>inversion H;clear H;subst end.\n all:cbn[Mem.loadv]in *;rewrite ?Ptrofs.unsigned_zero in *;rewrite ?zle_true in * by(change(4<=18446744073709551616);lia);');p.write_text(s)
