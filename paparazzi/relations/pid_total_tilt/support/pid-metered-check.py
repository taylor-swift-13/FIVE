
from pathlib import Path
import sys,importlib.util,shutil,json,hashlib
R=Path('/home/yangfp/five')
sys.path.insert(0,str(R/'scripts'))
D=R/'paparazzi/relations/pid_total_tilt/support'
from five_telemetry import Run
p=R/'paparazzi/relations/pid_saturation_placement/attempts/001/check.py'
s=importlib.util.spec_from_file_location('pid_sat_checker',p)
m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
pairs=m.config()+[('paparazzi/relations/pid_total_tilt/support','PidTotalTiltSupport')]
run=Run(R/'runs/20261121T172242-72a6deee02/five-rocq')
base=run.folder/'evidence/pid-cold/checked'
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
if sys.argv[1:]==['--final']:
 pairs=[(d,n)for d,n in pairs if (base/d).exists()or n=='PidTotalTiltSupport']
 flags=[x for d,n in pairs for x in ('-Q',str(base/d),n)]
 for name in ['PIDDefinitions','PIDWitness','PIDSemantic','PIDDriver','PIDReachability','PIDGoalBinding']:
  source=D/(name+'.v');target=base/source.relative_to(R)
  if target.is_file()and digest(target)==digest(source)and target.with_suffix('.vo').is_file():continue
  target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,target)
  run.capture(target,'pid-final-'+name,area='inputs')
  row=run.command(['rocq','compile',*flags,str(target)],'pid-final-'+name,cwd=R,timeout=300)
  print(row['id'],row['status'],flush=True)
 bindings=json.loads((D/'pid-support-goal-bindings.json').read_text())
 modules=['PidTotalTiltSupport.PIDReachability','PidTotalTiltSupport.PIDSemantic','PidTotalTiltSupport.PIDGoalBinding']
 kernel=run.command(['rocq','check','-silent',*flags,*modules],'pid-independent-kernel',cwd=R,timeout=360)
 dependencies={str(p.relative_to(R)):digest(p)for p in base.rglob('*.v')}
 receipt={'kind':'rocq-kernel-check','run':str(run.folder.relative_to(R)),'command_id':kernel['id'],'theorems':[b['theorem']for b in bindings],'statement_artifacts':[str((base/D.relative_to(R)/f).relative_to(R))for f in ['PIDSemantic.v','PIDReachability.v','PIDGoalBinding.v']],'dependency_sha256':dependencies,'goal_bindings':bindings}
 (run.folder/'evidence/pid-support-kernel-evidence.json').write_text(json.dumps(receipt,indent=2)+'\n')
 inputs={str(p.relative_to(R)):digest(p)for p in (R/str(base.relative_to(R))).rglob('*.v')}
 inputs.update({str(p.relative_to(R)):h for p,h in m.model_binding_inputs().items()})
 (run.folder/'evidence/pid-support-provenance.json').write_text(json.dumps({'schema':'five-proof-provenance/1','inputs':inputs,'semantic_dependencies':m.semantic_dependencies()},indent=2)+'\n')
 session=Path('/mnt/c/Users/50635/.codex/sessions/2026/11/22/rollout-2026-11-22T01-21-47-01a1ff20-e3ce-7a90-a077-eda7bd087981.jsonl')
 runtime=[]
 for line in session.read_text().splitlines():
  event=json.loads(line)
  if event.get('type')=='turn_context':
   p=event['payload'];runtime.append({'timestamp':event.get('timestamp'),'turn_id':p.get('turn_id'),'root_turn_id':p.get('root_turn_id'),'model':p.get('model'),'effort':p.get('effort'),'collaboration_mode':p.get('collaboration_mode')})
 (run.folder/'evidence/pid-runtime-configuration.json').write_text(json.dumps({'actual_codex_thread_id':'01a1ff20-e3ce-7a90-a077-eda7bd087981','session':str(session),'configuration_events':runtime},indent=2)+'\n')
 print('KERNEL',kernel['id'],flush=True)
 raise SystemExit(0)
if sys.argv[1:]==['--deps']:
 roots=[D/'PIDWitness.v',D/'PIDSemantic.v',D/'PIDDriver.v']
 order=m.source_closure(run,pairs,roots)
 flags=[x for d,n in pairs for x in ('-Q',str(base/d),n)]
 for source in order:
  if source.is_relative_to(D):continue
  target=base/source.relative_to(R);target.parent.mkdir(parents=True,exist_ok=True)
  shutil.copyfile(source,target)
  run.capture(target,'pid-dependency-'+source.stem,area='inputs')
  row=run.command(['rocq','compile',*flags,str(target)],'pid-cold-'+source.stem,cwd=R,timeout=300)
  print(row['id'],flush=True)
 raise SystemExit(0)
flags=[x for d,n in pairs for x in ('-Q',str((R/d) if n=='PidTotalTiltSupport' else (base/d)),n)]
for f in sys.argv[1:]:
 run.capture(D/f,'pid-author-'+str(len(run.read('commands.json')))+'-'+f,area='inputs')
 row=run.command(['rocq','compile',*flags,'paparazzi/relations/pid_total_tilt/support/'+f],f.replace('.v',''),cwd=R,timeout=300)
 print(row['id'],row['status'],flush=True)
 print((run.folder/row['stdout']).read_text()[-5000:])
 print((run.folder/row['stderr']).read_text()[-1000:])
 if row.get('returncode',row.get('exit_code',0)):
  raise SystemExit(1)
