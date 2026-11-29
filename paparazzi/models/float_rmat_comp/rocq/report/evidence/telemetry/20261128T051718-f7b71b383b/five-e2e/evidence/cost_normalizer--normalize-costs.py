#!/usr/bin/env python3
"""Recompute resources from nonoverlapping outer commands; preserve raw audits."""
from pathlib import Path
from datetime import datetime
import json,hashlib,math
ROOT=next(p for p in Path(__file__).resolve().parents if(p/'scripts/five_telemetry.py').is_file())
CASE=Path(__file__).resolve().parents[3]
EV=CASE/'rocq/report/evidence'
index=json.loads((EV/'workflow-run-index.json').read_text())
archives=json.loads((EV/'run-archives.json').read_text())['runs']
def archive(raw):return ROOT/archives[str(Path(raw).relative_to(ROOT))]
records=[];all_commands=[];suppressed=[]
for skill,raw in index['runs'].items():
 arc=archive(raw);meta=json.loads((arc/'run.json').read_text());metrics=json.loads((arc/'metrics.json').read_text())
 commands=meta['commands'];assert commands
 for cmd in commands:
  assert cmd['gnu_time'] is not None and cmd['peak_process_tree_rss_sampled_bytes'] is not None
  lines=(arc/cmd['time_log']).read_text().splitlines()
  values=[json.loads(line)for line in lines if line.startswith('{')][-1]
  assert all(values[k]==cmd['gnu_time'][k]for k in values)
  all_commands.append((skill,raw,cmd))
 cpu=sum(c['gnu_time']['user_seconds']+c['gnu_time']['system_seconds']for c in commands)
 peak=max(c['peak_process_tree_rss_sampled_bytes']for c in commands)
 individual=max(c['gnu_time']['max_process_rss_kib']*1024 for c in commands)
 records.append({'stage':skill,'raw_run':str(Path(raw).relative_to(ROOT)),'archive':str(arc.relative_to(CASE)),'wall_seconds':metrics['time']['wall_seconds'],'tool_cpu_seconds':cpu,'tool_peak_rss_bytes':peak,'max_individual_process_rss_bytes':individual,'token':metrics['tokens']['total_tokens'],'raw_cost_audit':meta['cost_audit'],'resource_basis':'Only this stage own outer command GNU time and sampled process-tree RSS. Linked exporter child is already enclosed and is excluded from resource addition.','command_ids':[c['id']for c in commands]})
 if skill=='five-align':
  for child in meta['children']:
   cm=json.loads((archive(child)/'run.json').read_text())
   outer=[c for c in commands if datetime.fromisoformat(c['started_at']).timestamp()<=cm['start_epoch'] and datetime.fromisoformat(c['finished_at']).timestamp()>=cm['finish_epoch']]
   assert len(outer)==1
   suppressed.append({'run':str(Path(child).relative_to(ROOT)),'covered_by':{'run':str(Path(raw).relative_to(ROOT)),'command_id':outer[0]['id']},'cpu_seconds_excluded':json.loads((archive(child)/'metrics.json').read_text())['time']['cpu_tool_seconds'],'reason':'Child tool resources are enclosed by the selected outer exporter command.'})
# Every selected command is sequential; this makes max sampled RSS a supported aggregation.
ordered=sorted(all_commands,key=lambda row:row[2]['started_at'])
for (_,_,a),(_,_,b)in zip(ordered,ordered[1:]):assert datetime.fromisoformat(a['finished_at'])<=datetime.fromisoformat(b['started_at'])
e2e=next(r for r in records if r['stage']=='five-e2e')
rawm=json.loads((archive(index['runs']['five-e2e'])/'metrics.json').read_text())
cpu=sum(r['tool_cpu_seconds']for r in records)
excluded=sum(r['cpu_seconds_excluded']for r in suppressed)
assert math.isclose(cpu+excluded,rawm['time']['cpu_tool_seconds'],abs_tol=1e-6)
events=rawm['tokens']['events'];assert len({e['event_id']for e in events})==len(events)
assert sum(e['input_tokens']+e['output_tokens']for e in events)==rawm['tokens']['total_tokens']
result={'schema':'five-cost-normalization/1','status':'passed','method':'Independent check of GNU receipts; select every stage own outer command once, exclude enclosed linked exporter child resources; sequential interval check; token event-ID union. Raw metadata and failed built-in audits remain unchanged.','raw_builtin_audit_status':'incomplete','reason':'The align exporter was both wrapped by a metered command and linked as a measured child. Built-in aggregation counts its resources twice and rejects the overlap. This report independently removes exactly that duplicate.','records':records,'suppressed_resource_runs':suppressed,'inclusive':{'wall_seconds':e2e['wall_seconds'],'tool_cpu_seconds':cpu,'tool_peak_rss_bytes':max(r['tool_peak_rss_bytes']for r in records),'max_individual_process_rss_bytes':max(r['max_individual_process_rss_bytes']for r in records),'token':{k:rawm['tokens'][v]for k,v in [('input','input_tokens'),('output','output_tokens'),('total','total_tokens'),('cached_input','cached_input_tokens'),('reasoning_output','reasoning_output_tokens')]}},'limitations':'10ms requested RSS sampling may miss peaks or count shared pages twice. Model-service/desktop memory unobserved. Post-finish archival/index/Git work excluded.'}
(EV/'normalized-cost-audit.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps({'normalized_cost_audit':'passed','raw_builtin_audit':'incomplete','inclusive':result['inclusive'],'suppressed_runs':len(suppressed)},indent=2))
