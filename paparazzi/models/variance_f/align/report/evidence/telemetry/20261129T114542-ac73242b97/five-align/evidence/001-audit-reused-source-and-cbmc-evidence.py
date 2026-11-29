from pathlib import Path
import hashlib,json
c=Path('paparazzi/models/variance_f')
for stage in ['prepare','cbmc']:
 h=json.loads((c/stage/'handoff.json').read_text())
 for r in h['outputs']:assert hashlib.sha256((c/r['path']).read_bytes()).hexdigest()==r['sha256']
r=json.loads((c/'cbmc/results.json').read_text());assert r['status']=='inconclusive' and r['failed_properties']==['covariance_f.unwind.0']
print('Frozen input hashes match; bounded CBMC inconclusive, no numerical counterexample claim from it.')
