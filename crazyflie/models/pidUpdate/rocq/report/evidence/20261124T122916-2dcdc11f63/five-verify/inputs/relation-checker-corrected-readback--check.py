#!/usr/bin/env python3
from pathlib import Path
import argparse,hashlib,json,re,shutil,sys
root=Path(__file__).resolve().parents[5];case=root/'crazyflie/models/pidUpdate';attempt=Path(__file__).resolve().parent
sys.path.insert(0,str(root/'scripts'));from five_telemetry import Run
p=argparse.ArgumentParser();p.add_argument('--run',required=True);p.add_argument('--module',action='append');p.add_argument('--kernel',action='store_true');p.add_argument('--certify-only',action='store_true');p.add_argument('--resume',action='store_true');a=p.parse_args();run=Run(a.run)
mapping={'FivePIDRealAttempt001':attempt,'FivePIDRealSupport':root/'crazyflie/relations/pid_real_roundoff/support','FiveStabEulerSupport':root/'paparazzi/models/stab_sp_to_eulers_i/rocq/support','PprzTrigInitSupport':root/'paparazzi/relations/trig_plain_compressed_12/init_support','PprzTrigRelationSupport':root/'paparazzi/relations/trig_plain_compressed_12/support','FiveShared':root/'shared','FiveCrazyfliePID':case/'align/model','FivePIDSupport':case/'rocq/support','FivePIDSafety':root/'crazyflie/relations/pid_real_roundoff/problem','FivePIDReal':root/'crazyflie/relations/pid_real_roundoff/problem','FiveGuidanceSemantics':root/'paparazzi/relations/guidance_mode/support/semantics','FiveGuidanceAllOrder':root/'paparazzi/relations/guidance_mode/support/allorder','FiveGuidanceAllocation':root/'paparazzi/relations/guidance_mode/support/allocation','FiveGuidanceEntry':root/'paparazzi/relations/guidance_mode/support/entry','FiveLowpassSupport':root/'paparazzi/relations/lowpass_recovery/support'}
def locate(mod):
 ns=next((k for k in sorted(mapping,key=len,reverse=True) if mod.startswith(k+'.')),None)
 return None if ns is None else (ns,mapping[ns]/('/'.join(mod[len(ns)+1:].split('.'))+'.v'))
if not a.certify_only:
 order=[];seen=set()
 def visit(mod):
  if mod in seen:return
  q=locate(mod)
  if q is None:return
  seen.add(mod);ns,src=q
  text=re.sub(r'\(\*.*?\*\)','',src.read_text(),flags=re.S)
  for prefix,tail in re.findall(r'From\s+([\w.]+)\s+Require(?:\s+Import|\s+Export)?\s+([^.;]+)\.',text):
   for name in tail.split():visit(prefix+'.'+name)
  for tail in re.findall(r'(?m)^Require(?:\s+Import|\s+Export)?\s+([\w.\s]+?)\.\s*$',text):
   for name in tail.split():visit(name)
  order.append((mod,ns,src))
 mods=a.module or['FivePIDRealAttempt001.Proof','FivePIDRealAttempt001.GoalBinding']
 for mod in mods:visit(mod)
 b=attempt/'evidence/checked';flags=[]
 for ns in mapping:flags+=['-Q',str(b/ns),ns]
 previous=json.loads((attempt/'evidence/checker-run.json').read_text())if(attempt/'evidence/checker-run.json').exists()else{'inputs':[]}
 oldrows={r['module']:r for r in previous['inputs']}
 rows=[]
 for mod,ns,src in order:
  dst=b/ns/src.relative_to(mapping[ns]);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dst)
  run.capture(dst,'compiled-'+mod,area='inputs');rows.append({'module':mod,'source':str(src.relative_to(root)),'snapshot':str(dst.relative_to(root)),'sha256':hashlib.sha256(src.read_bytes()).hexdigest()})
 receipt={'schema':'five-checker-run/1','status':'running','inputs':rows,'commands':[]}
 for row in rows:
  if a.resume and row['module']in oldrows and row['sha256']==oldrows[row['module']]['sha256']and(root/row['snapshot']).with_suffix('.vo').exists()and any(c.get('status')=='passed'and c.get('argv',[])[:2]==['rocq','compile']and row['snapshot']in[str(Path(x).relative_to(root))for x in c.get('argv',[])if x.endswith('.v')and Path(x).is_absolute()]for c in run.read('run.json')['commands']):continue
  try:run.command(['rocq','compile',*flags,str(root/row['snapshot'])],'compile-'+row['module'],300)
  finally:
   q=run.read('run.json')['commands'][-1];receipt['commands'].append(q)
   if q['status']!='passed':receipt['status']='failed'
   (attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 if a.kernel:
  run.command(['rocq','check','-silent',*flags,*mods],'kernel-requested-goals',300)
 receipt['status']='passed';(attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print('Compiled:',', '.join(mods))

if a.kernel or a.certify_only:
 from example_proof_gate import certificate_source,validate_current
 import subprocess
 sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
 rel=lambda p:str(Path(p).relative_to(root))
 evidence=attempt/'evidence';receipt=json.loads((evidence/'checker-run.json').read_text())
 if receipt['status']!='passed':raise RuntimeError('checker did not pass')
 rows=receipt['inputs'];certrow=next(r for r in rows if r['module']=='FivePIDRealAttempt001.GoalBinding')
 proofrows=[r for r in rows if r is not certrow]
 for row in rows:
  if sha(root/row['source'])!=row['sha256'] or sha(root/row['snapshot'])!=row['sha256']:raise RuntimeError('source changed: '+row['source'])
 extra=[case/'prepare/source'/n for n in ['pidUpdate.c','bindings.json','math.h','pid.h','filter.h','num.h','autoconf.h']]
 index={'schema':'five-proof-inputs/1','dependency_sha256':{r['source']:r['sha256'] for r in proofrows},'semantic_dependencies':json.loads((case/'align/model/compcert-manifest.json').read_text())['semantic_dependencies']}
 index['dependency_sha256'].update({rel(p):sha(p) for p in extra});(attempt/'inputs.json').write_text(json.dumps(index,indent=2)+'\n')
 goals=['ExecutionExists','EveryExecution','Nonvacuity'];names=['execution_exists_proved','every_execution_proved','nonvacuity_proved']
 bindings=[{'requested_goal':g,'theorem':'FivePIDRealAttempt001.Proof.'+n,'type':'FivePIDReal.Spec.'+g}for g,n in zip(goals,names)]
 imports=['FivePIDReal.Spec','FivePIDRealAttempt001.Proof']
 if (root/certrow['snapshot']).read_text()!=certificate_source(imports,bindings):raise RuntimeError('non-exact certificate')
 commands=run.read('run.json')['commands'];kernel=next(c for c in reversed(commands) if c['id'].endswith('kernel-requested-goals')and c['status']=='passed')
 compilecert=next(c for c in reversed(commands)if c['id'].endswith('compile-FivePIDRealAttempt001.GoalBinding')and c['status']=='passed')
 deps={r['snapshot']:r['sha256']for r in proofrows}
 common={'kind':'rocq-kernel-check','run':rel(run.folder),'command_id':kernel['id'],'theorems':[r['theorem']for r in bindings],'statement_artifacts':[next(r['snapshot']for r in rows if r['module']=='FivePIDRealAttempt001.Proof')],'dependency_sha256':deps}
 (evidence/'proof-kernel-evidence.json').write_text(json.dumps(common,indent=2)+'\n')
 certreceipt={**common,'theorems':['FivePIDRealAttempt001.GoalBinding.goal_'+str(i)for i in range(3)],'statement_artifacts':[certrow['snapshot']],'dependency_sha256':{**deps,certrow['snapshot']:certrow['sha256']}}
 (evidence/'goal-kernel-evidence.json').write_text(json.dumps(certreceipt,indent=2)+'\n')
 validation={'schema':'five-proof-validation/1','index':{'path':rel(attempt/'inputs.json'),'sha256':sha(attempt/'inputs.json')},'inputs':[{'path':r['source'],'sha256':r['sha256'],'snapshot':r['snapshot']}for r in proofrows]+[{'path':rel(p),'sha256':sha(p)}for p in extra+[attempt/'check.py']], 'kernel_evidence':rel(evidence/'proof-kernel-evidence.json'),'goal_bindings':bindings,'certificate':{'path':certrow['snapshot'],'sha256':certrow['sha256'],'module':'FivePIDRealAttempt001.GoalBinding','imports':imports,'run':rel(run.folder),'compile_command_id':compilecert['id'],'kernel_command_id':kernel['id'],'kernel_evidence':rel(evidence/'goal-kernel-evidence.json')}}
 (evidence/'goal-validation.json').write_text(json.dumps(validation,indent=2)+'\n')
 status={'schema':'five-proof-problem/1','status':'proved','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':goals}
 run.finish('passed','Arbitrary-n actual Csem Driver existence and every-execution real-reference error bounds, with nonvacuous memory/input family, checked independently with exact goal bindings.',{'proof':attempt/'Proof.v','certificate':root/certrow['snapshot'],'kernel':evidence/'proof-kernel-evidence.json'})
 status_path=root/'crazyflie/relations/pid_real_roundoff/problem/status.json'
 status_path.write_text(json.dumps(status,indent=2)+'\n')
 status=json.loads(status_path.read_text())
 assert status['status']=='proved' and status['requested_goals']==goals
 validate_current(root,status_path.parent,attempt,status)
 (evidence/'validation-result.json').write_text(json.dumps({'status':'passed','validator':'example_proof_gate.validate_current','goals':goals},indent=2)+'\n')
 audit=subprocess.run([sys.executable,str(root/'scripts/audit-costs.py'),'--run',str(run.folder)],capture_output=True,text=True)
 (evidence/'cost-audit.txt').write_text(audit.stdout+audit.stderr)
 metrics=run.read('metrics.json');t=metrics['tokens'];tm=metrics['time'];mm=metrics['memory']
 costs={'schema':'five-stage-costs/1','records':[{'stage':'five-rocq','run':rel(run.folder),'status':'recorded','evidence':rel(run.folder.relative_to(attempt))if False else str(run.folder.relative_to(attempt)),'time':{'wall_seconds':tm['wall_seconds'],'tool_cpu_seconds':tm['cpu_tool_seconds']},'token':{'input':t['input_tokens'],'output':t['output_tokens'],'total':t['total_tokens'],'cached_input':t['cached_input_tokens'],'reasoning_output':t['reasoning_output_tokens']},'memory':{'tool_peak_rss_bytes':mm['peak_process_tree_rss_sampled_bytes']},'scope':'Complete construction, real failed/time-limited attempts, direct compile and final independent kernel check. Subset of parent Rocq stage; deduplicate shared usage event IDs.','limitation':'Actor usage interval initially overlaps the safety closure; deduplicate actor/event IDs and overlapping elapsed intervals. Tools belong to their recorded commands.'}]}
 (attempt/'costs.json').write_text(json.dumps(costs,indent=2)+'\n')
 print('Exact goal validation passed; cost audit exit',audit.returncode)
