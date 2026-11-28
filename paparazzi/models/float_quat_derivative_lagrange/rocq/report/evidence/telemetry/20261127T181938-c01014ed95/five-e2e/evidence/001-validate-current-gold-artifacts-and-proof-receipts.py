
from pathlib import Path
import sys,json,importlib.util,hashlib
root=Path.cwd();c=root/'paparazzi/models/float_quat_derivative_lagrange'
sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
actual=m.Validator(root,['high']);actual.case(c)
default=m.Validator(root);default.case(c)
d={'status':'passed'if not actual.errors else'failed','scope':'Gold structure, exact current proof/spec/dependency hashes, typed goal bindings and kernel evidence under actual high runtime','errors':actual.errors,'default_reference_runtime_profile':{'status':'differs'if default.errors else'passed','errors':default.errors}}
(c/'rocq/report/evidence/artifact-acceptance.json').write_text(json.dumps(d,indent=2)+'\n')
print(json.dumps(d,indent=2));assert not actual.errors
assert all('proof runtime model/effort:'in e for e in default.errors)
for stage in ['prepare','cbmc','align','rocq']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256'],(stage,row['path'])
print('All current handoff hashes match.')
