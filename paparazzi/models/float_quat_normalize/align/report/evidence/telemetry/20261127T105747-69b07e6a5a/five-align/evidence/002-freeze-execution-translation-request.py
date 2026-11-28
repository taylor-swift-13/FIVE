
from pathlib import Path
import sys,json,hashlib
r=Path('/home/yangfp/five');sys.path.insert(0,str(r/'scripts'))
from compcert_backend import tool_paths,target_of
c=r/'paparazzi/models/float_quat_normalize';(c/'align/report/evidence').mkdir(parents=True,exist_ok=True)
for rel in ['prepare/handoff.json','cbmc/handoff.json']:
 h=json.loads((c/rel).read_text())
 for o in h['outputs']:assert hashlib.sha256((c/o['path']).read_bytes()).hexdigest()==o['sha256']
target=target_of(tool_paths()[1]);request={'purpose':'execution-translation','execution_backend':'compcert-csyntax-cexec','target':target,'domain':'All machine argument lists and CompCert memory states. The execution model does not enforce CBMC or Rocq proof preconditions.','function':'float_quat_normalize','generate':['no_error','termination'],'prove':['no_error','termination'],'cbmc_recheck':{'mode':'none'}}
(c/'align/request.json').write_text(json.dumps(request,indent=2)+'\n');print(json.dumps(request,indent=2))
