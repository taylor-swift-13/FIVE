
from pathlib import Path
import sys,json
sys.path.insert(0,'scripts');from compcert_backend import target_of,tool_paths
c=Path('paparazzi/models/float_quat_derivative_lagrange');(c/'align').mkdir()
req={'purpose':'execution-translation','execution_backend':'compcert-csyntax-cexec','function':'float_quat_derivative_lagrange','target':target_of(tool_paths()[1]),'domain':'All machine argument lists and CompCert memory states; no proof or harness precondition enforced by the model.','generate':['no_error','termination'],'prove':['no_error','termination'],'cbmc_recheck':{'mode':'none'}}
(c/'align/request.json').write_text(json.dumps(req,indent=2)+'\n')
