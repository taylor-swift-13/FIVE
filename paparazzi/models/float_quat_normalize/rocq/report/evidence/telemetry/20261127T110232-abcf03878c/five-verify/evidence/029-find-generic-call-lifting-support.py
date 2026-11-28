
from pathlib import Path
import os
r=Path('/home/yangfp/five')
for current,dirs,files in os.walk(r/'paparazzi'):
 if 'evidence' in dirs:dirs.remove('evidence')
 if 'history' in dirs:dirs.remove('history')
 for name in {'CallPrefix.v','CallMemory.v','ClosedCalls.v'}.intersection(files):
  p=Path(current)/name;print('FILE',p.relative_to(r))
  ls=p.read_text().splitlines()
  for i,l in enumerate(ls):
   if l.startswith(('Theorem ','Lemma ')) and any(w in l.lower() for w in ['total','call','bind','frame']):
    end=next((j for j in range(i+1,min(i+18,len(ls))) if ls[j].startswith('Proof.')),min(i+7,len(ls)))
    print('\n'.join(ls[i:end]))
