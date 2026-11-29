
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/Copy.v');s=p.read_text().replace('eapply Mem.perm_valid_block;apply WR;pose proof(Ptrofs.unsigned_range dp);unfold base;lia.','exact(Mem.perm_valid_block _ _ _ _ _ (WR(base dp)ltac:(lia))).');p.write_text(s)
