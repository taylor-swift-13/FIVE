
from pathlib import Path
p=Path('paparazzi/models/float_quat_derivative_lagrange/rocq/support/Expressions.v');s=p.read_text().replace('unfold scaled;apply mixed_mul;try reflexivity;[reflexivity|exact RV].','unfold scaled;apply mixed_mul;[reflexivity|apply formula_type;exact F|reflexivity|exact RV].');p.write_text(s)
