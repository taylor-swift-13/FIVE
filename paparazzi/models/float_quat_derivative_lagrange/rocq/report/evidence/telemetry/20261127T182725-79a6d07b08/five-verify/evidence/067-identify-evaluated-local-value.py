
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text();s=s.replace('try match goal with H:context[Mem.load Mfloat32 m kb 0] |- _=>rewrite KLOAD in H;inversion H;subst end.','try rewrite KLOAD in *.');p.write_text(s)
