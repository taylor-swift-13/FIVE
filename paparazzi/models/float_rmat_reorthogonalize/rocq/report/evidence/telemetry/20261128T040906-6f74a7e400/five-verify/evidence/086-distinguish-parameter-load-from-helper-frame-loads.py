
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Renorm.v');s=p.read_text().replace('intros mf ACCESS LOAD BYTES','intros mf ACCESS OLDLOADS BYTES').replace('apply LOAD;eapply access_valid','apply OLDLOADS;eapply access_valid');p.write_text(s)
