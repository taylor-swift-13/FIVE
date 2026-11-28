
from pathlib import Path
import json
p=Path('paparazzi/models/float_quat_normalize/prepare/source/bindings.json')
d=json.loads(p.read_text());print(json.dumps(d,indent=2)[:10500])
s=Path('paparazzi/models/float_quat_normalize/prepare/report/evidence/upstream/sw/airborne/math/pprz_algebra.h').read_text()
for name in ['QUAT_EXPLEMENTARY','QUAT_ASSIGN']:
 start=s.index('#define '+name);end=s.index('\n\n',start);print(s[start:end])
