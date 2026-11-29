
from pathlib import Path
import json,sys,hashlib
root=Path.cwd();c=root/'paparazzi/models/variance_f'
for stage in ['prepare','cbmc']:
 h=json.loads((c/stage/'handoff.json').read_text());assert h['status']=='passed'
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
sys.path.insert(0,'scripts');from compcert_backend import target_of,tool_paths
(c/'align').mkdir()
(c/'align/request.json').write_text(json.dumps({'purpose':'execution-translation','execution_backend':'compcert-csyntax-cexec','function':'variance_f','target':target_of(tool_paths()[1]),'domain':'Every machine argument list and CompCert memory; no proof/harness precondition restricts the model.','generate':['no_error','termination','zero_variance_refutation'],'prove':['no_error','termination','zero_variance_refutation'],'cbmc_recheck':{'mode':'none'}},indent=2)+'\n')
