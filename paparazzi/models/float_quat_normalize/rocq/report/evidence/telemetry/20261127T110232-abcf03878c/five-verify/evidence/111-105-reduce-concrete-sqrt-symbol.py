
from pathlib import Path
p=Path('paparazzi/models/float_quat_normalize/rocq/support/Norm.v');s=p.read_text().replace('Module QE:=FiveQuatNormalize.Execution.','Module QE:=FiveQuatNormalize.Execution.\nLocal Transparent QE.ge.').replace('rewrite(loc_none _ _ _ _ H _ H0).\n reflexivity.','rewrite(loc_none _ _ _ _ H _ H0).\n vm_compute;reflexivity.');p.write_text(s)
