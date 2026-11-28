
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text()
s=s.replace('all:inversion RR;subst;cbn[sem_unary_operation sem_neg classify_neg]in *;try discriminate.','all:inversion RR;subst;repeat match goal with H:@eq expr _ _ |- _=>inversion H;clear H;subst end;cbn[sem_unary_operation sem_neg classify_neg]in *;try discriminate.')
s=s.replace('all:match goal with H:Some _=Some _ |- _=>inversion H;subst end.','all:try match goal with H:Some _=Some _ |- _=>inversion H;subst end.')
p.write_text(s)
