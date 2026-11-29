
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/DivCall.v');s=p.read_text().replace(' - pose proof(immediate _ INV)as IM;inversion IM;subst.',' - destruct INV as[rhs[EQ PC]];subst a.\n   pose proof(immediate(reciprocal rhs)ltac:(exists rhs;auto))as IM;unfold reciprocal in IM;inversion IM;subst.');p.write_text(s)
