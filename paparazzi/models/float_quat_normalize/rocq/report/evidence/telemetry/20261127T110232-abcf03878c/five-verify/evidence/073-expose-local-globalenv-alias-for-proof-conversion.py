
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/SoftwareSqrt.v')
s=p.read_text();s=s.replace('Definition Result :=','Local Transparent ClosureTermination.ge.\nDefinition Result :=',1);p.write_text(s)
