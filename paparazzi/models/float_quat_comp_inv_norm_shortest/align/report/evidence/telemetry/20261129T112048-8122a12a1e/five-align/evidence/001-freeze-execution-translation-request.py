
from pathlib import Path
import json,sys,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_comp_inv_norm_shortest'
for stage in ['prepare','cbmc']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
sys.path.insert(0,'scripts');from compcert_backend import target_of,tool_paths
(c/'align').mkdir()
(c/'align/request.json').write_text(json.dumps({'purpose':'execution-translation','execution_backend':'compcert-csyntax-cexec','function':'float_quat_comp_inv_norm_shortest','target':target_of(tool_paths()[1]),'domain':'Every machine argument list and CompCert memory; no proof/harness precondition restricts the model.','generate':['no_error','termination'],'prove':['no_error','termination'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
