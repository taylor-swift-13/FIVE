
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/QuatMemory.v')
p.write_text(p.read_text().replace('Ctypes Cop Csyntax Csem','Ctypes Cop Csyntax Csyntaxdefs Csem'))
