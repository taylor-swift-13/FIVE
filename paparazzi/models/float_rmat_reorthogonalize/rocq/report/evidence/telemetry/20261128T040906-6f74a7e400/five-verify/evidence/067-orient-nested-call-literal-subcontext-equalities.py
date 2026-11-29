
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/DivCall.v');s=p.read_text().replace('tdouble H(eq_sym H2)LR','tdouble H H2 LR').replace('tdouble H(eq_sym H2)RR','tdouble H H2 RR').replace('ltac:(rewrite<-H2;reflexivity)','ltac:(rewrite H2;reflexivity)');p.write_text(s)
