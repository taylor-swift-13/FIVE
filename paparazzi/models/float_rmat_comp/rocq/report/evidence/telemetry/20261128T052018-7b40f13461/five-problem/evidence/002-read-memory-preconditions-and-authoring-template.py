
from pathlib import Path
for n in ['float_rmat_of_quat','float_rmat_reorthogonalize']:
 p=Path('paparazzi/models')/n;print('CASE',n);print((p/'rocq/no_error/problem/Spec.v').read_text());print('SUPPORT',[f.name for f in(p/'rocq/support').iterdir()])
ref=Path('paparazzi/models/float_rmat_reorthogonalize/rocq/report/evidence/telemetry')
for p in ref.glob('*/five-problem/evidence/*.py'):print('AUTHORING',p);print(p.read_text())
