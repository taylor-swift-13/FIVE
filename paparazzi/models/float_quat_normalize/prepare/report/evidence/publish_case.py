
from pathlib import Path
import json,hashlib,datetime,shutil,subprocess
root=Path('/home/yangfp/five');case=root/'paparazzi/models/float_quat_normalize';report=case/'prepare/report';ev=report/'evidence'
active=json.loads(Path('/tmp/five-quat-normalize-prepare-active.json').read_text());folder=Path(active['run'])
meta=json.loads((folder/'run.json').read_text());metrics=json.loads((folder/'metrics.json').read_text())
assert meta['status']=='passed'
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
def dump(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n')
children=[Path(p) for p in meta.get('children',[])]
all_commands=[(str(folder),c) for c in meta['commands']]
for child in children:
 cm=json.loads((child/'run.json').read_text());assert cm['status']=='passed'
 all_commands.extend((str(child),c) for c in cm['commands'])
def epoch(s):return datetime.datetime.fromisoformat(s.replace('Z','+00:00')).timestamp()
overlaps=[]
for i,(ra,a) in enumerate(all_commands):
 for rb,b in all_commands[i+1:]:
  if ra!=rb and epoch(a['started_at'])<epoch(b['finished_at']) and epoch(b['started_at'])<epoch(a['finished_at']):overlaps.append([a['id'],b['id']])
max_command_peak=max(c.get('peak_process_tree_rss_sampled_bytes') or 0 for _,c in all_commands)
# Audit the actual closed run; this bookkeeping is explicitly after the measured boundary.
audit=subprocess.run(['python3',str(root/'scripts/audit-costs.py'),'--run',str(folder)],capture_output=True,text=True)
(ev/'cost-audit.stdout.log').write_text(audit.stdout);(ev/'cost-audit.stderr.log').write_text(audit.stderr)
assert audit.returncode in {0,1,2},audit.stdout+audit.stderr
archive=ev/'telemetry';mapping=[]
for src_run in [folder,*children]:
 dest=archive/src_run.parent.name/src_run.name
 dest.parent.mkdir(parents=True,exist_ok=True)
 shutil.copytree(src_run,dest)
 mapping.append({'original_run':str(src_run),'archive':str(dest.relative_to(case)),'run_sha256':sha(dest/'run.json'),'metrics_sha256':sha(dest/'metrics.json')})
dump(ev/'telemetry-archive-map.json',{'schema':'five-run-archive-map/1','records':mapping,'policy':'Raw run metadata is unchanged; these case-relative locations preserve primary and child records independently of ignored runs/.'})
primary=mapping[0]['archive']
t=metrics['tokens'];memory=metrics['memory'];tm=metrics['time']
record={'stage':'five-prepare','run':primary,'status':'recorded','result':'passed','time':{'wall_seconds':tm['wall_seconds'],'tool_cpu_seconds':None,'recorded_command_cpu_sum_seconds':tm['cpu_recorded_tool_seconds'],'cpu_missing_reason':'Independent raw audit flags parent/child time overlap; aggregate CPU is not accepted as complete. Recorded command sums are preserved.'},'token':{'input':t['input_tokens'],'output':t['output_tokens'],'total':t['total_tokens'],'cached_input':t['cached_input_tokens'],'reasoning_output':t['reasoning_output_tokens']},'memory':{'tool_peak_rss_bytes':None,'max_individual_process_rss_bytes':memory['max_individual_process_rss_bytes'],'largest_command_tree_rss_sampled_bytes':max_command_peak,'combined_peak_missing_reason':'The raw audit flags parent/child overlap and one gcc-version command has no valid RSS sample; a complete combined peak is unavailable.'},'measurement_method':'Actual root and peer session event-ID union; direct root elapsed wall time; GNU time tool CPU and individual RSS; requested 10ms /proc command-tree RSS sampling.','measurement_scope':'Root preparation authoring boundary and included independent source-review child; earlier skill discovery and post-finish bookkeeping excluded. Control-wrapper CPU/RSS are outside the launched-tool scope and unavailable.','included_child_runs':[m['archive'] for m in mapping[1:]],'aggregation':'Root metrics already include child CPU and deduplicated token events; never add child totals again. Direct elapsed wall is not a sum. Largest command RSS is not model-server/desktop memory.','evidence':[primary+'/run.json',primary+'/metrics.json',primary+'/report.md','prepare/report/evidence/cost-audit.stdout.log','prepare/report/evidence/telemetry-archive-map.json'],'missing_reason':'Raw cost audit remains incomplete: parent/child overlap flags and missing RSS sampling for 008-gcc-version. No missing observation is replaced by zero.','cost_audit':{'status':meta['cost_audit']['status'],'external_audit_exit_code':audit.returncode,'issues':meta['cost_audit']['issues']},'parallel_tool_overlaps':overlaps}
dump(report/'costs.json',{'schema':'five-stage-costs/1','records':[record]})
with (report/'report.md').open('a') as f:
 f.write('\nCost audit limitations: '+ '; '.join(meta['cost_audit']['issues'])+'\n')
 f.write('\nRecorded aggregate: wall %.6f s; tool CPU %s s; input %s, output %s, total %s tokens (cached input %s and reasoning output %s are subsets); largest sampled command-tree RSS %s bytes. Independent cost audit has retained missing-observation findings. Joint concurrent RSS: %s.\n' % (tm['wall_seconds'],tm['cpu_tool_seconds'],t['input_tokens'],t['output_tokens'],t['total_tokens'],t['cached_input_tokens'],t['reasoning_output_tokens'],max_command_peak,'null; complete combined peak unavailable'))
bindings=json.loads((case/'prepare/source/bindings.json').read_text())
checks=[]
for c in meta['commands']:
 if any(s in c['id'] for s in ['gcc-entry-syntax','gcc-target-layout-checks','compcert-entry-compilation','compcert-target-layout-checks','validate-source-preservation']):
  assert c['status']=='passed' and c['exit_code']==0
  checks.append({'id':c['id'],'exit_code':c['exit_code'],'argv':c['argv'],'stdout':primary+'/'+c['stdout'],'stderr':primary+'/'+c['stderr'],'time_log':primary+'/'+c['time_log']})
assert len(checks)==5,len(checks)
source_outputs=[{'path':str(p.relative_to(case)),'sha256':sha(p)} for p in sorted((case/'prepare/source').iterdir()) if p.is_file()]
manifest={'schema':'five-case-manifest/1','case_id':'float_quat_normalize','target':bindings['target'],'entry':'float_quat_normalize','stages':{'five-prepare':{'status':'passed','inputs':bindings['original_sources'],'outputs':source_outputs,'minimum_checks':checks,'source_validation':{'path':'prepare/report/evidence/source-validation.json','sha256':sha(ev/'source-validation.json')},'costs':{'path':'prepare/report/costs.json','sha256':sha(report/'costs.json')},'telemetry':primary,'limitations':bindings['correspondence_obligations']},'five-cbmc':{'status':'not_run'},'five-align':{'status':'not_run'},'five-verify':{'status':'not_run'}},'requested_scope':'prepare only'}
dump(report/'manifest.json',manifest)
roles=[('prepared_c','prepare/source/float_quat_normalize.c'),('bindings','prepare/source/bindings.json'),('prepared_types','prepare/source/quat_types.h'),('software_sqrt','prepare/source/five_sqrtf.c'),('target_integer_header','prepare/source/stdint.h'),('target_float_header','prepare/source/float.h'),('upstream_license','prepare/source/COPYING.upstream'),('extraction','prepare/extraction.json'),('verification_request','prepare/verification-request.json'),('stage_manifest','prepare/report/manifest.json'),('stage_report','prepare/report/report.md'),('stage_costs','prepare/report/costs.json')]
handoff={'schema':'five-stage-handoff/1','case_id':'float_quat_normalize','stage':'five-prepare','status':'passed','entry':'float_quat_normalize','entry_signature':bindings['entry_signature'],'target':bindings['target'],'paths_relative_to':'case','outputs':[{'role':role,'path':rel,'sha256':sha(case/rel)} for role,rel in roles],'limitations':bindings['correspondence_obligations'],'next_stage':'five-cbmc','next_stage_status':'not_run','scope':'Preparation only; no downstream properties or proof attempts selected.'}
dump(case/'prepare/handoff.json',handoff)
p=case/'README.md';s=p.read_text().replace('pending minimum checks','passed');s+='\nPrepare acceptance: GCC syntax, CompCert compilation, target layout and exact source-preservation checks passed. [Handoff](prepare/handoff.json), [manifest](prepare/report/manifest.json), [recorded costs](prepare/report/costs.json).\n';p.write_text(s)
validated=[]
for out in handoff['outputs']:
 p=(case/out['path']).resolve();assert case.resolve() in p.parents
 assert p.is_file() and sha(p)==out['sha256'],out['path'];validated.append(out['role'])
for out in source_outputs:assert sha(case/out['path'])==out['sha256']
for stage in ['cbmc','align','rocq']:assert not any((case/stage).iterdir())
acceptance={'schema':'five-prepare-acceptance/1','status':'passed','validated_handoff_roles':validated,'minimum_check_count':len(checks),'downstream_stages':'not_run','source_semantics_proved':False,'cost_audit_exit_code':audit.returncode,'cost_evidence_status':'recorded; raw audit incomplete with explicit missing observations','archive_file_count':sum(1 for p in archive.rglob('*') if p.is_file())}
dump(ev/'prepare-acceptance.json',acceptance)
print(json.dumps({'case':str(case),'status':'passed','handoff_roles':len(validated),'minimum_checks':len(checks),'metrics':record,'archive_file_count':acceptance['archive_file_count']},indent=2))
