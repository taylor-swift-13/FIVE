from pathlib import Path
import json,hashlib
c=Path('/home/yangfp/five/paparazzi/models/float_quat_tilt_twist')
p=c/'README.md';s=p.read_text().replace('\\n','\n').replace('| complete |\n[Prepare costs]','| complete |\n\n[Prepare costs]');p.write_text(s)
h=json.loads((c/'rocq/handoff.json').read_text())
for r in h['outputs']:r['sha256']=hashlib.sha256((c/r['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print('Cost-table rows and paragraph spacing corrected.')
