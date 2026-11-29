
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/DivCall.v');s=p.read_text()
s=s.replace('unfold reciprocal;match goal with EQ:Ebinop _ _ _ _ = _ |- _=>rewrite EQ end;','')
s=s.replace('eapply Csem.step_lred;eauto.','eapply Csem.step_lred;eauto;match goal with |-?G=>fail 1 "UNSOLVED" G end.',1)
p.write_text(s)
