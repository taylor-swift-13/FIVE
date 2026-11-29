
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/Cells.v');p.write_text(p.read_text().replace('unfold slot,key_offset,key_type,Binding in *','unfold Binding in LOOK;unfold slot,key_offset,key_type in *'))
