
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text();s=s.replace(' - reflexivity.\nQed.\nLemma h_data','Qed.\nLemma h_data');p.write_text(s)
