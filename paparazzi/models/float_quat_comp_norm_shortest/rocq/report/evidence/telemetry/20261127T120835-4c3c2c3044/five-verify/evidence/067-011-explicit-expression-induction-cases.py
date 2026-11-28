
from pathlib import Path
p=Path('paparazzi/models/float_quat_comp_norm_shortest/rocq/support/Fields.v');p.write_text(p.read_text().replace('intros xs a F;induction F;cbn[simple];auto;rewrite IHFormula1,IHFormula2;reflexivity.','intros xs a F;induction F.\n - reflexivity.\n - cbn[simple];rewrite IHF;reflexivity.\n - cbn[simple];rewrite IHF1,IHF2;reflexivity.'))
