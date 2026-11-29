
from pathlib import Path
p=Path('paparazzi/models/float_rmat_comp/rocq/no_error/attempts/001/Proof.v')
s=p.read_text().replace('destruct M as[mb[mp[EQ[BOUND[PERM READ]]]]]','destruct M as[mb[mp[EQ[BOUND[MPERM READ]]]]]').replace('intros z Z;eapply Mem.perm_implies;[apply PERM;exact Z|constructor]. }','intros z Z;eapply Mem.perm_implies;[apply MPERM;exact Z|constructor]. }')
p.write_text(s)
