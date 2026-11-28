
from pathlib import Path
import json
root=Path.cwd();c=root/'paparazzi/models/float_quat_normalize'
run=json.loads((root/'runs/20261127T110232-abcf03878c/five-verify/run.json').read_text())
p=c/'rocq/report/evidence/runtime-metadata.json';runtime=json.loads(p.read_text());history=[]
for line in Path(runtime['source']).read_text().splitlines():
 try:r=json.loads(line)
 except:continue
 if r.get('type')=='turn_context'and r.get('timestamp','')>=run['started_at']:
  pay=r.get('payload',{});history.append({'type':'turn_context','timestamp':r.get('timestamp'),'model':pay.get('model'),'effort':pay.get('effort')})
runtime['observed_stage_runtime_history']=history
runtime['observed_efforts']=list(dict.fromkeys(x['effort']for x in history))
runtime['scope']='Current actor runtime plus observed stage turn-context history. Configuration may change across continuations. No secondary proof worker; reference medium default is not relabeled.'
p.write_text(json.dumps(runtime,indent=2)+'\n')
for name in ['no_error','termination']:
 a=c/'rocq'/name/'attempts/001'
 (a/'evidence/runtime-metadata.json').write_text(p.read_text())
 s=json.loads((c/'rocq'/name/'problem/status.json').read_text());s['status']='proved';s['active_attempt']='../attempts/001'
 (c/'rocq'/name/'problem/status.json').write_text(json.dumps(s,indent=2)+'\n')
q=c/'rocq/report/report.md';q.write_text(q.read_text().replace('is ultra, differing','currently records high (the full stage history is retained), differing'))
print('Observed efforts:',runtime['observed_efforts'])
