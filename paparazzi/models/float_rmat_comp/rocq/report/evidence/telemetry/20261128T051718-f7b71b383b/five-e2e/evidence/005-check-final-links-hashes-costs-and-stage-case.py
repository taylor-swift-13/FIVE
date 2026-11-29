
from pathlib import Path
import json,hashlib,subprocess,sys,importlib.util
root=Path.cwd();c=root/'paparazzi/models/float_rmat_comp';sys.path.insert(0,str(root/'scripts'))
sp=importlib.util.spec_from_file_location('v',root/'scripts/check-example-artifacts.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
v=m.Validator(root,['high']);v.case(c);v.links(c/'README.md');assert not v.errors,v.errors
for stage in ['prepare','cbmc','align','rocq']:
 for row in json.loads((c/stage/'handoff.json').read_text())['outputs']:assert hashlib.sha256((c/row['path']).read_bytes()).hexdigest()==row['sha256']
 for rec in json.loads((c/stage/'report/costs.json').read_text())['records']:assert rec['cost_audit']['status']==('incomplete'if stage=='align'else'complete')
assert not list(c.rglob('spec-recheck.json')) and not(c/'rocq/cbmc_recheck').exists()
subprocess.run(['git','add',str(c.relative_to(root))],check=True)
q=subprocess.run(['git','diff','--cached','--numstat','--',str(c.relative_to(root))],capture_output=True,text=True,check=True)
assert q.stdout.strip()
print('Final links/current receipts/hashes and stage cost audits passed. Staged files:',len(q.stdout.splitlines()))
