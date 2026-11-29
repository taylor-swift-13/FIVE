
from pathlib import Path
p=Path('paparazzi/models/float_quat_of_rmat/rocq/support/Expressions.v');s=p.read_text().replace('apply formula_type;assumption','eapply formula_type;eassumption').replace('apply formula_simple;assumption','eapply formula_simple;eassumption');p.write_text(s)
