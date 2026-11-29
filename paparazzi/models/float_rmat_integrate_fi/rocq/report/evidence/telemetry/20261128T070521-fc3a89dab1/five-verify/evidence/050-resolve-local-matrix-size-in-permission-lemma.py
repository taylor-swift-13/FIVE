
from pathlib import Path
p=Path('paparazzi/models/float_rmat_integrate_fi/rocq/support/LocalArray.v');s=p.read_text().replace('Proof. intros;eapply loc_free;eauto. Qed.','Proof. intros original e m vars id b L LOOK;change(Mem.range_perm m b 0(sizeof QE.ge mtype)Cur Freeable);exact(loc_free _ _ _ _ L id b mtype LOOK). Qed.');p.write_text(s)
