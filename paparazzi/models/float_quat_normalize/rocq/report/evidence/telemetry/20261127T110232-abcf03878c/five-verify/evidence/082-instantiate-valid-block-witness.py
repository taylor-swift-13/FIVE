
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/QuatMemory.v')
s=p.read_text().replace('Proof. intros;eapply access_valid;eapply q_write;[exact H|lia]. Qed.','Proof. intros m b p M;pose proof(q_write m b p M 0%nat ltac:(lia))as W;exact(access_valid _ _ _ _ _ W). Qed.')
p.write_text(s)
