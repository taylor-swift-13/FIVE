from pathlib import Path
import os,sys,json,hashlib,time
root=Path(__file__).resolve().parents[3];os.chdir(root)
sys.path.insert(0,str(root/'scripts'));sys.path.insert(0,str(root/'paparazzi/report/pid_position_translation'))
from stages import ROOT,CASE,BASE,SESSION,dump,sha
from five_telemetry import Run
from codex_usage import load,receipt
from cost_audit import audit_run
report=root/'paparazzi/report/pid_position_translation'
r=Run(json.loads((BASE/'publication-run.json').read_text())['run'])
rootrun=root/'_build/pid-position-translation-parent/20261107T172249-08c8032b71/five-verify'
freeze=json.loads((report/'evidence/core-freeze.json').read_text())
def preflight():
 for name,expected in freeze['files'].items():assert sha(root/name)==expected,('core',name)
 for phase in ('prepare','cbmc','align','rocq'):
  h=json.loads((CASE/phase/'handoff.json').read_text())
  for x in h['outputs']:assert sha((CASE/x['path']).resolve())==x['sha256'],(phase,x['path'])
 props=json.loads((CASE/'cbmc/properties.json').read_text())['properties']
 assert len(props)==124 and all(x['status']=='SUCCESS' for x in props)
 aux=json.loads((root/'paparazzi/relations/pid_position_translation/attempts/001/evidence/auxiliary-validation.json').read_text())
 assert aux['status']=='passed-for-auxiliaries-only' and all(x=='pending' for x in json.loads((root/'paparazzi/relations/pid_position_translation/problem/status.json').read_text())['goal_status'].values())
 dump(report/'evidence/publication-preflight.json',{'status':'passed','main_proof_status':'pending','core_files_unchanged':len(freeze['files']),'cbmc_successes':124,'auxiliary_validation':aux['status'],'all_stage_handoff_hashes':'matched'})
if '--preflight' in sys.argv:preflight();print('Preflight passed: source evidence unchanged, all handoffs valid, main goals pending.');raise SystemExit(0)
for role,path in [('frozen-core',report/'evidence/core-freeze.json'),('root-closed-run',rootrun/'run.json'),('proof-closed-run',root/json.loads((BASE/'rocq-run.json').read_text())['run']/'run.json')]:r.capture(path,role,area='inputs')
r.command(['python3',str(Path(__file__).resolve()),'--preflight'],label='final-source-hash-and-outcome-preflight',timeout=30)
r.finish('passed','Publication artifacts reconciled; all main requested Csem goals remain pending. No overall program verification claim.',{'core-freeze':report/'evidence/core-freeze.json','preflight':report/'evidence/publication-preflight.json'})
# Only metadata normalization follows this actual closure. No mathematical
# source or closed raw run is rewritten.
pubmeta=json.loads((r.folder/'run.json').read_text());cutoff=pubmeta['finish_epoch']
rootmeta=json.loads((rootrun/'run.json').read_text())
worker_receipt=receipt(SESSION,None,pubmeta['codex_usage_boundary']['after'])
identity,_,_,_=load(SESSION)
assert all(x['timestamp']>=identity['started_at'] for x in worker_receipt['events'])
all_events={}
for x in rootmeta['tokens']['events']+worker_receipt['events']:
 if x['event_id'] in all_events:
  assert all(all_events[x['event_id']][k]==x[k] for k in ('input_tokens','output_tokens','cached_input_tokens','reasoning_output_tokens'))
 all_events[x['event_id']]=x
phase_rows=[];stage_event_ids=set();selected={str(rootrun.resolve()):rootmeta,str(r.folder.resolve()):pubmeta}
for phase in ('prepare','cbmc','align','rocq'):
 for row in json.loads((CASE/phase/'report/costs.json').read_text())['records']:
  d=json.loads((root/row['run']/'run.json').read_text());selected[str((root/row['run']).resolve())]=d
  events=d.get('tokens',{}).get('events',[]);stage_event_ids.update(x['event_id'] for x in events)
  phase_rows.append({'phase':phase,**row})
assert stage_event_ids<=set(all_events),'A stage event lies outside this actual task window'
keys=('input_tokens','output_tokens','cached_input_tokens','reasoning_output_tokens')
def totals(xs):
 z={k:sum(x[k] for x in xs) for k in keys};z['total_tokens']=z['input_tokens']+z['output_tokens'];return z
known_cpu=0.0;observed_peaks=[];missing=[];commands=[]
for path,meta in selected.items():
 for c in meta['commands']:
  # Count own command trees only. Root metrics include children; exporter
  # tool-only runs are not selected again.
  g=c.get('gnu_time');cpu=None if not g else g['user_seconds']+g['system_seconds']
  if cpu is None:missing.append({'run':str(Path(path).relative_to(root)),'command_id':c['id'],'metric':'complete GNU-time CPU'})
  else:known_cpu+=cpu
  peak=c.get('peak_process_tree_rss_sampled_bytes')
  if peak is not None:observed_peaks.append(peak)
  commands.append({'run':str(Path(path).relative_to(root)),'command_id':c['id'],'status':c['status'],'tool_cpu_seconds':cpu,'tool_peak_rss_sampled_bytes':peak})
verify_events=[v for k,v in all_events.items() if k not in stage_event_ids]
costs={'schema':'five-task-costs/1','status':'recorded','main_verification':'pending','cutoff_utc':pubmeta['finished_at'],'window':{'start_utc':rootmeta['started_at'],'end_utc':pubmeta['finished_at'],'root_before_event':rootmeta['codex_usage_boundary']['before'],'root_after_event':rootmeta['codex_usage_boundary']['after'],'fresh_worker_session':worker_receipt['source'],'fresh_worker_before_event':worker_receipt['boundaries']['before_event_id'] if worker_receipt.get('boundaries') else pubmeta['codex_usage_boundary']['after']['last_event_id']},'totals':{'time':{'wall_seconds':cutoff-rootmeta['start_epoch'],'tool_cpu_seconds':None,'recorded_gnu_tool_cpu_seconds':known_cpu},'token':totals(list(all_events.values())),'memory':{'largest_observed_command_tree_rss_bytes':max(observed_peaks),'concurrent_joint_tool_peak_rss_bytes':None,'model_server_memory_bytes':None}},'verify_and_unattributed_events':totals(verify_events),'phase_records':phase_rows,'selected_raw_runs':[str(Path(p).relative_to(root)) for p in selected],'own_command_receipts':commands,'unknown_reasons':['Full tool CPU is unavailable for retained timeout process-group terminations and uninstrumented setup; the recorded GNU CPU subtotal excludes missing receipts.','Concurrent independent command-tree RSS was not jointly sampled; largest observed command-tree RSS is not a task-wide concurrent peak.','Per-problem model allocation is unobserved; shared model events are counted once.','Root usage uses only the actual task run boundary, not the preceding root chat. Fresh worker has only this task; startup/phase gaps are retained as unattributed.','Metadata normalization and user-facing delivery after this cutoff are excluded.'],'missing_receipts':missing}
dump(report/'costs.json',costs)
dump(report/'evidence/task-usage-events.json',{'schema':'five-task-usage-events/1','root_window':costs['window'],'events':list(all_events.values()),'totals':costs['totals']['token']})
dump(report/'evidence/publication-cost-audit.json',audit_run(r.folder))
text=(report/'report.zh-CN.md').read_text();text+='\n## 最终封账\n\n截止：'+pubmeta['finished_at']+'。实际任务墙钟 '+f"{costs['totals']['time']['wall_seconds']:.3f}"+' 秒；实际去重 token '+str(costs['totals']['token']['total_tokens'])+'（input '+str(costs['totals']['token']['input_tokens'])+'，output '+str(costs['totals']['token']['output_tokens'])+'；cached input '+str(costs['totals']['token']['cached_input_tokens'])+'、reasoning output '+str(costs['totals']['token']['reasoning_output_tokens'])+' 是子集）。已记录 GNU 工具 CPU 小计 '+f"{known_cpu:.2f}"+' 秒，完整工具 CPU 仍为 null。最大已观测单命令工具树 RSS '+str(max(observed_peaks))+' bytes；任务并发联合峰值仍为 null。root 包装器仅取自身命令，嵌套 exporter 不再次累计。逐调用记录与未知原因见 costs.json；全部历史失败均包含。封账后仅机械写入这些数值、清单和交付镜像，未新增数学工作。\n'
(report/'report.zh-CN.md').write_text(text)
preflight()
# Bind canonical artifacts and all dedicated task run evidence. Derived build
# caches are reproducible and excluded; historical source/log failures remain.
files=set()
folders=[CASE,root/'paparazzi/relations/pid_position_translation',report,root/'_build/pid-position-translation-parent',root/'_build/pid-position-translation-worker',root/'_build/pid-position-translation-publication']
for folder in folders:
 for p in folder.rglob('*'):
  if p.is_file() and p.name!='publication-manifest.json' and p.suffix not in ('.vo','.vos','.vok','.glob','.aux','.pyc') and '__pycache__' not in p.parts:files.add(p)
# Preserve the immutable generic proofs actually imported and freshly checked.
for name in ('semantics/SemanticsSupport.v','entry/BigstepSupport.v'):files.add(root/'paparazzi/relations/guidance_mode/support'/name)
manifest={'schema':'five-publication-manifest/1','main_verification_status':'pending','cbmc_status':'124/124 SUCCESS in recorded scope','auxiliary_status':'independent kernel checked; exact getter types bound','cutoff_utc':pubmeta['finished_at'],'report':'paparazzi/report/pid_position_translation/report.zh-CN.md','costs':'paparazzi/report/pid_position_translation/costs.json','files':[{'path':str(p.relative_to(root)),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(files)]}
dump(report/'publication-manifest.json',manifest)
assert all(sha(root/x['path'])==x['sha256'] for x in manifest['files'])
print(json.dumps({'status':'published-attempt-main-pending','report_sha256':sha(report/'report.zh-CN.md'),'costs_sha256':sha(report/'costs.json'),'manifest_sha256':sha(report/'publication-manifest.json'),'files':len(files),'token_total':costs['totals']['token']['total_tokens'],'wall_seconds':costs['totals']['time']['wall_seconds'],'recorded_gnu_cpu_seconds':known_cpu,'largest_observed_command_tree_rss_bytes':max(observed_peaks)},indent=2))
