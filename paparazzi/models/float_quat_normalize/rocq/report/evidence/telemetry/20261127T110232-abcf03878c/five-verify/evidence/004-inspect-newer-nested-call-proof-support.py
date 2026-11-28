
from pathlib import Path
r=Path('/home/yangfp/five')
for base in ['crazyflie/models/pidUpdate/rocq','crazyflie/models/filterReset_cmath/rocq','crazyflie/models/lpf2pApply/rocq']:
 p=r/base;print('CASE',base)
 for f in p.rglob('*.v'):
  if 'evidence' in f.parts or 'history' in f.parts:continue
  if f.name in {'Proof.v','Closure.v','Termination.v','Safe.v','Core.v','Contract.v'} or 'Term' in f.name:
   print('FILE',str(f.relative_to(r)));print(f.read_text()[:15000])
