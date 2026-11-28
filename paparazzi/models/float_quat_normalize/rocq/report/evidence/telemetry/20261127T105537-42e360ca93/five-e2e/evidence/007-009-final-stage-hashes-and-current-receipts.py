
from pathlib import Path
import json,hashlib,importlib.util,sys
root=Path.cwd();c=root/'paparazzi/models/float_quat_normalize'
sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('metadata',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
v=m.Validator(root,['high']);v.case(c);print(json.dumps({'status':'passed'if not v.errors else'failed','errors':v.errors},indent=2));assert not v.errors
for stage in ['prepare','cbmc','align','rocq']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for row in h['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
assert not(c/'rocq/cbmc_recheck').exists()and not(c/'rocq/spec-recheck.json').exists()
print('All stage handoff hashes match; both active proofs current; recheck absent.')
