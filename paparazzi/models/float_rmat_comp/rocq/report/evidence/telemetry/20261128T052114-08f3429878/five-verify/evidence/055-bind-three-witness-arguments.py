
from pathlib import Path
p=Path('paparazzi/models/float_rmat_comp/rocq/no_error/attempts/001/Proof.v')
p.write_text(p.read_text().replace('exists[Vptr b Ptrofs.zero],m9.','exists[Vptr b Ptrofs.zero;Vptr b Ptrofs.zero;Vptr b Ptrofs.zero],m9.'))
