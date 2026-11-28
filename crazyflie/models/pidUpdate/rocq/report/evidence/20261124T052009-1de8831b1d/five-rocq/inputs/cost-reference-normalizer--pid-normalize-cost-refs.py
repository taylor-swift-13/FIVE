import os,json,pathlib
root=pathlib.Path('/home/yangfp/five');case=root/'crazyflie/models/pidUpdate';runtime=case/'rocq/report/evidence/runtime-config.json'
paths=[case/(x+'/report/costs.json') for x in ['prepare','cbmc','align']]+[case/'rocq/termination/attempts/001/costs.json',case/'rocq/no_error/attempts/001/costs.json',root/'crazyflie/relations/pid_real_roundoff/attempts/001/costs.json']
for p in paths:
 d=json.loads(p.read_text());before=[{g:r[g] for g in ['time','token','memory']} for r in d['records']]
 for row in d['records']:
  run=root/row['run'];row['evidence']=[os.path.relpath(run/n,p.parent) for n in ['run.json','metrics.json','result.json'] if (run/n).is_file()]
  row['agent']={'model':'gpt-6.1-sol','requested_reasoning_effort':'ultra','actual_reasoning_effort':'ultra','session_id':'01a20beb-fa99-7122-adbf-27df96633a13','evidence':os.path.relpath(runtime,p.parent)}
 assert before==[{g:r[g] for g in ['time','token','memory']} for r in d['records']]
 p.write_text(json.dumps(d,indent=2)+'\n');print(str(p.relative_to(root)),len(d['records']),'records; numerical values unchanged')
