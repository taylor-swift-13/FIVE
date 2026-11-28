
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/QuatMemory.v')
p.write_text(p.read_text().replace('deref_loc_value with(ch:=Mint64)','deref_loc_value with(chunk:=Mint64)'))
