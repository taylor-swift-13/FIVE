from pathlib import Path
import sys,json,hashlib,os
R=Path.cwd();sys.path.insert(0,str(R/'scripts'));from five_telemetry import Run
P=R/'paparazzi/report/quat_rotation_paths';BASE=R/'_build/quat-rotation-ultra';SESSION='/mnt/c/Users/50635/.codex/sessions/2026/11/20/rollout-2026-11-20T11-09-08-01a1f6ed-e6e5-7551-a795-35a639dde3af.jsonl'
ENTRIES=['float_quat_vmult','float_rmat_of_quat','float_rmat_vmult'];NAMES=['FiveQuatVmult','FiveRmatOfQuat','FiveRmatVmult']
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def dump(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(x,indent=2)+'\n')
def case(e):return R/'paparazzi/models'/e
def hand(e,stage,status,paths,limitations=[]):
 C=case(e);dump(C/stage/'handoff.json',{'schema':'five-stage-handoff/1','case_id':e,'stage':stage,'status':status,'target':json.loads((C/'prepare/source/bindings.json').read_text())['target'],'paths_relative_to':'case','outputs':[{'role':role,'path':os.path.relpath(p,C),'sha256':sha(p)}for role,p in paths.items()],'limitations':limitations})
def validate(e,stage):
 C=case(e);h=json.loads((C/stage/'handoff.json').read_text());assert h['status'] not in ('failed','blocked');
 for o in h['outputs']:assert sha(C/o['path'])==o['sha256'],o
 return h
def costs(stage,run):
 m=run.read('metrics.json');t=m['tokens'];record={'stage':stage,'run':str(run.folder.relative_to(R)),'status':'recorded','evidence':[str((run.folder/x).relative_to(R))for x in ['run.json','metrics.json']],'time':{'wall_seconds':m['time']['wall_seconds'],'tool_cpu_seconds':m['time']['cpu_tool_seconds']},'token':{'input':t.get('input_tokens'),'output':t.get('output_tokens'),'total':t.get('total_tokens'),'cached_input':t.get('cached_input_tokens'),'reasoning_output':t.get('reasoning_output_tokens')},'memory':{'tool_peak_rss_bytes':m['memory']['peak_process_tree_rss_sampled_bytes']},'scope':'Shared actual three-case phase; exact event union counted once. Per-case allocation unavailable (null), not estimated.'}
 shared=P/(stage+'-costs.json');dump(shared,{'schema':'five-stage-costs/1','records':[record]})
 for e in ENTRIES:dump(case(e)/stage/'report/costs.json',{'schema':'five-stage-costs/1','records':[{'stage':stage,'run':str(run.folder.relative_to(R)),'status':'recorded','shared_cost_reference':str(shared.relative_to(R)),'evidence':record['evidence'],'time':{'wall_seconds':None,'tool_cpu_seconds':None},'token':dict.fromkeys(record['token']),'memory':{'tool_peak_rss_bytes':None},'reason':'Batch-shared phase measured; no independent per-case allocation boundary.'}]})
def finish_prepare():
 run=Run(BASE/'20261120T031036-3a72328d82/five-prepare');outs={}
 for e in ENTRIES:
  C=case(e);paths={'source':C/'prepare/source'/(e+'.c'),'bindings':C/'prepare/source/bindings.json','types':C/'prepare/source/quat_types.h','verification-request':C/'prepare/verification-request.json','extraction':C/'prepare/extraction.json'}
  for role,p in paths.items():run.capture(p,e+'-'+role,area='inputs');outs[e+'-'+role]=p
 run.capture(P/'runtime-configuration.json','runtime-configuration',area='inputs');run.finish('passed','Three exact original function slices frozen; no external calls or model clipping.',outs);costs('prepare',run)
 for e in ENTRIES:
  C=case(e);hand(e,'prepare','proved',{x:C/'prepare'/p for x,p in {'source':'source/'+e+'.c','bindings':'source/bindings.json','types':'source/quat_types.h','verification-request':'verification-request.json','extraction':'extraction.json','costs':'report/costs.json'}.items()})
def start(stage):
 for e in ENTRIES:validate(e,{'cbmc':'prepare','align':'cbmc','rocq':'align'}[stage])
 r=Run.start(BASE,'five-'+stage,[],json.loads((BASE/'scope.json').read_text()),usage_session=SESSION,invocation_kind='skill-session');dump(BASE/(stage+'-run.json'),{'run':str(r.folder)});print(r.folder)
if __name__=='__main__':
 if sys.argv[1]=='finish-prepare':finish_prepare()
 else:start(sys.argv[1])
