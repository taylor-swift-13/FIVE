
from pathlib import Path
import os,json
r=Path('/home/yangfp/five');names={'SourceTermination.v','WeightedTermination.v','SourceClosure.v','TableSupport.v','Unconditional.v','Sqrt.v','SqrtSupport.v','SourceSemantics.v','BlockExecution.v'};found={n:[] for n in names}
for current,dirs,files in os.walk(r):
 if '.git' in dirs:dirs.remove('.git')
 for name in names.intersection(files):found[name].append(str((Path(current)/name).relative_to(r)))
for name,paths in found.items():
 ranked=sorted(paths,key=lambda p:('evidence' in p,'inputs' in p,len(p)))
 print(name,'TOTAL',len(paths));print('\n'.join(ranked[:9]))
# Read replay mappings, which identify authoritative reusable libraries.
for rel in ['paparazzi/models/float_mat_inv_2d/rocq/no_error/attempts/001/check.py','paparazzi/models/float_mat_inv_2d/rocq/support/Replay.v','paparazzi/models/gh_update_ref_from_speed_sp/rocq/no_error/attempts/002/check.py']:
 p=r/rel
 if p.exists():print('CHECKER',rel,p.read_text()[:20000])
