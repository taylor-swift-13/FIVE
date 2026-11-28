
from pathlib import Path
import re
p=Path('/home/yangfp/five/paparazzi/models/float_quat_normalize/rocq/support/SoftwareSqrt.v')
s=p.read_text()
s=re.sub(r'(?<![\w.])Source\.', 'QS.',s);s=re.sub(r'(?<![\w.])Execution\.', 'QE.',s)
s=s.replace('Import ListNotations.','Import ListNotations.\nModule QS := FiveQuatNormalize.Source.\nModule QE := FiveQuatNormalize.Execution.',1)
p.write_text(s)
print('Pinned all current-model references; shared-library imported aliases cannot select an older model.')
