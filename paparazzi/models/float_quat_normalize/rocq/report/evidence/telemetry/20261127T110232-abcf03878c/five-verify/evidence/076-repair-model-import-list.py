
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/SoftwareSqrt.v')
s=p.read_text().replace('From FiveQuatNormalize Require Import Source QE.','From FiveQuatNormalize Require Import Source Execution.')
p.write_text(s)
