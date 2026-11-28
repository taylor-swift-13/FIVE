
from pathlib import Path
import json,hashlib,subprocess
r=Path('/home/yangfp/five');c=r/'paparazzi/models/float_quat_normalize'
h=json.loads((c/'prepare/handoff.json').read_text());assert h['status']=='passed'
for o in h['outputs']:assert hashlib.sha256((c/o['path']).read_bytes()).hexdigest()==o['sha256'],o['path']
s=json.loads(Path('/tmp/five-quat-workflow-state.json').read_text());request=s['request'];request['target']=h['target']
p=c/'workflow-request-20261127.json';assert not p.exists();p.write_text(json.dumps(request,indent=2)+'\n')
print(json.dumps({'prepare_hashes_verified':len(h['outputs']),'request':request,'prepare_source_hash':next(o['sha256'] for o in h['outputs'] if o['role']=='prepared_c')},indent=2))
