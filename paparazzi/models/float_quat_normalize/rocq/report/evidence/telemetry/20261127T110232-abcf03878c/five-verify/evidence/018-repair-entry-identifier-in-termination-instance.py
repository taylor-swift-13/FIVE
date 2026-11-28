
from pathlib import Path
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/ClosureTermination.v')
s=p.read_text();assert 'Source._lpf2pApply' in s;p.write_text(s.replace('Source._lpf2pApply','Source._float_quat_normalize'))
print('Repaired the entry identifier; previous failed snapshot preserved.')
