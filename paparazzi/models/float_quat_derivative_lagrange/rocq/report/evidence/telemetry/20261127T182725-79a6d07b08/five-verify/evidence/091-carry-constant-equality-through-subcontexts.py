
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text()
s=s.replace('[exact H|reflexivity|reflexivity|exact LR]','[exact H|reflexivity|unfold one in *;symmetry;assumption|exact LR]')
s=s.replace('[exact H|reflexivity|exact RR]','[exact H|unfold one in *;symmetry;assumption|exact RR]')
s=s.replace('[exact H|reflexivity|exact CR]','[exact H|match goal with E:one=_ |- _=>rewrite<-E;reflexivity end|exact CR]')
s=s.replace('[exact H|reflexivity|reflexivity].','[exact H|match goal with E:one=_ |- _=>rewrite<-E;reflexivity end|match goal with E:one=_ |- _=>rewrite<-E;reflexivity end].')
p.write_text(s)
