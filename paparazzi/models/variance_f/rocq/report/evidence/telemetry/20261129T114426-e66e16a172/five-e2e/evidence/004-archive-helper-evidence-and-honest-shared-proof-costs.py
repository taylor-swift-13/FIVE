from pathlib import Path
import json,hashlib,shutil,subprocess,os
root=Path.cwd();c=root/'paparazzi/models/variance_f';ev=c/'rocq/report/evidence'
runtime=json.loads((ev/'runtime-metadata.json').read_text())
costs=json.loads((c/'rocq/report/costs.json').read_text())
primary=next(r for r in reversed(costs['records'])if r['stage']=='five-verify')
helper_rows=[];archive_map={}
for helper in runtime['helpers']:
 role=helper['role'];raw=root/helper['run'];meta=json.loads((raw/'run.json').read_text());m=json.loads((raw/'metrics.json').read_text())
 audit=subprocess.run(['python3','scripts/audit-costs.py','--run',str(raw)],capture_output=True,text=True)
 out=ev/('cost-audit-helper-'+role+'.stdout.log');err=ev/('cost-audit-helper-'+role+'.stderr.log');out.write_text(audit.stdout);err.write_text(audit.stderr)
 dst=ev/'helper-runs'/meta['run_id']/meta['skill'];dst.parent.mkdir(parents=True,exist_ok=True);shutil.copytree(raw,dst)
 assert (dst/'run.json').read_bytes()==(raw/'run.json').read_bytes()
 rel=str(dst.relative_to(c));archive_map[helper['run']]=str(dst.relative_to(root))
 tk=m['tokens'];tm=m['time'];mm=m['memory']
 issues=meta.get('cost_audit',{}).get('issues',[])
 reason='; '.join(issues)or None
 rec={'stage':'five-verify','role':role,'run':rel,'status':'recorded',
 'time':{'wall_seconds':tm['wall_seconds'],'tool_cpu_seconds':tm['cpu_tool_seconds']},
 'token':{'input':tk['input_tokens'],'output':tk['output_tokens'],'total':tk['total_tokens'],'cached_input':tk['cached_input_tokens'],'reasoning_output':tk['reasoning_output_tokens']},
 'memory':{'tool_peak_rss_bytes':None if role=='closure_initial'else mm['peak_process_tree_rss_sampled_bytes'],'max_individual_process_rss_bytes':mm['max_individual_process_rss_bytes']},
 'evidence':[rel+'/run.json',rel+'/metrics.json',str(out.relative_to(c)),str(err.relative_to(c))],
 'cost_audit':{'status':meta.get('cost_audit',{}).get('status'),'exit_code':audit.returncode,'issues':issues},
 'measurement_scope':'Independent helper invocation; actual session counters and tool receipts. Overlapping tool jobs do not have a measured combined RSS. Original invocation_kind and audit defects retained; never relabeled.',
 'missing_reason':reason,'observed_recorded_tool_cpu_seconds':tm.get('cpu_recorded_tool_seconds'),
 'observed_max_child_sampled_rss_bytes':mm.get('max_child_tree_rss_sampled_bytes'),
 'agent_observed':helper['observed'],'original_invocation_kind':meta.get('invocation_kind')}
 helper_rows.append(rec)
costs['records']+=helper_rows
(c/'rocq/report/costs.json').write_text(json.dumps(costs,indent=2)+'\n')
for goal in ['no_error','termination','zero_variance_refutation']:
 a=c/'rocq'/goal/'attempts/001';records=[]
 for row in [primary,*helper_rows]:
  rec=json.loads(json.dumps(row));rec['run']=os.path.relpath(c/row['run'],a)
  rec['evidence']=[os.path.relpath(c/p,a)for p in row['evidence']]
  rec['shared_costs']=rec['run']+'/metrics.json'
  if 'role'in row:
   who=row['agent_observed'];label='runtime-'+row['role']+'.json'
   obs={'type':'turn_context',**who}
   (a/'evidence'/label).write_text(json.dumps({'schema':'five-runtime-metadata/1','selected_runtime_metadata':[obs],'scope':'Actual independently metered helper source-authoring turn; raw run audit/classification preserved.'},indent=2)+'\n')
  else:who={'model':'gpt-6.1-sol','effort':'ultra'};label='runtime-metadata.json'
  rec['agent']={'model':who['model'],'requested_reasoning_effort':who['effort'],'actual_reasoning_effort':who['effort'],'evidence':'evidence/'+label,'reference_default_reasoning_effort':'medium'}
  rec['allocation']='Shared complete invocation record, not allocated per theorem. Repeated references across goals must be deduplicated by run/token event ID. Missing raw measurements remain null.'
  records.append(rec)
 (a/'costs.json').write_text(json.dumps({'schema':'five-stage-costs/1','records':records},indent=2)+'\n')
notes={'status':'incomplete','verification_checks':'passed independently','scope':'Accounting limits are separate from formal proof acceptance. No closed raw run was rewritten.','primary':primary['cost_audit'],'helpers':[{'role':r['role'],'cost_audit':r['cost_audit'],'missing_reason':r['missing_reason']}for r in helper_rows],'historical_unclosed_runs':['runs/20261129T105418-e1f1d1778c/five-e2e','runs/20261129T105817-5bb282395f/five-align'],'joint_parallel_rss_bytes':None,'joint_parallel_rss_reason':'Helper and primary tool-command windows overlapped; no combined process-tree sampler covered those separate jobs. Maxima are not added or presented as a joint peak.','full_historical_model_tokens':None,'full_historical_boundary_reason':'Original e2e and align runs were never closed; no terminal boundary can be reconstructed without guessing. Closed preparation/CBMC and all current actor intervals remain linked.'}
(ev/'measurement-limitations.json').write_text(json.dumps(notes,indent=2)+'\n')
(ev/'helper-archive-map.json').write_text(json.dumps(archive_map,indent=2)+'\n')
h=json.loads((c/'rocq/handoff.json').read_text())
h['outputs'].append({'role':'measurement_limitations','path':str((ev/'measurement-limitations.json').relative_to(c)),'sha256':hashlib.sha256((ev/'measurement-limitations.json').read_bytes()).hexdigest()})
for row in h['outputs']:row['sha256']=hashlib.sha256((c/row['path']).read_bytes()).hexdigest()
(c/'rocq/handoff.json').write_text(json.dumps(h,indent=2)+'\n')
print(json.dumps({'helper_rows':len(helper_rows),'raw_audits':[r['cost_audit']for r in helper_rows],'joint_rss':'unknown; no fabricated peak'}))
