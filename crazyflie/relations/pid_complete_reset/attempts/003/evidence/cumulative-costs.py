#!/usr/bin/env python3
from pathlib import Path
import argparse,json,hashlib,datetime,time,resource
r=Path('/home/yangfp/five');d=r/'_build/complete-reset-close'
parser=argparse.ArgumentParser();parser.add_argument('--output',required=True);parser.add_argument('--allow-open',action='store_true');args=parser.parse_args()
roots=[r/'runs/20261126T033248-1d23b5ddc3/five-verify',r/'runs/20261126T081924-d167f8ee49/five-verify',Path((d/'run.txt').read_text().strip())]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
nodes={}
def visit(p):
 p=p.resolve()
 if p in nodes:return
 j=json.loads((p/'run.json').read_text());nodes[p]=j
 for q in j.get('children',[]):visit(Path(q)if Path(q).is_absolute()else r/q)
for p in roots:visit(p)
open_runs=[str(p.relative_to(r))for p,j in nodes.items()if j['status']=='running']
if open_runs and not args.allow_open:raise RuntimeError('Cost ledger refuses finalization with running stages: '+str(open_runs))
events={};sources=[];records=[];commands=[];missing_samples=[];gnu_missing=[]
def event_union(rows):
 for e in rows:
  ident=e['event_id'];value={k:e[k]for k in ['input_tokens','output_tokens','cached_input_tokens','reasoning_output_tokens']}
  if ident in events:assert events[ident]==value,ident
  events[ident]=value
for p,j in nodes.items():
 m=json.loads((p/'metrics.json').read_text());tokens=j.get('tokens',{});event_union(tokens.get('events',[]))
 sources.append({'run':str(p.relative_to(r)),'run_sha256':sha(p/'run.json'),'metrics_sha256':sha(p/'metrics.json'),'actual_event_count':len(tokens.get('events',[])),'usage_source':tokens.get('source'),'usage_status':tokens.get('status')})
 records.append({'stage':j['skill'],'run':str(p.relative_to(r)),'status':j['status'],'evidence':str((p/'metrics.json').relative_to(r)),'time':{'wall_seconds':m['time']['wall_seconds'],'tool_cpu_seconds':m['time']['cpu_tool_seconds']},'token':{k:m['tokens'].get(v)for k,v in [('input','input_tokens'),('output','output_tokens'),('total','total_tokens'),('cached_input','cached_input_tokens'),('reasoning_output','reasoning_output_tokens')]},'memory':{'tool_peak_rss_bytes':m['memory'].get('peak_process_tree_rss_sampled_bytes'),'max_individual_process_rss_bytes':m['memory'].get('max_individual_process_rss_bytes')},'additivity':'Do not sum these overlapping wrapper/phase rows; total below is event union and direct overall interval.'})
 for c in j.get('commands',[]):
  commands.append((p,c));tag=str(p.relative_to(r))+'/'+c['id']
  if not c.get('peak_process_tree_rss_sampled_bytes'):missing_samples.append({'command':tag,'sampled_tree_rss_bytes':c.get('peak_process_tree_rss_sampled_bytes'),'gnu_individual_peak_rss_bytes':c.get('gnu_time',{}).get('max_process_rss_kib',0)*1024,'note':'A real GNU time single-process measurement is retained; it is not relabelled as a process-tree sample.'})
  if not c.get('gnu_time',{}).get('max_process_rss_kib'):gnu_missing.append(tag)
prelude=roots[-1]/'evidence/current-user-turn-prelude-usage.json';extra=json.loads(prelude.read_text());event_union(extra['events'])
# Three entire actor threads are dedicated to this relation: original proof worker,
# current root (initial verification + continuation), and current proof worker.
# Use actual full actor receipts ONLY at cumulative scope; no per-skill allocation.
import sys
sys.path.insert(0,str(r/'scripts'))
from codex_usage import receipt as provider_receipt
actor_specs=[('original-dedicated-proof-worker','rollout-2026-11-26T11-33-38-01a215ea-7c65-7d63-9c0f-5f800a23e447.jsonl'),('current-dedicated-relation-root','rollout-2026-11-26T16-17-39-01a216ee-8150-7ed1-965a-f187e02a87e3.jsonl'),('current-dedicated-proof-worker','rollout-2026-11-26T16-53-33-01a2170f-6079-7482-ad76-5eea2fc679fa.jsonl')]
actor_receipts=[]
for label,name in actor_specs:
 src=Path('/mnt/c/Users/50635/.codex/sessions/2026/11/26')/name
 if not src.exists():src=Path('/mnt/c/Users/50635/.codex/archived_sessions')/name
 assert src.exists(),str(src)
 with src.open()as stream:header=json.loads(stream.readline())['payload']
 if label.endswith('proof-worker'):assert 'reset' in header['source']['subagent']['thread_spawn']['agent_path']
 observed=provider_receipt(src);assert observed['complete'],observed['notes']
 # A resumed root can inherit a nonzero cumulative counter before its first
 # actual call in this actor file. Use the provider's explicit first-call last
 # usage instead of charging that inherited baseline. Never guess this delta.
 first_info=None;first_line=None
 with src.open() as stream:
  for line_no,line in enumerate(stream,1):
   item=json.loads(line);pay=item.get('payload',{})
   if item.get('type')=='event_msg'and pay.get('type')=='token_count'and pay.get('info',{}).get('total_token_usage'):
    first_info=pay['info'];first_line=line_no;break
 assert first_info and observed['events']
 reported_last=first_info.get('last_token_usage');reported_total=first_info['total_token_usage']
 assert reported_last is not None,'Cannot infer initial call without explicit provider last_token_usage'
 keys=['input_tokens','output_tokens','cached_input_tokens','reasoning_output_tokens']
 assert all(type(reported_last.get(k))is int and 0<=reported_last[k]<=reported_total[k] for k in keys)
 if any(reported_last[k]!=reported_total[k]for k in keys):
  initial=observed['events'][0];assert all(initial[k]==reported_total[k]for k in keys)
  assert initial['event_id']not in events,'A raw per-run record unexpectedly charged inherited baseline'
  fixed=dict(initial);fixed.update({k:reported_last[k]for k in keys});fixed['event_id']=initial['event_id']+':explicit-first-call-usage'
  observed['events'][0]=fixed
  observed['initial_counter_normalization']={'source_line':first_line,'raw_cumulative_total':reported_total,'explicit_first_call_last_usage':reported_last,'excluded_pre_session_baseline':{k:reported_total[k]-reported_last[k]for k in keys},'original_snapshot_event_id':initial['event_id'],'policy':'Reported first-call usage replaces inherited cumulative baseline only; later events remain exact cumulative differences.'}
  observed['totals']={k:sum(e[k]for e in observed['events'])for k in keys};observed['total_tokens']=observed['totals']['input_tokens']+observed['totals']['output_tokens']
 event_union(observed['events'])
 observed['case_attribution']='Whole actor thread dedicated to this relation; includes routing/initial prompt, inter-stage work and final worker report. Never represented as exclusive per-stage consumption.'
 dest=roots[-1]/'evidence'/('full-case-actor-'+label+'-usage.json');dest.write_text(json.dumps(observed,indent=2)+'\n')
 actor_receipts.append({'role':label,'receipt':str(dest.relative_to(r)),'sha256':sha(dest),'actual_events':len(observed['events']),'actual_tokens':observed['total_tokens'],'last_provider_event':observed['events'][-1]['event_id']if observed['events']else None})
totals={k:sum(e[v]for e in events.values())for k,v in [('input','input_tokens'),('output','output_tokens'),('cached_input','cached_input_tokens'),('reasoning_output','reasoning_output_tokens')]};totals['total']=totals['input']+totals['output']
master=nodes[roots[0].resolve()];end=master.get('finish_epoch');publication_epoch=time.time()
intervals=[]
for p,j in nodes.items():
 if p==roots[0].resolve():continue
 if j.get('finish_epoch')is not None:intervals.append((j['start_epoch'],j['finish_epoch']))
old_after=master.get('codex_usage_boundary',{}).get('after',{}).get('last_event_timestamp')
if old_after:intervals.append((master['start_epoch'],datetime.datetime.fromisoformat(old_after.replace('Z','+00:00')).timestamp()))
req=extra.get('request_metadata',{}).get('timestamp')
if req:intervals.append((datetime.datetime.fromisoformat(req.replace('Z','+00:00')).timestamp(),nodes[roots[-1].resolve()]['start_epoch']))
merged=[]
for start,finish in sorted(intervals):
 if merged and start<=merged[-1][1]:merged[-1][1]=max(finish,merged[-1][1])
 else:merged.append([start,finish])
peak_tree=max((c.get('peak_process_tree_rss_sampled_bytes')or 0 for p,c in commands),default=0)
peak_individual=max((c.get('gnu_time',{}).get('max_process_rss_kib',0)*1024 for p,c in commands),default=0)
# Do not assert a simultaneous union peak without joint sampling.
parallel=[]
for i,(pa,a)in enumerate(commands):
 if not a.get('started_at')or not a.get('finished_at'):continue
 for pb,b in commands[i+1:]:
  if pa==pb or not b.get('started_at')or not b.get('finished_at'):continue
  if max(a['started_at'],b['started_at'])<min(a['finished_at'],b['finished_at']):parallel.append([str(pa.relative_to(r))+'/'+a['id'],str(pb.relative_to(r))+'/'+b['id']])
configs=[]
for model in ['filterReset','filterReset_cmath','pidReset','pidUpdate']:
 p=r/'crazyflie/models'/model/'align/model/compcert-manifest.json';j=json.loads(p.read_text());configs.append({'model':model,'manifest':str(p.relative_to(r)),'manifest_sha256':sha(p),'source':j['source'],'target':j['target']})
result={'schema':'five-cumulative-costs/1','status':'observed-so-far'if open_runs else'recorded','scope':'Complete-reset task: original stock-interface preparation/attempts001-002, prior review, selected-C-binding preparation/align/attempt003, root orchestration, every recorded failed/retried/check command. Reused pre-existing pidReset/pidUpdate construction not charged a second time.','records':records,'total':{'time':{'wall_seconds':None if end is None else publication_epoch-master['start_epoch'],'original_wrapper_wall_seconds':None if end is None else end-master['start_epoch'],'post_wrapper_cost_finalization_seconds':None if end is None else publication_epoch-end,'publication_epoch':publication_epoch,'wall_scope':'Actual original overall start through this final cost-publication observation, including suspension/wait and measured post-wrapper finalization; not a sum of stage times.','recorded_stage_interval_union_seconds':sum(b-a for a,b in merged),'interval_scope':'Union of actual recorded phase intervals plus original-actor observation/prelude; not claimed exclusive CPU/authoring time.','tool_cpu_seconds_recorded_commands':sum(c.get('gnu_time',{}).get('user_seconds',0)+c.get('gnu_time',{}).get('system_seconds',0)for p,c in commands)},'token':totals,'memory':{'tool_peak_rss_bytes':peak_tree,'tool_peak_scope':'Maximum actually observed single-command tool-process-tree RSS sample across history; not a simultaneous all-task process union.','max_individual_process_rss_bytes':peak_individual,'individual_peak_method':'Maximum real GNU time maxRSS in bytes, including short gcc --version fallback2480KiB.','joint_tool_peak_rss_bytes':None if parallel or missing_samples else peak_tree,'joint_peak_reason':'No joint sampling for overlapping runs or missing tree samples; never estimate by sum/max of child peaks.'if parallel or missing_samples else None,'missing_tree_samples':missing_samples,'commands_without_individual_gnu_rss':gnu_missing,'overlapping_command_pairs':len(parallel)}},'token_accounting':{'method':'Union by actual provider event_id across every raw actor run plus actual current-user prelude; repeated IDs must have identical counters. Cache/reasoning are subsets.','whole_case_actor_receipts':actor_receipts,'unique_event_count':len(events),'actor_count':len(set(k.split(':',1)[0]for k in events)),'prelude_receipt':str(prelude.relative_to(r)),'prelude_sha256':sha(prelude),'prelude_tokens':extra['total_tokens']},'publisher_process_observation':{'tool_cpu_seconds':resource.getrusage(resource.RUSAGE_SELF).ru_utime+resource.getrusage(resource.RUSAGE_SELF).ru_stime,'max_individual_process_rss_bytes':resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024,'scope':'Actual publisher process through this observation; deterministic cost serialization after tool wrappers closed, not a fabricated skill run.'},'primary_sources':sources,'model_configurations':configs,'failed_recorded_commands':sum(c.get('status')not in ['passed']for p,c in commands),'recorded_command_count':len(commands),'open_runs':open_runs,'historical_unmetered_notes':[{'run':str(p.relative_to(r)),'note':j.get('scope',{}).get('earlier_unmetered_failure')}for p,j in nodes.items()if j.get('scope',{}).get('earlier_unmetered_failure')]}
out=Path(args.output);out.parent.mkdir(parents=True,exist_ok=True);out.write_text(json.dumps(result,indent=2)+'\n');print(json.dumps({'status':result['status'],'runs':len(nodes),'events':len(events),'tokens':totals['total'],'recorded_commands':len(commands),'open_runs':open_runs},indent=2))
