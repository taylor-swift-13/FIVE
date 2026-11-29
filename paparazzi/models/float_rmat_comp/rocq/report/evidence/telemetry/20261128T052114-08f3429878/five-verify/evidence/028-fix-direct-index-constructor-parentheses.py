
from pathlib import Path
p=Path('paparazzi/models/float_rmat_comp/rocq/support/Matrix.v');s=p.read_text().replace('Definition index(i:nat):=Eval(Vint(Int.repr(Z.of_nat i)))tint.','Definition index(i:nat):=(Eval(Vint(Int.repr(Z.of_nat i)))tint).');p.write_text(s)
