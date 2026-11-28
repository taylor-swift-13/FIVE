
from pathlib import Path
import sys,json,hashlib,subprocess,importlib.util
root=Path.cwd();c=root/'paparazzi/models/float_quat_integrate_fi';sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
v=m.Validator(root,['high']);v.case(c);v.links(c/'README.md');assert not v.errors,v.errors
for stage in ['prepare','cbmc','align','rocq']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
assert not(c/'rocq/cbmc_recheck').exists()and not(c/'rocq/spec-recheck.json').exists()
subprocess.run(['git','add','--',str(c.relative_to(root))],check=True)
s=subprocess.check_output(['git','status','--porcelain=v1','--',str(c.relative_to(root))],text=True).splitlines()
print(json.dumps({'validation':'passed','staged_case_paths':len(s),'untracked_case_paths':sum(x.startswith('??')for x in s),'commit_created':False},indent=2))
