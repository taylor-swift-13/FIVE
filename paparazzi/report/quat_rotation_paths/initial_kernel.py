from pathlib import Path
import json,sys
sys.path.insert(0,'scripts');from five_telemetry import Run
r=Run(json.load(open('_build/quat-rotation-ultra/initial-run.json'))['run']);M=json.load(open('paparazzi/report/quat_rotation_paths/mappings.json'));M.update({'FiveQuatVmultCase':'paparazzi/models/float_quat_vmult/rocq/support','FiveRmatOfQuatCase':'paparazzi/models/float_rmat_of_quat/rocq/support','FiveRmatVmultCase':'paparazzi/models/float_rmat_vmult/rocq/support'});flags=[]
for n,p in M.items():flags+=['-Q',str(Path(p).resolve()),n]
for p in ['paparazzi/relations/quat_rotation_paths/support/Fixture.v','paparazzi/relations/quat_rotation_paths/support/Initial.v','paparazzi/relations/quat_rotation_paths/problem/Spec.v','paparazzi/models/float_quat_vmult/rocq/support/Contract.v']:r.capture(Path(p),Path(p).stem+'-final-input',area='inputs')
session=Path('/mnt/c/Users/50635/.codex/sessions/2026/11/20/rollout-2026-11-20T11-28-01-01a1f6ff-2f66-7643-ada9-0c763c9b218d.jsonl');z=None
for l in session.read_text().splitlines():
 a=json.loads(l)
 if a.get('type')=='turn_context':z=a
(r.folder/'evidence/runtime-configuration.json').write_text(json.dumps({'session':str(session),'model':z['payload'].get('model'),'effort':z['payload'].get('effort'),'timestamp':z.get('timestamp')},indent=2)+'\n')
print(r.command(['/home/yangfp/.opam/five/bin/rocq','check','-silent',*flags,'FiveQuatRotationSupport.Initial'],'independent-initial-kernel',600)['id'],flush=True)
