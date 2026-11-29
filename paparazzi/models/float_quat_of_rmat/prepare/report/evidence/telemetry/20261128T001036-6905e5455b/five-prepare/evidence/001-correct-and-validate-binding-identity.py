
from pathlib import Path
import json,hashlib
c=Path('paparazzi/models/float_quat_of_rmat');sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
p=c/'prepare/source/bindings.json';x=json.loads(p.read_text())
x['entry_signature']='void float_quat_of_rmat(struct FloatQuat *q, const struct FloatRMat *rm)'
x['source']='prepare/source/float_quat_of_rmat.c';x['sha256']=sha(c/x['source'])
x['metadata_history']='Inherited singleton source/signature/hash metadata was corrected before CBMC/align. Exact prepared source and successful target checks are unchanged; the first prepare run remains archived.'
p.write_text(json.dumps(x,indent=2)+'\n')
for fn in ['prepare/report/manifest.json','prepare/handoff.json']:
 p=c/fn;d=json.loads(p.read_text())
 for row in d['outputs']:row['sha256']=sha(c/row['path'])
 p.write_text(json.dumps(d,indent=2)+'\n')
assert x['entry']=='float_quat_of_rmat' and x['sha256']==x['prepared_source']['sha256']==sha(c/'prepare/source/float_quat_of_rmat.c')
with(c/'prepare/report/report.md').open('a')as f:f.write('\nBefore downstream consumption, inherited singleton binding source/signature/hash fields were corrected. Exact C bytes and successful compilation were unchanged; both prepare runs and their actual costs remain archived.\n')
print('All prepared binding identities match',x['sha256'])
