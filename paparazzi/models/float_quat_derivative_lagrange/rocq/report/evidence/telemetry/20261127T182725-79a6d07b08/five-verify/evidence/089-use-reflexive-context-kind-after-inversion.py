
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Pending.v');s=p.read_text().replace('H KIND','H eq_refl').replace('H0 KIND','H0 eq_refl').replace('exact KIND|','reflexivity|');p.write_text(s)
