
from pathlib import Path
for n in ['float_rmat_vmult','float_rmat_of_quat','float_rmat_reorthogonalize']:
 p=Path('paparazzi/models')/n
 print('CASE',n)
 for f in [p/'rocq/no_error/problem/Spec.v',p/'rocq/termination/problem/Spec.v']:print(f);print(f.read_text())
 print('SUPPORT',[f.name for f in (p/'rocq/support').iterdir()])
print('SOURCE',Path('paparazzi/models/float_rmat_comp/align/model/Source.v').read_text())
