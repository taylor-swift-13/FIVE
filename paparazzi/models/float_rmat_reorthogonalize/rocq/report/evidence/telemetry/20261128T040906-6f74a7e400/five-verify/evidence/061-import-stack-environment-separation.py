
from pathlib import Path
p=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/support/State.v');p.write_text(p.read_text().replace('From FiveRmatReorthProof Require Import','From FiveGuidanceAllocation Require Import StackAllocation.\nFrom FiveRmatReorthProof Require Import',1))
