#!/usr/bin/env python3
from pathlib import Path
import argparse,hashlib,json,re,shutil,sys
root=Path(__file__).resolve().parents[7];case=root/'crazyflie/models/pidUpdate';attempt=Path(__file__).resolve().parent
sys.path.insert(0,str(root/'scripts'));from five_telemetry import Run
p=argparse.ArgumentParser();p.add_argument('--run',required=True);p.add_argument('--module',action='append');p.add_argument('--kernel',action='store_true');p.add_argument('--certify-only',action='store_true');p.add_argument('--resume',action='store_true');p.add_argument('--show-policy',action='store_true');a=p.parse_args();run=Run(a.run)
mapping={'FivePIDSafetyAttempt001':attempt,'FivePIDTerminationSupport':root/'paparazzi/relations/pid_position_translation/attempts/002/safety','FivePIDTermination':case/'rocq/termination/attempts/001','FiveStabEulerSupport':root/'paparazzi/models/stab_sp_to_eulers_i/rocq/support','PprzTrigInitSupport':root/'paparazzi/relations/trig_plain_compressed_12/init_support','PprzTrigRelationSupport':root/'paparazzi/relations/trig_plain_compressed_12/support','FiveShared':root/'shared','FiveCrazyfliePID':case/'align/model','FivePIDSupport':case/'rocq/support','FivePIDSafety':case/'rocq/no_error/problem','FivePIDReal':root/'crazyflie/relations/pid_real_roundoff/problem','FiveGuidanceSemantics':root/'paparazzi/relations/guidance_mode/support/semantics','FiveGuidanceAllOrder':root/'paparazzi/relations/guidance_mode/support/allorder','FiveGuidanceAllocation':root/'paparazzi/relations/guidance_mode/support/allocation','FiveGuidanceEntry':root/'paparazzi/relations/guidance_mode/support/entry','FiveLowpassSupport':root/'paparazzi/relations/lowpass_recovery/support'}
def locate(mod):
 if mod=='FivePIDTermination.Spec':return('FivePIDTermination',case/'rocq/termination/problem/Spec.v')
 ns=next((k for k in sorted(mapping,key=len,reverse=True) if mod.startswith(k+'.')),None)
 return None if ns is None else (ns,mapping[ns]/('/'.join(mod[len(ns)+1:].split('.'))+'.v'))
import os,time,threading,signal
INNER_SECONDS=1800.0
OUTER_SECONDS=2100.0
POLICY={'direct_verifier_argv':True,'inner_wall_seconds':INNER_SECONDS,'telemetry_outer_wall_seconds':OUTER_SECONDS,'timeout_target':'only a bound Rocq leaf process descended from this checker, with exact final verifier argument and unchanged Linux PID starttime; never GNU time or a process group'}
if a.show_policy:
 print(json.dumps(POLICY,indent=2));raise SystemExit(0)
last_watchdog={}
def checked_command(argv,label):
 global last_watchdog
 stop=threading.Event();owner=os.getpid();start=time.monotonic();bound={};outcome={**POLICY,'triggered':False,'observed_workers':[]}
 def scan():
  table={};workers={}
  for path in Path('/proc').iterdir():
   if not path.name.isdigit():continue
   try:
    pid=int(path.name);stat=path.joinpath('stat').read_text().rpartition(')')[2].split();parent=int(stat[1]);birth=stat[19]
    table[pid]=parent;args=path.joinpath('cmdline').read_bytes().split(b'\0');program=Path(args[0].decode(errors='replace')).name if args and args[0]else''
    if argv[-1].encode()in args and ('rocq'in program or'coqc'in program):workers[pid]=(birth,program)
   except(OSError,ValueError,IndexError):continue
  def descendant(pid):
   seen=set()
   while pid in table and pid not in seen:
    seen.add(pid);pid=table[pid]
    if pid==owner:return True
   return False
  return{pid:data for pid,data in workers.items()if descendant(pid)},table
 def watch():
  while not stop.wait(0.25):
   workers,parents=scan()
   if bound and not any((pid,birth)in bound for pid,(birth,program)in workers.items()):
    outcome['monitor_stopped']='bound workers exited or PID starttime changed';return
   for pid,(birth,program)in workers.items():bound[(pid,birth)]=program
   if time.monotonic()-start<INNER_SECONDS:continue
   leaves=[(pid,birth,program)for pid,(birth,program)in workers.items()if not any(parents.get(other)==pid for other in workers)]
   for pid,birth,program in leaves:
    if(pid,birth)not in bound:continue
    try:
     # Revalidate ancestry, argument, and PID starttime at the signal boundary.
     current,_=scan()
     if current.get(pid)!=(birth,program):continue
     os.kill(pid,signal.SIGTERM);outcome['triggered']=True;outcome.setdefault('signalled_workers',[]).append({'pid':pid,'starttime_ticks':birth,'program':program})
    except ProcessLookupError:pass
   return
 watcher=threading.Thread(target=watch,daemon=True);watcher.start()
 try:return run.command(argv,label,OUTER_SECONDS)
 finally:
  stop.set();watcher.join(timeout=2)
  outcome['observed_workers']=[{'pid':pid,'starttime_ticks':birth,'program':program}for(pid,birth),program in bound.items()]
  outcome['elapsed_seconds']=time.monotonic()-start;last_watchdog=outcome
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
 mods=a.module or['FivePIDSafetyAttempt001.Proof','FivePIDSafetyAttempt001.GoalBinding']
 for mod in mods:visit(mod)
 b=attempt/'evidence/checked';flags=[]
 for ns in mapping:flags+=['-Q',str(b/ns),ns]
 previous=json.loads((attempt/'evidence/checker-run.json').read_text())if(attempt/'evidence/checker-run.json').exists()else{'inputs':[]}
 oldrows={r['module']:r for r in previous['inputs']}
 rows=[]
 for mod,ns,src in order:
  dst=(b/ns/(mod[len(ns)+1:].replace('.','/')+'.v'));dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dst)
  run.capture(dst,'compiled-'+mod,area='inputs');rows.append({'module':mod,'source':str(src.relative_to(root)),'snapshot':str(dst.relative_to(root)),'sha256':hashlib.sha256(src.read_bytes()).hexdigest()})
 receipt={'schema':'five-checker-run/1','status':'running','inputs':rows,'commands':[]}
 for row in rows:
  if a.resume and row['module']in oldrows and row['sha256']==oldrows[row['module']]['sha256']and(root/row['snapshot']).with_suffix('.vo').exists()and any(c.get('status')=='passed'and c.get('argv',[])[:2]==['rocq','compile']and row['snapshot']in[str(Path(x).relative_to(root))for x in c.get('argv',[])if x.endswith('.v')and Path(x).is_absolute()]for c in run.read('run.json')['commands']):continue
  try:checked_command(['rocq','compile',*flags,str(root/row['snapshot'])],'compile-'+row['module'])
  finally:
   q=run.read('run.json')['commands'][-1];receipt['commands'].append({**q,'watchdog':last_watchdog})
   if q['status']!='passed':receipt['status']='failed'
   (attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 if a.kernel:
  checked_command(['rocq','check','-silent',*flags,*mods],'kernel-requested-goals')
 receipt['status']='passed';(attempt/'evidence/checker-run.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print('Compiled:',', '.join(mods))

if a.kernel or a.certify_only:
 from example_proof_gate import certificate_source,validate_current
 import subprocess
 sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
 rel=lambda p:str(Path(p).relative_to(root))
 evidence=attempt/'evidence';receipt=json.loads((evidence/'checker-run.json').read_text())
 if receipt['status']!='passed':raise RuntimeError('checker did not pass')
 rows=receipt['inputs'];certrow=next(r for r in rows if r['module']=='FivePIDSafetyAttempt001.GoalBinding')
 proofrows=[r for r in rows if r is not certrow]
 for row in rows:
  if sha(root/row['source'])!=row['sha256'] or sha(root/row['snapshot'])!=row['sha256']:raise RuntimeError('source changed: '+row['source'])
 extra=[case/'prepare/source'/n for n in ['pidUpdate.c','bindings.json','math.h','pid.h','filter.h','num.h','autoconf.h']]
 index={'schema':'five-proof-inputs/1','dependency_sha256':{r['source']:r['sha256'] for r in proofrows},'semantic_dependencies':json.loads((case/'align/model/compcert-manifest.json').read_text())['semantic_dependencies']}
 index['dependency_sha256'].update({rel(p):sha(p) for p in extra});(attempt/'inputs.json').write_text(json.dumps(index,indent=2)+'\n')
 goals=['NoError','NormalCallSummary','AllReturns'];names=['no_error_proved','normal_call_summary_proved','all_returns_proved']
 bindings=[{'requested_goal':g,'theorem':'FivePIDSafetyAttempt001.Proof.'+n,'type':'FivePIDSafety.Spec.'+g}for g,n in zip(goals,names)]
 imports=['FivePIDSafety.Spec','FivePIDSafetyAttempt001.Proof']
 if (root/certrow['snapshot']).read_text()!=certificate_source(imports,bindings):raise RuntimeError('non-exact certificate')
 commands=run.read('run.json')['commands'];kernel=next(c for c in reversed(commands) if c['id'].endswith('kernel-requested-goals')and c['status']=='passed')
 compilecert=next(c for c in reversed(commands)if c['id'].endswith('compile-FivePIDSafetyAttempt001.GoalBinding')and c['status']=='passed')
 deps={r['snapshot']:r['sha256']for r in proofrows}
 common={'kind':'rocq-kernel-check','run':rel(run.folder),'command_id':kernel['id'],'theorems':[r['theorem']for r in bindings]+['FivePIDSafetyAttempt001.Proof.generated_no_error_proved','FivePIDSafetyAttempt001.Proof.generated_termination_proved'],'statement_artifacts':[next(r['snapshot']for r in rows if r['module']=='FivePIDSafetyAttempt001.Proof')],'dependency_sha256':deps}
 (evidence/'proof-kernel-evidence.json').write_text(json.dumps(common,indent=2)+'\n')
 certreceipt={**common,'theorems':['FivePIDSafetyAttempt001.GoalBinding.goal_'+str(i)for i in range(3)],'statement_artifacts':[certrow['snapshot']],'dependency_sha256':{**deps,certrow['snapshot']:certrow['sha256']}}
 (evidence/'goal-kernel-evidence.json').write_text(json.dumps(certreceipt,indent=2)+'\n')
 validation={'schema':'five-proof-validation/1','index':{'path':rel(attempt/'inputs.json'),'sha256':sha(attempt/'inputs.json')},'inputs':[{'path':r['source'],'sha256':r['sha256'],'snapshot':r['snapshot']}for r in proofrows]+[{'path':rel(p),'sha256':sha(p)}for p in extra+[attempt/'check.py']], 'kernel_evidence':rel(evidence/'proof-kernel-evidence.json'),'goal_bindings':bindings,'certificate':{'path':certrow['snapshot'],'sha256':certrow['sha256'],'module':'FivePIDSafetyAttempt001.GoalBinding','imports':imports,'run':rel(run.folder),'compile_command_id':compilecert['id'],'kernel_command_id':kernel['id'],'kernel_evidence':rel(evidence/'goal-kernel-evidence.json')}}
 (evidence/'goal-validation.json').write_text(json.dumps(validation,indent=2)+'\n')
 status={'schema':'five-proof-problem/1','status':'proved','active_attempt':'../attempts/001','specification':'Spec.v','requested_goals':goals}
 run.finish('passed','Canonical all-successor Csem safety and return summaries, plus explicit generated alignment obligation bindings, checked independently with exact canonical goal bindings.',{'proof':attempt/'Proof.v','certificate':root/certrow['snapshot'],'kernel':evidence/'proof-kernel-evidence.json'})
 validate_current(root,case/'rocq/no_error/problem',attempt,status)
 (evidence/'validation-result.json').write_text(json.dumps({'status':'passed','validator':'example_proof_gate.validate_current','goals':goals},indent=2)+'\n')
 (case/'rocq/no_error/problem/status.json').write_text(json.dumps(status,indent=2)+'\n')
 audit=subprocess.run([sys.executable,str(root/'scripts/audit-costs.py'),'--run',str(run.folder)],capture_output=True,text=True)
 (evidence/'cost-audit.txt').write_text(audit.stdout+audit.stderr)
 metrics=run.read('metrics.json');t=metrics['tokens'];tm=metrics['time'];mm=metrics['memory']
 costs={'schema':'five-stage-costs/1','records':[{'stage':'five-rocq','run':rel(run.folder),'status':'recorded','evidence':rel(run.folder.relative_to(attempt))if False else str(run.folder.relative_to(attempt)),'time':{'wall_seconds':tm['wall_seconds'],'tool_cpu_seconds':tm['cpu_tool_seconds']},'token':{'input':t['input_tokens'],'output':t['output_tokens'],'total':t['total_tokens'],'cached_input':t['cached_input_tokens'],'reasoning_output':t['reasoning_output_tokens']},'memory':{'tool_peak_rss_bytes':mm['peak_process_tree_rss_sampled_bytes']},'scope':'Complete construction, real failed/time-limited attempts, direct compile and final independent kernel check. Subset of parent Rocq stage; deduplicate shared usage event IDs.','limitation':'Command 142 timed out before GNU time completed: direct wall and sampled RSS retained, tool CPU for that command unavailable. No CPU value was reconstructed.'}]}
 prior=json.loads((attempt/'costs.json').read_text())if(attempt/'costs.json').exists()else{'records':[]};costs['records']=prior['records']+[dict(costs['records'][0],outcome='strict-current-replay-with-generated-obligation-bindings',limitation='Fresh replay has its own measured tool CPU/RSS. Historical construction command142 CPU is not reconstructed. Actor interval overlaps CBMC strict replay; deduplicate actor/event IDs and overlapping elapsed intervals.')];
 for row in costs['records']:
  folder=root/row['run'];row['evidence']=[os.path.relpath(folder/n,attempt)for n in ['run.json','metrics.json','result.json']]
  row['agent']={'model':'gpt-6.1-sol','requested_reasoning_effort':'ultra','actual_reasoning_effort':'ultra','session_id':'01a20beb-fa99-7122-adbf-27df96633a13','evidence':os.path.relpath(case/'rocq/report/evidence/runtime-config.json',attempt)}
 (attempt/'costs.json').write_text(json.dumps(costs,indent=2)+'\n')
 print('Exact goal validation passed; cost audit exit',audit.returncode)
