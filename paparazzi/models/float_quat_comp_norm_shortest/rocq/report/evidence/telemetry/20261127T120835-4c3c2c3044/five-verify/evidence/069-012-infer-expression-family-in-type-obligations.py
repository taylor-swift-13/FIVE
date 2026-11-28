
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Fields.v');p.write_text(p.read_text().replace('try apply formula_type;try eassumption;reflexivity.','try solve[eapply formula_type;eassumption];try eassumption;reflexivity.'))
